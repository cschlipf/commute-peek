import XCTest
import CommutePeekModel
@testable import CommutePeekApp

private final class SelectionMemory: RoutePersistence {
    var data: Data?
    var failsRead = false
    func read() throws -> Data? {
        if failsRead { throw RouteStoreError.unavailable }; return data
    }
    func write(_ data: Data) throws { self.data = data }
}
@MainActor private final class SelectionProvider: EstimateProviding {
    var calls = 0
    var didEstimate: (() -> Void)?
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        calls += 1; didEstimate?(); return ProviderEstimate(duration: 100, basis: .driving)
    }
}
@MainActor private final class SelectionLocation: CurrentLocationProviding {
    func currentLocation() async throws -> SelectedPlace { throw RouteStoreError.unavailable }
}
@MainActor private final class SelectionPublisher: SnapshotPublishing {
    var writes = 0
    func publish(_ snapshot: ResultSnapshot) throws { writes += 1 }
    func purge() throws {}
}
@MainActor final class MenuSelectionTests: XCTestCase {
    func testConfigurationLoadRetrySynchronizesWithoutCommittedEvents() async throws {
        for restoresExplicitChoice in [false, true] {
            let disk = SelectionMemory(), menuDisk = SelectionMemory()
            let saved = RouteStore(persistence: disk)
            let place = SelectedPlace(name: "Origin", address: "", latitude: 0, longitude: 0)
            for name in ["A", "B"] {
                try saved.save(RouteConfiguration(name: name, destination: place, origin: .fixed(place), mode: .driving))
            }
            if restoresExplicitChoice {
                let selection = MenuRouteSelection(persistence: menuDisk)
                selection.select(saved.routes[1].id, in: saved.routes.map(\.id))
            }
            let savedData = disk.data
            disk.failsRead = true
            let store = RouteStore(persistence: disk)
            XCTAssertFalse(store.isLoaded)
            let selection = MenuRouteSelection(persistence: menuDisk)
            let provider = SelectionProvider(), publisher = SelectionPublisher()
            let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
            let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: root) }
            let shared = SharedContainer(root: root)
            try shared.writeConfiguration([])
            let controller = ProducerController(store: store, menuSelection: selection, producer: producer, shared: shared)
            var events = 0
            _ = store.observe { _ in events += 1 }
            let selectionBeforeFailure = selection.routeID
            controller.reloadRoutes()
            XCTAssertFalse(store.isLoaded)
            XCTAssertEqual(selection.routeID, selectionBeforeFailure)
            XCTAssertTrue(try shared.readConfiguration().routes.isEmpty)
            XCTAssertTrue(producer.results.isEmpty)
            XCTAssertEqual(provider.calls, 0)
            XCTAssertEqual(disk.data, savedData)
            disk.failsRead = false
            let estimates = expectation(description: "Retry immediately requests saved estimates")
            estimates.expectedFulfillmentCount = 2
            provider.didEstimate = { estimates.fulfill() }
            controller.reloadRoutes()
            XCTAssertTrue(store.isLoaded)
            XCTAssertEqual(selection.routeID, saved.routes[restoresExplicitChoice ? 1 : 0].id)
            XCTAssertEqual(try shared.readConfiguration().routes, saved.routes)
            XCTAssertEqual(Set(producer.results.keys), Set(saved.routes.map(\.id)))
            XCTAssertEqual(events, 0)
            XCTAssertEqual(disk.data, savedData)
            await fulfillment(of: [estimates], timeout: 2)
            XCTAssertEqual(provider.calls, 2)
        }
    }
    func testStarOnlyWritesSelectionWithoutRefreshingOrPublishing() async throws {
        let store = RouteStore(persistence: SelectionMemory()), selection = MenuRouteSelection(persistence: SelectionMemory())
        let place = SelectedPlace(name: "Origin", address: "", latitude: 0, longitude: 0)
        for name in ["A", "B"] { try store.save(RouteConfiguration(name: name, destination: place, origin: .fixed(place), mode: .driving)) }
        selection.reconcile(store.routes.map(\.id))
        let provider = SelectionProvider(), publisher = SelectionPublisher()
        let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
        producer.configure(store.routes); await producer.refresh()
        let results = producer.results, writes = publisher.writes
        let controller = ProducerController(store: store, menuSelection: selection, producer: producer)
        controller.selectMenuRoute(store.routes[1].id)
        await Task.yield()
        XCTAssertEqual(selection.routeID, store.routes[1].id)
        XCTAssertEqual(provider.calls, 2)
        XCTAssertEqual(publisher.writes, writes)
        for route in store.routes { XCTAssertEqual(producer.results[route.id]?.lastSuccess, results[route.id]?.lastSuccess) }
        XCTAssertEqual(controller.glance(at: Date())?.route.id, store.routes[1].id)
    }
}
