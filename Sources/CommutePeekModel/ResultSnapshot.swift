import Foundation

public struct SnapshotRoute: Codable, Sendable {
    public var routeID: RouteID
    public var comparisonVersion: ComparisonVersion
    public var success: RouteSuccess?
    public var latestAttemptAt: Date?
    public var error: RouteFailure?
    public var isLoading: Bool
    public var durationBasis: DurationBasis?
    public var originContext: String
    public var expiresAt: Date?
    public init(result: RouteResult, originContext: String, durationBasis: DurationBasis? = nil) {
        routeID = result.routeID; comparisonVersion = result.comparisonVersion
        success = result.lastSuccess; latestAttemptAt = result.latestAttempt?.token.startedAt
        if case .failure(let failure) = result.latestAttempt?.outcome { error = failure }
        isLoading = result.isLoading || result.isInitiallyQueued; self.durationBasis = durationBasis; self.originContext = originContext
        expiresAt = success?.requestedAt.addingTimeInterval(1800)
    }
    public func presentation(at now: Date) -> RoutePresentation {
        let value = success.flatMap { value -> RouteSuccess? in
            guard value.duration.isFinite, value.duration >= 0, EstimatePolicy.retained(value.requestedAt, at: now),
                  expiresAt == value.requestedAt.addingTimeInterval(1800) else { return nil }
            return value
        }
        let current = value.map { EstimatePolicy.fresh($0.requestedAt, at: now) } == true && error == nil
        return RoutePresentation(routeID: routeID, comparisonVersion: comparisonVersion, duration: value?.duration,
            successfulRequestedAt: value?.requestedAt, latestAttemptAt: latestAttemptAt, error: error,
            availability: value == nil ? .unavailable : (current ? .current : .previous), isLoading: isLoading,
            trend: current ? value?.trend : nil,
            actionableDeparture: current ? value?.departure.flatMap { $0.timeIntervalSinceReferenceDate.isFinite && $0 >= now ? $0 : nil } : nil)
    }
}
public struct ResultSnapshot: Codable, Sendable {
    public var version = 1
    public var session: UUID
    public var publishedAt: Date
    public var routes: [SnapshotRoute]
    public init(session: UUID, publishedAt: Date, routes: [SnapshotRoute]) { self.session = session; self.publishedAt = publishedAt; self.routes = routes }
    public func validated(session expected: UUID, at now: Date) -> [SnapshotRoute]? {
        guard version == 1, session == expected, EstimatePolicy.age(publishedAt, at: now) != nil,
              routes.count <= 5, Set(routes.map(\.routeID)).count == routes.count else { return nil }
        return routes.map { route in
            var projection = route
            if !EstimatePolicy.fresh(publishedAt, at: now) { projection.isLoading = false }
            return projection
        }
    }
}
@MainActor public protocol SnapshotPublishing { func publish(_ snapshot: ResultSnapshot) throws; func purge() throws }
@MainActor public struct FileResultSnapshots: SnapshotPublishing {
    public let url: URL
    public init(url: URL = URL.cachesDirectory.appending(path: "CommutePeek/results.json")) { self.url = url }
    // Use one exclusive coordinated access for the entire read/modify/write transaction.
    // Helpers below never coordinate recursively.
    private func coordinated<T>(_ body: (URL) throws -> T) throws -> T {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordinationError: NSError?
        var result: Result<T, Error>?
        coordinator.coordinate(writingItemAt: url, options: .forMerging, error: &coordinationError) { coordinatedURL in
            result = Result { try body(coordinatedURL) }
        }
        if let coordinationError { throw coordinationError }
        guard let result else { throw CocoaError(.fileWriteUnknown) }
        return try result.get()
    }
    private func write(_ snapshot: ResultSnapshot, to target: URL) throws {
        var excluded = target.deletingLastPathComponent()
        var values = URLResourceValues(); values.isExcludedFromBackup = true
        try excluded.setResourceValues(values)
        try JSONEncoder().encode(snapshot).write(to: target, options: .atomic)
        excluded = target; try excluded.setResourceValues(values)
    }
    private func remove(_ target: URL) throws {
        if FileManager.default.fileExists(atPath: target.path) { try FileManager.default.removeItem(at: target) }
    }
    public func publish(_ snapshot: ResultSnapshot) throws {
        try coordinated { try write(snapshot, to: $0) }
    }
    public func read(session: UUID, at now: Date) throws -> [SnapshotRoute]? {
        try coordinated { target in
            let snapshot: ResultSnapshot
            do { snapshot = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: target)) }
            catch { try remove(target); throw error }
            // An obsolete reader must never mutate another producer session.
            guard snapshot.session == session else { return nil }
            guard var routes = snapshot.validated(session: session, at: now) else { try remove(target); return nil }
            var changed = zip(routes, snapshot.routes).contains { $0.isLoading != $1.isLoading }
            for index in routes.indices where routes[index].success != nil && routes[index].presentation(at: now).duration == nil {
                routes[index].success = nil; routes[index].expiresAt = nil; changed = true
            }
            if changed { try write(ResultSnapshot(session: session, publishedAt: snapshot.publishedAt, routes: routes), to: target) }
            return routes
        }
    }
    /// Discover and validate the session in the same coordinated transaction.
    public func readActive(at now: Date) throws -> ResultSnapshot? {
        try coordinated { target in
            guard FileManager.default.fileExists(atPath: target.path) else { return nil }
            let snapshot: ResultSnapshot
            do { snapshot = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: target)) }
            catch { try remove(target); throw error }
            guard var routes = snapshot.validated(session: snapshot.session, at: now) else { try remove(target); return nil }
            var changed = zip(routes, snapshot.routes).contains { $0.isLoading != $1.isLoading }
            for index in routes.indices where routes[index].success != nil && routes[index].presentation(at: now).duration == nil {
                routes[index].success = nil; routes[index].expiresAt = nil; changed = true
            }
            let cleaned = ResultSnapshot(session: snapshot.session, publishedAt: snapshot.publishedAt, routes: routes)
            if changed { try write(cleaned, to: target) }
            return cleaned
        }
    }
    public func purge() throws { try coordinated { try remove($0) } }
}
