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
        isLoading = result.isLoading; self.durationBasis = durationBasis; self.originContext = originContext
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
        return routes
    }
}
@MainActor public protocol SnapshotPublishing { func publish(_ snapshot: ResultSnapshot) throws; func purge() throws }
@MainActor public struct FileResultSnapshots: SnapshotPublishing {
    public let url: URL
    public init(url: URL = URL.cachesDirectory.appending(path: "CommutePeek/results.json")) { self.url = url }
    public func publish(_ snapshot: ResultSnapshot) throws {
        let directory = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var excluded = directory; var values = URLResourceValues(); values.isExcludedFromBackup = true
        try excluded.setResourceValues(values)
        try JSONEncoder().encode(snapshot).write(to: url, options: .atomic)
        excluded = url; try excluded.setResourceValues(values)
    }
    public func read(session: UUID, at now: Date) throws -> [SnapshotRoute]? {
        let snapshot: ResultSnapshot
        do { snapshot = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: url)) }
        catch { try purge(); throw error }
        guard var routes = snapshot.validated(session: session, at: now) else { try purge(); return nil }
        var changed = false
        for index in routes.indices where routes[index].success != nil && routes[index].presentation(at: now).duration == nil {
            routes[index].success = nil; routes[index].expiresAt = nil; changed = true
        }
        if changed { try publish(ResultSnapshot(session: session, publishedAt: now, routes: routes)) }
        return routes
    }
    public func purge() throws { if FileManager.default.fileExists(atPath: url.path) { try FileManager.default.removeItem(at: url) } }
}
