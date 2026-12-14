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
    private static func median(_ values: [Double]) -> Double {
        let sorted = values.sorted(), middle = sorted.count / 2
        return sorted.count.isMultiple(of: 2)
            ? sorted[middle - 1] / 2 + sorted[middle] / 2 : sorted[middle]
    }
    public mutating func reset() { samples = []; basis = nil; anchor = nil }
    public mutating func accept(duration: Double, requestedAt: Date, now: Date, basis: DurationBasis, origin: SelectedPlace?) -> Trend? {
        guard duration.isFinite, duration >= 0, EstimatePolicy.fresh(requestedAt, at: now) else { reset(); return nil }
        if self.basis != basis || samples.last.map({ requestedAt <= $0.time || requestedAt.timeIntervalSince($0.time) > 600 }) == true ||
            samples.first.map({ now.timeIntervalSince($0.time) > 2100 }) == true ||
            (anchor != nil && origin == nil) || (anchor.flatMap { a in origin.map { EstimatePolicy.distance(a, $0) > 250 } } ?? false) { reset() }
        self.basis = basis
        if anchor == nil { anchor = origin }
        var trend: Trend?
        if samples.count == 5 {
            let window = samples + [Sample(time: requestedAt, duration: duration)]
            let span = requestedAt.timeIntervalSince(window[0].time)
            // Manual refreshes must not turn a few seconds of data into a trend.
            if span >= 1200 {
                var slopes: [Double] = []
                for i in window.indices {
                    for j in (i + 1)..<window.count {
                        slopes.append((window[j].duration - window[i].duration) /
                            window[j].time.timeIntervalSince(window[i].time))
                    }
                }
                // The median pair slope resists one isolated estimate spike.
                let change = Self.median(slopes) * span
                let tolerance = max(120, Self.median(window.map(\.duration)) * 0.05)
                if change.isFinite {
                    trend = change > tolerance ? .increasing : (change < -tolerance ? .decreasing : .stable)
                }
            }
        }
        samples.append(Sample(time: requestedAt, duration: duration)); samples = Array(samples.suffix(5))
        return trend
    }
}
