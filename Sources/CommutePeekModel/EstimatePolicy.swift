import Foundation

public enum DurationBasis: String, Codable, Sendable { case driving, transitDeparture, independentTransit }
public struct ProviderEstimate: Sendable {
    public var duration: TimeInterval?
    public var departure: Date?
    public var arrival: Date?
    public var basis: DurationBasis
    public init(duration: TimeInterval?, departure: Date? = nil, arrival: Date? = nil, basis: DurationBasis) {
        self.duration = duration; self.departure = departure; self.arrival = arrival; self.basis = basis
    }
    public func validated(mode: TravelMode) throws -> (TimeInterval, Date?) {
        var value = duration
        var usableDeparture: Date?
        if mode == .transit && basis == .transitDeparture {
            guard let departure, let arrival, departure.timeIntervalSinceReferenceDate.isFinite,
                  arrival.timeIntervalSinceReferenceDate.isFinite else { throw RouteFailure(message: "Transit departure is unavailable.") }
            value = arrival.timeIntervalSince(departure); usableDeparture = departure
        } else if (mode == .transit && basis != .independentTransit) || (mode == .driving && basis != .driving) {
            throw RouteFailure(message: "Estimate duration basis is unavailable.")
        }
        guard let value, value.isFinite, value >= 0 else { throw RouteFailure(message: "Travel time is unavailable.") }
        return (value, usableDeparture)
    }
}
public enum EstimatePolicy {
    public static func age(_ date: Date, at now: Date) -> TimeInterval? {
        let age = now.timeIntervalSince(date)
        return age.isFinite && age >= 0 ? age : nil
    }
    public static func retained(_ date: Date, at now: Date) -> Bool { age(date, at: now).map { $0 < 1800 } ?? false }
    public static func fresh(_ date: Date, at now: Date) -> Bool { age(date, at: now).map { $0 <= 600 } ?? false }
    public static func distance(_ a: SelectedPlace, _ b: SelectedPlace) -> Double {
        let radians = Double.pi / 180
        let p = (b.latitude - a.latitude) * radians, q = (b.longitude - a.longitude) * radians
        let h = pow(sin(p / 2), 2) + cos(a.latitude * radians) * cos(b.latitude * radians) * pow(sin(q / 2), 2)
        return 6_371_000 * 2 * asin(sqrt(min(1, max(0, h))))
    }
}
public struct TrendWindow: Sendable {
    private struct Sample: Sendable { var time: Date; var duration: Double }
    private var samples: [Sample] = []
    private var basis: DurationBasis?
    private var anchor: SelectedPlace?
    public var count: Int { samples.count }
    public init() {}
    public mutating func reset() { samples = []; basis = nil; anchor = nil }
    public mutating func accept(duration: Double, requestedAt: Date, now: Date, basis: DurationBasis, origin: SelectedPlace?) -> Trend? {
        guard duration.isFinite, duration >= 0, EstimatePolicy.fresh(requestedAt, at: now) else { reset(); return nil }
        if self.basis != basis || samples.last.map({ requestedAt <= $0.time || requestedAt.timeIntervalSince($0.time) > 600 }) == true ||
            samples.first.map({ requestedAt.timeIntervalSince($0.time) > 2100 }) == true ||
            (anchor != nil && origin == nil) || (anchor.flatMap { a in origin.map { EstimatePolicy.distance(a, $0) > 250 } } ?? false) { reset() }
        self.basis = basis
        if anchor == nil { anchor = origin }
        var trend: Trend?
        if samples.count == 5 {
            let mean = samples.reduce(0) { $0 + $1.duration } / 5
            let delta = duration - mean, tolerance = max(120, mean * 0.05)
            trend = delta > tolerance ? .increasing : (delta < -tolerance ? .decreasing : .stable)
        }
        samples.append(Sample(time: requestedAt, duration: duration)); samples = Array(samples.suffix(5))
        return trend
    }
}
