import Foundation

/// Identity only: never put captured coordinates in a widget link.
public struct MapsHandoff: Equatable, Sendable {
    public let routeID: RouteID
    public let revision: ComparisonVersion
    public let session: UUID
    public let requestedAt: Date
    public init(routeID: RouteID, revision: ComparisonVersion, session: UUID, requestedAt: Date) {
        self.routeID = routeID; self.revision = revision; self.session = session; self.requestedAt = requestedAt
    }
    public init?(url: URL) {
        guard url.scheme == "commutepeek", url.host == "maps", url.path.isEmpty,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false), let items = components.queryItems,
              items.count == 5, Set(items.map(\.name)) == Set(["v", "route", "revision", "session", "request"]) else { return nil }
        func value(_ key: String) -> String? { items.first { $0.name == key }?.value }
        guard value("v") == "1", let route = value("route"), !route.isEmpty,
              let revision = value("revision"), !revision.isEmpty, let session = value("session").flatMap(UUID.init(uuidString:)),
              let seconds = value("request").flatMap(Double.init), seconds.isFinite else { return nil }
        self.init(routeID: RouteID(route), revision: ComparisonVersion(revision), session: session, requestedAt: Date(timeIntervalSinceReferenceDate: seconds))
    }
    public var url: URL {
        var components = URLComponents(); components.scheme = "commutepeek"; components.host = "maps"
        components.queryItems = [URLQueryItem(name: "v", value: "1"), URLQueryItem(name: "route", value: routeID.rawValue), URLQueryItem(name: "revision", value: revision.rawValue), URLQueryItem(name: "session", value: session.uuidString), URLQueryItem(name: "request", value: String(requestedAt.timeIntervalSinceReferenceDate))]
        return components.url!
    }
}
public struct MapsJourney: Equatable, Sendable {
    public let origin: SelectedPlace
    public let destination: SelectedPlace
    public let mode: TravelMode
}
public extension GlancePresentation {
    var mapsHandoff: MapsHandoff? {
        guard let session, let requestedAt = result?.successfulRequestedAt, result?.duration != nil else { return nil }
        return MapsHandoff(routeID: route.id, revision: route.comparisonVersion, session: session, requestedAt: requestedAt)
    }
}
