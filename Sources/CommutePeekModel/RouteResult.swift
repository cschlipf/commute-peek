import Foundation

public struct RouteID: Hashable, Sendable, Codable {
    public let rawValue: String
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

/// The caller changes this label when results cease to be comparable.
public struct ComparisonVersion: Hashable, Sendable, Codable {
    public let rawValue: String
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public enum Trend: Equatable, Sendable, Codable {
    case increasing, decreasing, stable
}

/// Provider-supplied values; duration is never inferred from timestamps here.
public struct RouteSuccess: Equatable, Sendable, Codable {
    public let duration: TimeInterval
    public let requestedAt: Date
    public let trend: Trend?
    public let departure: Date?

    /// Requires a finite, nonnegative duration and finite request/departure dates.
    /// Callers map invalid provider responses to failures before constructing a success.
    public init(duration: TimeInterval, requestedAt: Date, trend: Trend? = nil, departure: Date? = nil) {
        precondition(duration.isFinite && duration >= 0, "Success duration must be finite and nonnegative")
        precondition(requestedAt.timeIntervalSinceReferenceDate.isFinite, "Success request date must be finite")
        precondition(departure.map { $0.timeIntervalSinceReferenceDate.isFinite } ?? true,
                     "Success departure date must be finite")
        self.duration = duration
        self.requestedAt = requestedAt
        self.trend = trend
        self.departure = departure
    }
}

public struct RouteFailure: Error, Equatable, Sendable, Codable {
    public let message: String
    public init(message: String) { self.message = message }
}

public enum AttemptOutcome: Equatable, Sendable {
    case success(RouteSuccess)
    case failure(RouteFailure)
}

/// Opaque proof of an issued attempt. Wall-clock time does not establish order.
public struct AttemptToken: Equatable, Sendable {
    public let routeID: RouteID
    public let comparisonVersion: ComparisonVersion
    public let startedAt: Date
    fileprivate let generation: UUID
    fileprivate let sequence: UInt64
}

public struct AcceptedAttempt: Equatable, Sendable {
    public let token: AttemptToken
    public let outcome: AttemptOutcome
}

public enum Freshness: Equatable, Sendable { case fresh, stale }
public enum ResultAvailability: Equatable, Sendable { case unavailable, current, previous }

/// Shared by consumers; freshness and expiry policy belong to the caller.
public struct RoutePresentation: Equatable, Sendable {
    public let routeID: RouteID
    public let comparisonVersion: ComparisonVersion
    public let duration: TimeInterval?
    public let successfulRequestedAt: Date?
    public let latestAttemptAt: Date?
    public let error: RouteFailure?
    public let availability: ResultAvailability
    public let isLoading: Bool
    public let trend: Trend?
    public let actionableDeparture: Date?
}

/// One success and one accepted attempt per route, with no sample history.
/// One authoritative mutable owner must issue and complete attempts, serializing mutations.
/// Copies are snapshots, not independent attempt issuers. Cancellation must complete
/// with a caller-supplied failure or invalidate the comparison so loading can settle.
/// This value introduces no scheduler.
public struct RouteResult: Equatable, Sendable {
    public let routeID: RouteID
    public private(set) var comparisonVersion: ComparisonVersion
    public private(set) var lastSuccess: RouteSuccess?
    public private(set) var latestAttempt: AcceptedAttempt?
    private var generation = UUID()
    private var issuedSequence: UInt64 = 0
    private var acceptedSequence: UInt64 = 0

    public init(routeID: RouteID, comparisonVersion: ComparisonVersion) {
        self.routeID = routeID
        self.comparisonVersion = comparisonVersion
    }

    public var isLoading: Bool { issuedSequence > acceptedSequence }

    /// Distinguishes a newly queued route from an expired, completed result.
    var isInitiallyQueued: Bool { issuedSequence == 0 }

    /// Requires a finite attempt date.
    public mutating func startAttempt(at time: Date) -> AttemptToken {
        precondition(time.timeIntervalSinceReferenceDate.isFinite, "Attempt date must be finite")
        precondition(issuedSequence < UInt64.max, "Attempt sequence exhausted")
        issuedSequence += 1
        return AttemptToken(routeID: routeID, comparisonVersion: comparisonVersion,
                            startedAt: time, generation: generation, sequence: issuedSequence)
    }

    /// Returns false for foreign, invalidated, duplicate or superseded completions.
    @discardableResult
    public mutating func complete(_ token: AttemptToken, with outcome: AttemptOutcome) -> Bool {
        guard token.routeID == routeID, token.comparisonVersion == comparisonVersion,
              token.generation == generation, token.sequence <= issuedSequence,
              token.sequence > acceptedSequence else { return false }
        acceptedSequence = token.sequence
        latestAttempt = AcceptedAttempt(token: token, outcome: outcome)
        if case .success(let success) = outcome { lastSuccess = success }
        return true
    }

    public mutating func expireSuccess() { lastSuccess = nil; if case .success = latestAttempt?.outcome { latestAttempt = nil } }

    /// Explicit invalidation also revokes tokens when a comparison label is reused.
    public mutating func invalidate(comparisonVersion: ComparisonVersion) {
        self.comparisonVersion = comparisonVersion
        generation = UUID()
        issuedSequence = 0
        acceptedSequence = 0
        lastSuccess = nil
        latestAttempt = nil
    }

    /// Requires a finite evaluation date.
    public func presentation(at time: Date, freshness: Freshness) -> RoutePresentation {
        precondition(time.timeIntervalSinceReferenceDate.isFinite, "Evaluation date must be finite")
        let error: RouteFailure?
        if case .failure(let failure) = latestAttempt?.outcome { error = failure } else { error = nil }
        let current = lastSuccess != nil && error == nil && freshness == .fresh
        let departure = current ? lastSuccess?.departure.flatMap { $0 >= time ? $0 : nil } : nil
        return RoutePresentation(
            routeID: routeID, comparisonVersion: comparisonVersion,
            duration: lastSuccess?.duration, successfulRequestedAt: lastSuccess?.requestedAt,
            latestAttemptAt: latestAttempt?.token.startedAt, error: error,
            availability: lastSuccess == nil ? .unavailable : (current ? .current : .previous),
            isLoading: isLoading, trend: current ? lastSuccess?.trend : nil,
            actionableDeparture: departure
        )
    }
}
