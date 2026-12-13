import XCTest
import CommutePeekModel
@testable import CommutePeekApp

private final class SelectionMemory: RoutePersistence {
    var data: Data?
    func read() throws -> Data? { data }
    func write(_ data: Data) throws { self.data = data }
}
@MainActor private final class SelectionProvider: EstimateProviding {
    var calls = 0
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        calls += 1; return ProviderEstimate(duration: 100, basis: .driving)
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
