import Foundation
import Observation

@MainActor public protocol EstimateProviding {
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate
}
@MainActor public protocol CurrentLocationProviding { func currentLocation() async throws -> SelectedPlace }
@MainActor @Observable public final class EstimateProducer {
    public let session = UUID()
    public private(set) var routes: [RouteConfiguration] = []
    public private(set) var results: [RouteID: RouteResult] = [:]
    public private(set) var publicationError: String?
    public private(set) var isRefreshing = false
    @ObservationIgnored private let provider: any EstimateProviding
    @ObservationIgnored private let location: any CurrentLocationProviding
    @ObservationIgnored private let publisher: any SnapshotPublishing
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private var windows: [RouteID: TrendWindow] = [:]
    @ObservationIgnored private var captured: [RouteID: SelectedPlace] = [:]
    @ObservationIgnored private var bases: [RouteID: DurationBasis] = [:]
    @ObservationIgnored private var revisions: [RouteID: UUID] = [:]
    @ObservationIgnored private var stopped = false
    @ObservationIgnored private var activeID: RouteID?
    @ObservationIgnored private var cancelActive: (() -> Void)?
    @ObservationIgnored private var work: Task<Void, Never>?
    public init(provider: any EstimateProviding, location: any CurrentLocationProviding,
                publisher: any SnapshotPublishing, clock: @escaping () -> Date = Date.init) {
        self.provider = provider; self.location = location; self.publisher = publisher; self.clock = clock
        do { try publisher.purge() } catch { publicationError = error.localizedDescription }
        publish()
    }
    public func configure(_ configurations: [RouteConfiguration]) {
        guard configurations.count <= 5, configurations.allSatisfy(\.isValid), Set(configurations.map(\.id)).count == configurations.count else { return }
        let old = Dictionary(uniqueKeysWithValues: routes.map { ($0.id, $0) })
        for route in routes where !configurations.contains(where: { $0.id == route.id }) {
            if activeID == route.id { cancelActive?() }
            results[route.id] = nil; windows[route.id] = nil; captured[route.id] = nil; bases[route.id] = nil; revisions[route.id] = nil
        }
        for route in configurations where old[route.id].map({ !$0.hasSameJourney(as: route) || $0.comparisonVersion != route.comparisonVersion }) ?? true {
            if activeID == route.id { cancelActive?() }
            results[route.id] = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
            windows[route.id] = nil; captured[route.id] = nil; bases[route.id] = nil; revisions[route.id] = UUID()
        }
        routes = configurations; publish()
    }
    public func requestRefresh() {
        guard !isRefreshing, !stopped else { return }
        work = Task { await self.refresh() }
    }
    public func refresh() async {
        guard !isRefreshing, !stopped else { return }
        isRefreshing = true
        defer { isRefreshing = false; work = nil; publish() }
        for route in routes {
            guard !stopped, !Task.isCancelled else { break }
            guard routes.contains(where: { $0.id == route.id && $0.hasSameJourney(as: route) && $0.comparisonVersion == route.comparisonVersion }),
                  let revision = revisions[route.id], var result = results[route.id] else { continue }
            let start = clock()
            guard start.timeIntervalSinceReferenceDate.isFinite else { continue }
            expire(at: start)
            result = results[route.id] ?? result
            let token = result.startAttempt(at: start); results[route.id] = result; publish()
            do {
                let origin: SelectedPlace
                switch route.origin {
                case .fixed(let place): origin = place
                case .currentLocation:
                    let locationTask = Task { try await self.location.currentLocation() }
                    activeID = route.id; cancelActive = { locationTask.cancel() }
                    origin = try await locationTask.value
                }
                guard origin.isValid else { throw RouteFailure(message: "Current location is unavailable. Try Again or Edit Route.") }
                guard valid(route, revision) else { continue }
                if case .currentLocation = route.origin, let prior = captured[route.id], EstimatePolicy.distance(prior, origin) > 250 {
                    results[route.id]?.expireSuccess(); captured[route.id] = nil
                    publish()
                }
                let estimateTask = Task { try await self.provider.estimate(route: route, origin: origin, requestedAt: start) }
                activeID = route.id; cancelActive = { estimateTask.cancel() }
                let response = try await estimateTask.value
                guard valid(route, revision) else { continue }
                let (duration, departure) = try response.validated(mode: route.mode)
                if let basis = bases[route.id], basis != response.basis { results[route.id]?.expireSuccess(); windows[route.id] = nil }
                bases[route.id] = response.basis
                var window = windows[route.id] ?? TrendWindow()
                let trend = window.accept(duration: duration, requestedAt: start, now: clock(), basis: response.basis,
                    origin: route.origin == .currentLocation ? origin : nil)
                windows[route.id] = window
                results[route.id]?.complete(token, with: .success(RouteSuccess(duration: duration, requestedAt: start, trend: trend, departure: departure)))
                captured[route.id] = origin
            } catch {
                guard valid(route, revision) else { continue }
                windows[route.id] = nil
                let failure = error as? RouteFailure ?? RouteFailure(message: "Travel time could not be updated. Try Again.")
                results[route.id]?.complete(token, with: .failure(failure))
            }
            activeID = nil; cancelActive = nil
            expire(at: clock()); publish()
        }
    }
    private func valid(_ route: RouteConfiguration, _ revision: UUID) -> Bool {
        !stopped && !Task.isCancelled && revisions[route.id] == revision
    }
    public func expire(at now: Date) {
        for id in results.keys {
            if let success = results[id]?.lastSuccess {
                if !EstimatePolicy.fresh(success.requestedAt, at: now) { windows[id] = nil }
                if !EstimatePolicy.retained(success.requestedAt, at: now) { results[id]?.expireSuccess(); captured[id] = nil }
            }
        }
    }
    /// Host-only resolution keeps captured current coordinates out of all shared payloads.
    public func mapsJourney(for link: MapsHandoff, at now: Date) -> MapsJourney? {
        guard !stopped, link.session == session,
              let route = routes.first(where: { $0.id == link.routeID && $0.comparisonVersion == link.revision }),
              let success = results[route.id]?.lastSuccess, success.requestedAt == link.requestedAt,
              EstimatePolicy.retained(success.requestedAt, at: now) else { return nil }
        let origin: SelectedPlace
        switch route.origin {
        case .fixed(let place): origin = place
        case .currentLocation: guard let place = captured[route.id] else { return nil }; origin = place
        }
        return MapsJourney(origin: origin, destination: route.destination, mode: route.mode)
    }
    public var didPublish: (() -> Void)?
    public func publish() {
        guard !stopped else { return }
        let now = clock(); expire(at: now)
        let snapshot = ResultSnapshot(session: session, publishedAt: now, routes: routes.compactMap { route in
            results[route.id].map { SnapshotRoute(result: $0, originContext: route.origin == .currentLocation ? "Captured previous location" : "Configured starting point", durationBasis: bases[route.id]) }
        })
        do { try publisher.publish(snapshot); publicationError = nil; didPublish?() }
        catch {
            publicationError = "Results could not be shared: \(error.localizedDescription)"
            do { try publisher.purge() } catch { publicationError! += "; previous snapshot could not be removed: \(error.localizedDescription)" }
        }
    }
    public func shutdown() {
        stopped = true; cancelActive?(); cancelActive = nil; activeID = nil; work?.cancel(); work = nil; results = [:]; windows = [:]; captured = [:]; bases = [:]; revisions = [:]
        do { try publisher.purge() } catch { publicationError = error.localizedDescription }
    }
}
