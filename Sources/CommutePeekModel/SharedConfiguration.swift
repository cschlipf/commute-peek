import Foundation

/// Durable configuration is separate from disposable, backup-excluded estimates.
public struct SharedConfiguration: Codable, Sendable {
    public var version = 1
    public var routes: [RouteConfiguration]
    public init(routes: [RouteConfiguration]) { self.routes = routes }
    public var isValid: Bool {
        version == 1 && routes.count <= 5 && routes.allSatisfy(\.isValid) && Set(routes.map(\.id)).count == routes.count
    }
}
public struct SharedContainer: Sendable {
    public let root: URL
    public init(bundle: Bundle = .main) throws {
        guard let group = bundle.object(forInfoDictionaryKey: "CommutePeekAppGroup") as? String,
              !group.isEmpty, let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else {
            throw SharedStorageError.unavailable
        }
        self.root = root
    }
    public init(root: URL) { self.root = root }
    public var configurationURL: URL { root.appending(path: "Library/Application Support/CommutePeek/configuration.json") }
    public var resultsURL: URL { root.appending(path: "Library/Caches/CommutePeek/results.json") }
    public func writeConfiguration(_ routes: [RouteConfiguration]) throws {
        let configuration = SharedConfiguration(routes: routes)
        guard configuration.isValid else { throw SharedStorageError.invalid }
        try FileManager.default.createDirectory(at: configurationURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(configuration).write(to: configurationURL, options: .atomic)
    }
    public func readConfiguration() throws -> SharedConfiguration {
        let config = try JSONDecoder().decode(SharedConfiguration.self, from: Data(contentsOf: configurationURL))
        guard config.isValid else { throw SharedStorageError.invalid }
        return config
    }
}
public enum SharedStorageError: LocalizedError {
    case unavailable, invalid
    public var errorDescription: String? {
        switch self {
        case .unavailable: "Shared storage is unavailable. Check the app’s App Group signing configuration."
        case .invalid: "Shared route configuration is unavailable. Open CommutePeek to update it."
        }
    }
}
