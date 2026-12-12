import Foundation

enum Mode: String, Codable { case car, transit
    var mapsValue: String { self == .car ? "d" : "r" }
}
enum Trend: String, Codable { case increasing = "↑", decreasing = "↓", stable = "→" }

// Host-only memory. Exact fixed endpoints and mode define comparability in this spike.
struct RouteIdentity: Hashable { var origin: String; var destination: String; var mode: Mode }
struct TrendHistory {
    struct Sample { var date: Date; var seconds: Double }
    private var routes: [RouteIdentity: [Sample]] = [:]
    static let maximumSampleAge: TimeInterval = 35 * 60
    static let maximumGap: TimeInterval = 10 * 60
    mutating func reset() { routes.removeAll() }
    mutating func record(_ estimate: Estimate, route: RouteIdentity, now: Date) -> Trend? {
        guard estimate.isFresh(at: now), let seconds = estimate.duration else {
            routes.removeValue(forKey: route); return nil
        }
        var prior = routes[route] ?? []
        if let last = prior.last, estimate.requestedAt.timeIntervalSince(last.date) > Self.maximumGap || estimate.requestedAt <= last.date { prior = [] }
        prior.removeAll { estimate.requestedAt.timeIntervalSince($0.date) > Self.maximumSampleAge }
        var trend: Trend?
        if prior.count == 5 {
            let mean = prior.reduce(0) { $0 + $1.seconds } / 5
            let delta = seconds - mean
            let tolerance = max(120, mean * 0.05)
            trend = delta > tolerance ? .increasing : (delta < -tolerance ? .decreasing : .stable)
        }
        prior.append(Sample(date: estimate.requestedAt, seconds: seconds))
        routes[route] = Array(prior.suffix(5))
        return trend
    }
    func count(for route: RouteIdentity) -> Int { routes[route]?.count ?? 0 }
}
struct Estimate: Codable, Identifiable {
    static let maximumAge: TimeInterval = 600
    var id: String
    var label: String
    var mode: Mode
    var requestedAt: Date
    var arrival: Date?
    var travelSeconds: Double?
    var error: String?
    var departure: Date?
    var trend: Trend?
    var duration: TimeInterval? {
        guard error == nil, let arrival else { return nil }
        let seconds = arrival.timeIntervalSince(requestedAt)
        return seconds.isFinite && seconds > 0 ? seconds : nil
    }
    func isFresh(at now: Date) -> Bool {
        duration != nil && now >= requestedAt && now.timeIntervalSince(requestedAt) <= Self.maximumAge
    }
    func validDeparture(at now: Date) -> Date? {
        guard mode == .transit, isFresh(at: now), let departure, let arrival,
              departure >= requestedAt, departure >= now, departure < arrival else { return nil }
        return departure
    }
    func departureDisplay(at now: Date) -> String? {
        guard mode == .transit, isFresh(at: now) else { return nil }
        guard let departure = validDeparture(at: now) else { return "Leave at unavailable" }
        return "Leave at \(departure.formatted(date: .omitted, time: .shortened))"
    }
    func display(at now: Date) -> String {
        if let error { return "Unavailable: \(error)" }
        guard let duration else { return "Unavailable" }
        if now.timeIntervalSince(requestedAt) > Self.maximumAge { return "Stale — refresh required" }
        // Arrival minus request includes initial transit waiting, unlike travelSeconds alone.
        return "\(Int(ceil(duration / 60))) min incl. waiting\(isFresh(at: now) ? trend.map { " " + $0.rawValue } ?? "" : "")"
    }
}
struct Snapshot: Codable { var writtenAt: Date; var entries: [Estimate] }

func expiryTimelineDates(for snapshot: Snapshot?, now: Date) -> [Date] {
    let future = (snapshot?.entries ?? []).flatMap { estimate -> [Date] in
        guard estimate.isFresh(at: now) else { return [] }
        var dates = [estimate.requestedAt.addingTimeInterval(Estimate.maximumAge + 1)]
        if let departure = estimate.validDeparture(at: now) { dates.append(departure.addingTimeInterval(1)) }
        return dates.filter { $0 > now }
    }
    return [now] + Set(future).sorted()
}
enum StoreError: Error, LocalizedError {
    case unavailableGroup
    var errorDescription: String? { "App Group container unavailable; no sharing fallback used" }
}
struct SnapshotStore {
    static let group = "HFK5RUX923.commuter.spike"
    let directory: URL
    init(resolveContainer: () -> URL? = { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.group) }) throws {
        guard let url = resolveContainer() else { throw StoreError.unavailableGroup }
        directory = url
    }
    // Explicit injection is for deterministic fixture checks only.
    init(fixtureDirectory: URL) { directory = fixtureDirectory }
    var file: URL { directory.appendingPathComponent("latest.json") }
    func write(_ value: Snapshot) throws { try JSONEncoder().encode(value).write(to: file, options: .atomic) }
    func read() throws -> Snapshot { try JSONDecoder().decode(Snapshot.self, from: Data(contentsOf: file)) }
}
func mapsURL(origin: String, destination: String, mode: Mode) -> URL {
    var c = URLComponents(string: "https://maps.apple.com/")!
    c.queryItems = [URLQueryItem(name: "saddr", value: origin), URLQueryItem(name: "daddr", value: destination), URLQueryItem(name: "dirflg", value: mode.mapsValue)]
    return c.url!
}

// Five identities, two destination labels; entirely synthetic, never route evidence.
func capacityFixture(now: Date) -> Snapshot {
    let modes: [Mode] = [.car, .transit, .car, .transit, .car]
    let trends: [Trend?] = [.increasing, .decreasing, .stable, nil, nil]
    return Snapshot(writtenAt: now, entries: modes.enumerated().map { index, mode in
        Estimate(id: "synthetic-\(index)", label: "SYNTHETIC \(index < 3 ? "Destination A" : "Destination B") \(index + 1) (\(mode.rawValue))",
                 mode: mode, requestedAt: now, arrival: index == 4 ? nil : now.addingTimeInterval(1800),
                 travelSeconds: index == 4 ? nil : 1500, error: index == 4 ? "SYNTHETIC service failure" : nil,
                 departure: mode == .transit && index == 1 ? now.addingTimeInterval(90) : nil, trend: trends[index])
    })
}

// Pure policies; coordinates exist only in host memory, never in Snapshot.
struct LocationFix: Equatable {
    var latitude: Double
    var longitude: Double
    var accuracy: Double
    var timestamp: Date
    func isValid(at now: Date) -> Bool {
        latitude.isFinite && longitude.isFinite && (-90...90).contains(latitude) && (-180...180).contains(longitude)
        && accuracy.isFinite && accuracy >= 0 && accuracy <= 1000
        && now.timeIntervalSince(timestamp) <= 120 && timestamp.timeIntervalSince(now) <= 5
    }
    var mapsOrigin: String { "\(latitude),\(longitude)" }
    func distance(to other: LocationFix) -> Double {
        let radians = Double.pi / 180
        let a = pow(sin((other.latitude - latitude) * radians / 2), 2)
            + cos(latitude * radians) * cos(other.latitude * radians) * pow(sin((other.longitude - longitude) * radians / 2), 2)
        return 6_371_000 * 2 * asin(sqrt(min(1, max(0, a))))
    }
}
enum LocationPermission { case unknown, allowed, denied }
enum LocationAction: Equatable { case requestPermission, requestFix, unavailable }
func locationAction(permission: LocationPermission, explicit: Bool, servicesEnabled: Bool) -> LocationAction {
    guard servicesEnabled else { return .unavailable }
    switch permission {
    case .unknown: return explicit ? .requestPermission : .unavailable
    case .allowed: return .requestFix
    case .denied: return .unavailable
    }
}
enum SelectedOrigin: Equatable {
    case fixed(String), current(LocationFix), unavailable
    var mapsOrigin: String? {
        switch self { case .fixed(let text): return text; case .current(let fix): return fix.mapsOrigin; case .unavailable: return nil }
    }
}
func selectOrigins(_ inputs: [Mode: String], explicit: Bool, now: () -> Date = Date.init,
                   locate: (Bool) async -> LocationFix?) async -> [Mode: SelectedOrigin] {
    let needsLocation = inputs.values.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    let fix = needsLocation ? await locate(explicit) : nil
    return inputs.mapValues { input in
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty { return .fixed(text) }
        if let fix, fix.isValid(at: now()) { return .current(fix) }
        return .unavailable
    }
}
struct CapturedJourney {
    var origin: String
    var destination: String
    var mode: Mode
    var url: URL { mapsURL(origin: origin, destination: destination, mode: mode) }
}
struct OriginComparison {
    private var anchor: LocationFix?
    private var identity: RouteIdentity?
    private var history = TrendHistory()
    mutating func reset() { anchor = nil; identity = nil; history.reset() }
    mutating func record(_ estimate: Estimate, origin: SelectedOrigin, destination: String, now: Date) -> Trend? {
        guard estimate.isFresh(at: now) else { reset(); return nil }
        let key: String
        switch origin {
        case .unavailable: reset(); return nil
        case .fixed(let text): key = "fixed:" + text
        case .current(let fix):
            // Provisional 250m threshold measured against the warmup anchor, not last fix.
            if let anchor, anchor.distance(to: fix) > 250 { reset() }
            key = "current"
        }
        let route = RouteIdentity(origin: key, destination: destination, mode: estimate.mode)
        if identity != route { reset(); identity = route }
        if case .current(let fix) = origin, anchor == nil { anchor = fix }
        return history.record(estimate, route: route, now: now)
    }
}

struct OneShotCompletion {
    private var finished = false
    mutating func claim() -> Bool {
        guard !finished else { return false }
        finished = true
        return true
    }
}
