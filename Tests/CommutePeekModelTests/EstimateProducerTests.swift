import XCTest
@testable import CommutePeekModel

@MainActor final class TestProvider: EstimateProviding {
    var calls: [RouteID] = []; var fail = false; var duration: TimeInterval = 1000; var hook: (() -> Void)?
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        calls.append(route.id); hook?(); await Task.yield()
        if fail { throw RouteFailure(message: "Throttled") }
        return ProviderEstimate(duration: duration, basis: .driving)
    }
}
@MainActor final class TestLocation: CurrentLocationProviding {
    var denied = false
    var place = SelectedPlace(name: "Origin", address: "", latitude: 0, longitude: 0)
    func currentLocation() async throws -> SelectedPlace {
        if denied { throw RouteFailure(message: "Location access denied. Open Location Settings or Edit Route.") }
        return place
    }
}
@MainActor final class TestPublisher: SnapshotPublishing {
    var snapshots: [ResultSnapshot] = []; var fail = false; var purges = 0
    func publish(_ snapshot: ResultSnapshot) throws { if fail { throw RouteFailure(message: "Disk full") }; snapshots.append(snapshot) }
    func purge() throws { purges += 1 }
}
@MainActor final class EstimateProducerTests: XCTestCase {
    let t = Date(timeIntervalSince1970: 10000)
    func route(_ n: Int, current: Bool = false) -> RouteConfiguration {
        let place = SelectedPlace(name: "Public place", address: "", latitude: 0, longitude: 0)
        return RouteConfiguration(id: RouteID("\(n)"), name: "Route \(n)", destination: place, origin: current ? .currentLocation : .fixed(place), mode: .driving)
    }
    func testFiveSequentialIsolationFailureRecoveryExpiryAndRestart() async {
        let p = TestProvider(), l = TestLocation(), disk = TestPublisher(); var now = t
        let producer = EstimateProducer(provider: p, location: l, publisher: disk, clock: { now })
        let routes = (0..<5).map { route($0, current: $0 == 1) }; producer.configure(routes)
        l.denied = true
        // Recursive refresh while provider awaits must never overlap.
        p.hook = { Task { await producer.refresh() } }
        await producer.refresh(); p.hook = nil
        XCTAssertEqual(p.calls, [routes[0].id, routes[2].id, routes[3].id, routes[4].id])
        XCTAssertNil(producer.results[routes[1].id]?.lastSuccess)
        l.denied = false; now = t.addingTimeInterval(300); await producer.refresh()
        XCTAssertNotNil(producer.results[routes[1].id]?.lastSuccess)
        p.fail = true; now = t.addingTimeInterval(600); await producer.refresh()
        let record = disk.snapshots.last!.routes[0].presentation(at: now)
        XCTAssertEqual(record.availability, .previous); XCTAssertEqual(record.successfulRequestedAt, t.addingTimeInterval(300)); XCTAssertNil(record.trend)
        now = t.addingTimeInterval(2100); await producer.refresh()
        XCTAssertNil(producer.results[routes[0].id]?.lastSuccess)
        p.fail = false; await producer.refresh(); XCTAssertNotNil(producer.results[routes[0].id]?.lastSuccess)
        producer.shutdown(); XCTAssertTrue(producer.results.isEmpty)
        let next = EstimateProducer(provider: p, location: l, publisher: disk)
        XCTAssertNotEqual(next.session, producer.session); XCTAssertTrue(next.results.isEmpty)
    }
    func testRobustTrendReachesSnapshotAndFailureRestartsWarmup() async {
        let provider = TestProvider(), disk = TestPublisher(); var now = t
        let producer = EstimateProducer(provider: provider, location: TestLocation(), publisher: disk, clock: { now })
        producer.configure([route(1)])
        for (index, minutes) in [40.0,40.5,41,41.5,42,42.5].enumerated() {
            now = t.addingTimeInterval(Double(index)*300); provider.duration = minutes*60
            await producer.refresh()
            XCTAssertEqual(disk.snapshots.last!.routes[0].success?.trend, index == 5 ? .increasing : nil)
        }
        provider.fail = true; now = now.addingTimeInterval(300); await producer.refresh()
        XCTAssertNil(disk.snapshots.last!.routes[0].presentation(at: now).trend)
        provider.fail = false
        for index in 0..<6 {
            now = now.addingTimeInterval(300); provider.duration = (45-Double(index)*0.5)*60
            await producer.refresh()
            XCTAssertEqual(disk.snapshots.last!.routes[0].success?.trend, index == 5 ? .decreasing : nil)
        }
    }
    func testRenameReorderEditDeleteFenceAndPublicationFailure() async {
        let p = TestProvider(), disk = TestPublisher()
        let producer = EstimateProducer(provider: p, location: TestLocation(), publisher: disk, clock: { self.t })
        var a = route(1); let b = route(2); producer.configure([a,b]); await producer.refresh()
        let previous = producer.results[a.id]?.lastSuccess
        a.name = "Renamed"; producer.configure([b,a]); XCTAssertEqual(producer.results[a.id]?.lastSuccess, previous)
        p.hook = { a.mode = .transit; producer.configure([a]) }
        await producer.refresh(); XCTAssertNil(producer.results[a.id]?.lastSuccess); XCTAssertNil(producer.results[b.id])
        p.hook = { producer.configure([]) }; await producer.refresh(); XCTAssertTrue(producer.results.isEmpty)
        disk.fail = true; producer.publish(); XCTAssertNotNil(producer.publicationError)
    }
    func testShutdownRejectsCallbackAndRemovesPayload() async {
        let p = TestProvider(), disk = TestPublisher()
        let producer = EstimateProducer(provider: p, location: TestLocation(), publisher: disk, clock: { self.t })
        producer.configure([route(1)])
        p.hook = { producer.shutdown() }
        await producer.refresh()
        XCTAssertTrue(producer.results.isEmpty)
        XCTAssertEqual(disk.purges, 2)
    }
    func testMovedOriginIsPublishedBeforeSuspendedProviderCompletes() async {
        let provider = TestProvider(), location = TestLocation(), disk = TestPublisher()
        let producer = EstimateProducer(provider: provider, location: location, publisher: disk, clock: { self.t })
        producer.configure([route(1, current: true)])
        await producer.refresh()
        XCTAssertNotNil(disk.snapshots.last!.routes[0].success)
        location.place.latitude = 1
        var inspectedDuringCall = false
        provider.hook = {
            inspectedDuringCall = true
            XCTAssertNil(disk.snapshots.last!.routes[0].success)
            XCTAssertTrue(disk.snapshots.last!.routes[0].isLoading)
        }
        await producer.refresh()
        XCTAssertTrue(inspectedDuringCall)
    }
    func testUnknownThenMovementInvalidatesBeforeFailedProvider() async {
        let p = TestProvider(), l = TestLocation(), disk = TestPublisher(); var now = t
        let producer = EstimateProducer(provider: p, location: l, publisher: disk, clock: { now })
        let a = route(1, current: true); producer.configure([a]); await producer.refresh()
        l.denied = true; now = t.addingTimeInterval(300); await producer.refresh()
        XCTAssertEqual(disk.snapshots.last!.routes[0].presentation(at: now).availability, .previous)
        l.denied = false; l.place.latitude = 1; p.fail = true; await producer.refresh()
        XCTAssertNil(producer.results[a.id]?.lastSuccess)
    }
}
