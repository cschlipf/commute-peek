import Foundation
import Observation

public protocol RoutePersistence {
    func read() throws -> Data?
    func write(_ data: Data) throws
}
public struct FileRoutePersistence: RoutePersistence {
    public let url: URL
    public init(url: URL) { self.url = url }
    public static var product: Self {
        Self(url: URL.applicationSupportDirectory.appending(path: "CommutePeek/routes.json"))
    }
    public func read() throws -> Data? {
        do { return try Data(contentsOf: url) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError { return nil }
    }
    public func write(_ data: Data) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
public enum RouteStoreError: LocalizedError {
    case unavailable, invalid, capacity, missing
    public var errorDescription: String? {
        switch self {
        case .unavailable: "Routes could not be loaded. Try loading again before making changes."
        case .invalid: "The route configuration is invalid."
        case .capacity: "Maximum 5 routes. Remove one to add another."
        case .missing: "This route no longer exists."
        }
    }
}
public enum RouteChange: Equatable, Sendable {
    case created(RouteConfiguration)
    case updated(old: RouteConfiguration, new: RouteConfiguration)
    case deleted(RouteID)
    case reordered([RouteID])
}
private struct RouteFile: Codable { var version = 1; var routes: [RouteConfiguration] }

@MainActor @Observable public final class RouteStore {
    public private(set) var routes: [RouteConfiguration] = []
    public private(set) var isLoaded = false
    public private(set) var loadError: String?
    @ObservationIgnored private let persistence: any RoutePersistence
    @ObservationIgnored private var observers: [UUID: (RouteChange) -> Void] = [:]
    public init(persistence: any RoutePersistence = FileRoutePersistence.product) { self.persistence = persistence; load() }
    public func load() {
        do {
            let file = try persistence.read().map { try JSONDecoder().decode(RouteFile.self, from: $0) } ?? RouteFile(routes: [])
            guard file.version == 1, file.routes.count <= 5, file.routes.allSatisfy(\.isValid),
                  Set(file.routes.map(\.id)).count == file.routes.count else { throw RouteStoreError.invalid }
            routes = file.routes; isLoaded = true; loadError = nil
        } catch { isLoaded = false; loadError = "Could not load saved routes: \(error.localizedDescription)" }
    }
    @discardableResult public func observe(_ action: @escaping (RouteChange) -> Void) -> UUID {
        let token = UUID(); observers[token] = action; return token
    }
    public func removeObserver(_ token: UUID) { observers[token] = nil }
    private func commit(_ candidate: [RouteConfiguration], event: RouteChange) throws {
        guard isLoaded else { throw RouteStoreError.unavailable }
        guard candidate.allSatisfy(\.isValid), Set(candidate.map(\.id)).count == candidate.count else { throw RouteStoreError.invalid }
        guard candidate.count <= 5 else { throw RouteStoreError.capacity }
        try persistence.write(JSONEncoder().encode(RouteFile(routes: candidate)))
        routes = candidate
        for observer in Array(observers.values) { observer(event) }
    }
    public func save(_ route: RouteConfiguration, editing: Bool = false) throws {
        var candidate = routes
        if editing {
            guard let index = candidate.firstIndex(where: { $0.id == route.id }) else { throw RouteStoreError.missing }
            let old = candidate[index]
            var updated = route
            updated.comparisonVersion = old.hasSameJourney(as: route) ? old.comparisonVersion : ComparisonVersion(UUID().uuidString)
            candidate[index] = updated
            try commit(candidate, event: .updated(old: old, new: updated))
        } else {
            candidate.append(route); try commit(candidate, event: .created(route))
        }
    }
    public func remove(_ id: RouteID) throws {
        guard routes.contains(where: { $0.id == id }) else { throw RouteStoreError.missing }
        try commit(routes.filter { $0.id != id }, event: .deleted(id))
    }
    public func move(_ id: RouteID, to index: Int) throws {
        guard let old = routes.firstIndex(where: { $0.id == id }), routes.indices.contains(index) else { throw RouteStoreError.missing }
        guard old != index else { return }
        var candidate = routes; let route = candidate.remove(at: old); candidate.insert(route, at: index)
        try commit(candidate, event: .reordered(candidate.map(\.id)))
    }
}
