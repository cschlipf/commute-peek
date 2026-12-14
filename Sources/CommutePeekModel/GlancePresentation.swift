import Foundation

/// Every evaluation re-reads configuration and active session; cached entries carry no trusted result.
public struct GlancePresentation: Sendable {
    public let route: RouteConfiguration
    public let session: UUID?
    public let result: RoutePresentation?
    public let originContext: String
    private let isInitialLoading: Bool
    public init(route: RouteConfiguration, snapshot: ResultSnapshot?, at now: Date, expectedSession: UUID? = nil) {
        self.route = route
        let rows = snapshot.flatMap { value in value.validated(session: expectedSession ?? value.session, at: now) }
        let row = rows?.first { $0.routeID == route.id && $0.comparisonVersion == route.comparisonVersion }
        session = row == nil ? nil : snapshot?.session
        result = row?.presentation(at: now)
        originContext = row?.originContext ?? ""
        // A newly configured row may be queued before its first provider attempt.
        // Only a matching, fresh publication is evidence of this initial activity.
        isInitialLoading = row.map {
            $0.isLoading && $0.success == nil && $0.error == nil &&
                snapshot.map { EstimatePolicy.fresh($0.publishedAt, at: now) } == true
        } ?? false
    }
    public var durationText: String {
        guard let duration = result?.duration else { return isInitialLoading ? "Loading..." : "Unavailable" }
        let text = Self.duration(duration)
        return result?.availability == .previous ? "Last: \(text)" : text
    }
    public var showsWarning: Bool { result?.error != nil || (result?.availability != .current && !isInitialLoading) }
    public var symbol: String { route.mode == .driving ? "car.fill" : "tram.fill" }
    public var trendSymbol: String? {
        switch result?.trend { case .increasing: "arrow.up"; case .decreasing: "arrow.down"; case .stable: "arrow.right"; case nil: nil }
    }
    /// Nil means there is no comparable trend, never an implicit steady result.
    public var trendDescription: String? {
        switch result?.trend {
        case .increasing: String(localized: "Travel time increased compared with the five preceding comparable estimates.")
        case .decreasing: String(localized: "Travel time decreased compared with the five preceding comparable estimates.")
        case .stable: String(localized: "Travel time is about the same compared with the five preceding comparable estimates.")
        case nil: nil
        }
    }
    public func accessibilitySummary(at now: Date) -> String {
        [durationText, originText(at: now), statusText(at: now), trendDescription]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ". ")
    }
    public func helpText(at now: Date) -> String {
        "\(route.name). \(accessibilitySummary(at: now))"
    }
    /// A bounded visual error must never consume the successful timestamp's space.
    public var widgetErrorSummary: String? {
        result?.error?.message
    }
    public func successfulStatusText(at now: Date) -> String? {
        guard let date = result?.successfulRequestedAt else { return nil }
        return "\(result?.availability == .current ? "Updated" : "Last success") \(Self.time(date, relativeTo: now))"
    }
    public var originLabel: String {
        let prefix = route.mode == .transit && result?.actionableDeparture != nil ? "Leave from" : "From"
        switch route.origin {
        case .fixed(let place): return "\(prefix) \(place.name)"
        case .currentLocation: return result?.availability == .previous ? "From captured previous location" : "\(prefix) current location"
        }
    }
    public func departureLabel(at now: Date) -> String? {
        if let departure = result?.actionableDeparture { return "at \(Self.time(departure, relativeTo: now))" }
        if route.mode == .transit && result?.availability == .current { return "Departure unavailable" }
        return nil
    }
    public func originText(at now: Date) -> String {
        guard let departure = departureLabel(at: now) else { return originLabel }
        return originLabel + (result?.actionableDeparture == nil ? " · " : " ") + departure
    }
    public func statusText(at now: Date) -> String {
        var pieces: [String] = []
        if let error = result?.error { pieces.append(error.message) }
        if let date = result?.successfulRequestedAt { pieces.append("\(result?.availability == .current ? "Updated" : "Last success") \(Self.time(date, relativeTo: now))") }
        if result?.availability == .previous { pieces.append("Not current") }
        if result?.duration == nil && result?.error == nil && !isInitialLoading { pieces.append("Choose Refresh Routes in the CommutePeek menu.") }
        return pieces.joined(separator: " · ")
    }
    public static func duration(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "Unavailable" }
        let minutes = Int(min((seconds / 60).rounded(), Double(Int.max / 60)))
        return minutes >= 60 ? "\(minutes / 60) hr \(minutes % 60) min" : "\(minutes) min"
    }
    public static func time(_ date: Date, relativeTo now: Date) -> String {
        let formatter = DateFormatter(); formatter.timeStyle = .short
        formatter.dateStyle = Calendar.current.isDate(date, inSameDayAs: now) ? .none : .short
        return formatter.string(from: date)
    }
    public static func transitionDates(snapshot: ResultSnapshot?, after now: Date) -> [Date] {
        guard let snapshot, snapshot.validated(session: snapshot.session, at: now) != nil else { return [] }
        var dates = [snapshot.publishedAt.addingTimeInterval(600.001)]
        for row in snapshot.routes {
            if let value = row.success {
                dates += [value.requestedAt.addingTimeInterval(600.001), value.requestedAt.addingTimeInterval(1800)]
                if let departure = value.departure { dates.append(departure.addingTimeInterval(0.001)) }
            }
        }
        return Array(Set(dates.filter { $0.timeIntervalSinceReferenceDate.isFinite && $0 > now })).sorted()
    }
}
@MainActor public extension SharedContainer {
    func glance(routeID: RouteID?, at now: Date, readAt: Date? = nil, expectedSession: UUID? = nil, requireSession: Bool = false) throws -> GlancePresentation? {
        let config = try readConfiguration()
        let selected = routeID == nil ? config.routes.first : config.routes.first { $0.id == routeID }
        guard let route = selected else { return nil }
        // Future WidgetKit pre-rendering may project beyond expiry, but cleanup must
        // use the actual read time so it cannot erase a currently valid success.
        let snapshot = try FileResultSnapshots(url: resultsURL).readActive(at: readAt ?? now)
        // A concurrent committed semantic edit/deletion must invalidate this read too.
        guard let current = try readConfiguration().routes.first(where: { $0.id == route.id }),
              current.comparisonVersion == route.comparisonVersion else { return nil }
        return GlancePresentation(route: current, snapshot: requireSession && expectedSession == nil ? nil : snapshot, at: now, expectedSession: expectedSession)
    }
}
