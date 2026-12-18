import XCTest
import AppKit
import CommutePeekModel
@testable import CommutePeekApp

private final class SelectionMemory: RoutePersistence {
    var data: Data?
    var failsRead = false
    var failsWrite = false
    func read() throws -> Data? {
        if failsRead { throw RouteStoreError.unavailable }; return data
    }
    func write(_ data: Data) throws { if failsWrite { throw RouteStoreError.unavailable }; self.data = data }
}
@MainActor private final class SelectionProvider: EstimateProviding {
    var calls = 0
    var didEstimate: (() -> Void)?
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        calls += 1; didEstimate?(); return ProviderEstimate(duration: 100, basis: .driving)
    }
}
@MainActor private final class SelectionLocation: CurrentLocationProviding {
    var place: SelectedPlace?
    func currentLocation() async throws -> SelectedPlace { if let place { return place }; throw RouteStoreError.unavailable }
}
@MainActor private final class SelectionPublisher: SnapshotPublishing {
    var writes = 0
    func publish(_ snapshot: ResultSnapshot) throws { writes += 1 }
    func purge() throws {}
}
@MainActor final class MenuSelectionTests: XCTestCase {
    func testMapsRoutingNeverPresentsManagementAndRejectsStaleLinks() async throws {
        let store = RouteStore(persistence: SelectionMemory())
        let place = SelectedPlace(name: "Captured origin", address: "", latitude: 48, longitude: 9)
        try store.save(RouteConfiguration(name: "A", destination: place, origin: .fixed(place), mode: .driving))
        let route = store.routes[0], provider = SelectionProvider(), publisher = SelectionPublisher()
        let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
        producer.configure(store.routes); await producer.refresh()
        let requestedAt = try XCTUnwrap(producer.results[route.id]?.lastSuccess?.requestedAt)
        let link = MapsHandoff(routeID: route.id, revision: route.comparisonVersion, session: producer.session, requestedAt: requestedAt)
        var journeys: [MapsJourney] = [], management = 0, recoveries = 0
        let controller = ProducerController(store: store, producer: producer,
            mapsOpener: { journeys.append($0) }, managementPresenter: { management += 1 }, recoveryPresenter: { _, _ in recoveries += 1 })
        controller.handle(link.url)
        XCTAssertEqual(journeys.count, 1)
        XCTAssertEqual(journeys.first?.origin, place)
        XCTAssertEqual(management, 0)
        for raw in ["commutepeek://routes", "foreign://routes", "commutepeek://maps?bad=1"] { controller.handle(URL(string: raw)!) }
        XCTAssertEqual(management, 0)
        XCTAssertEqual(recoveries, 0)
        let coldProducer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
        let cold = ProducerController(store: store, producer: coldProducer,
            mapsOpener: { journeys.append($0) }, managementPresenter: { management += 1 }, recoveryPresenter: { _, _ in recoveries += 1 })
        cold.handle(link.url)
        producer.configure([])
        controller.handle(link.url)
        XCTAssertEqual(recoveries, 2)
        XCTAssertEqual(journeys.count, 1)
        XCTAssertEqual(management, 0)
        controller.showRoutes(); controller.showRoutes()
        XCTAssertEqual(management, 2)
        XCTAssertFalse(controller.applicationShouldHandleReopen(NSApplication.shared, hasVisibleWindows: false))
    }
}

@MainActor extension MenuSelectionTests {
    func testWidgetMenuSeparatesManagementRefreshAndMaps() async throws {
        let store = RouteStore(persistence: SelectionMemory())
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        try store.save(RouteConfiguration(name: "A", destination: place, origin: .fixed(place), mode: .driving))
        let provider = SelectionProvider(), publisher = SelectionPublisher()
        let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
        producer.configure(store.routes)
        var management = 0, maps = 0
        let controller = ProducerController(store: store, producer: producer, mapsOpener: { _ in maps += 1 }, managementPresenter: { management += 1 })
        let menu = controller.widgetActionsMenu()
        XCTAssertEqual(menu.items.map(\.title), ["Edit Routes…", "Refresh Routes"])
        XCTAssertEqual(management, 0)
        XCTAssertEqual(provider.calls, 0)
        menu.performActionForItem(at: 0)
        XCTAssertEqual(management, 1)
        XCTAssertEqual(provider.calls, 0)
        let refreshed = expectation(description: "Refresh menu command reaches producer")
        provider.didEstimate = { refreshed.fulfill() }
        menu.performActionForItem(at: 1)
        await fulfillment(of: [refreshed], timeout: 2)
        XCTAssertEqual(provider.calls, 1)
        XCTAssertEqual(management, 1)
        XCTAssertEqual(maps, 0)
        let empty = ProducerController(store: RouteStore(persistence: SelectionMemory())).widgetActionsMenu()
        XCTAssertTrue(empty.items[0].isEnabled)
        XCTAssertFalse(empty.items[1].isEnabled)
    }
    func testReorderReadWithPreviousDisplayTickKeepsPublishedSuccess() async throws {
        let store = RouteStore(persistence: SelectionMemory())
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        for name in ["A", "B"] { try store.save(RouteConfiguration(name: name, destination: place, origin: .fixed(place), mode: .driving)) }
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let shared = SharedContainer(root: root), disk = FileResultSnapshots(url: shared.resultsURL)
        let provider = SelectionProvider()
        let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: disk)
        producer.configure(store.routes); await producer.refresh()
        let controller = ProducerController(store: store, producer: producer, shared: shared)
        let precedingTick = Date().addingTimeInterval(-1)
        let promoted = store.routes[1]
        try store.move(promoted.id, to: 0)
        controller.synchronizeRoutes()
        let glance = try XCTUnwrap(controller.glance(at: precedingTick))
        XCTAssertEqual(glance.route.id, promoted.id)
        XCTAssertEqual(glance.durationText, "2 min")
        XCTAssertNotNil(glance.mapsHandoff)
        XCTAssertNotNil(try disk.readActive(at: Date())?.routes.first?.success)
        let widget = shared.orderedWidgetContents(count: 1, at: Date(), readAt: Date(), expectedSession: producer.session)
        guard case .glance(let row) = widget.first else { return XCTFail("Missing widget row") }
        XCTAssertEqual(row.durationText, "2 min")
        XCTAssertEqual(provider.calls, 2)
    }
    func testCurrentOriginHandoffUsesCapturedOriginWithoutRequestingClickLocation() async throws {
        let store = RouteStore(persistence: SelectionMemory()), location = SelectionLocation()
        let captured = SelectedPlace(name: "Captured", address: "", latitude: 48, longitude: 9)
        location.place = captured
        try store.save(RouteConfiguration(name: "Current", destination: captured, origin: .currentLocation, mode: .driving))
        let route = store.routes[0], provider = SelectionProvider(), publisher = SelectionPublisher()
        let producer = EstimateProducer(provider: provider, location: location, publisher: publisher)
        producer.configure(store.routes); await producer.refresh()
        let requestedAt = try XCTUnwrap(producer.results[route.id]?.lastSuccess?.requestedAt)
        let link = MapsHandoff(routeID: route.id, revision: route.comparisonVersion, session: producer.session, requestedAt: requestedAt)
        location.place = SelectedPlace(name: "Click location", address: "", latitude: 49, longitude: 10)
        var journeys: [MapsJourney] = [], management = 0
        let controller = ProducerController(store: store, producer: producer,
            mapsOpener: { journeys.append($0) }, managementPresenter: { management += 1 }, recoveryPresenter: { _, _ in XCTFail("Valid captured journey rejected") })
        controller.handle(link.url)
        XCTAssertEqual(journeys.count, 1)
        XCTAssertEqual(journeys.first?.origin, captured)
        XCTAssertEqual(provider.calls, 1)
        XCTAssertEqual(management, 0)
    }
}

@MainActor extension MenuSelectionTests {
    func testOrderDrivesMenuAcrossReorderRestartDeletionWithoutProviderQueries() async throws {
        let disk = SelectionMemory(), store = RouteStore(persistence: disk)
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        for name in ["A", "B", "C", "D", "E"] { try store.save(RouteConfiguration(name: name, destination: place, origin: .fixed(place), mode: .driving)) }
        let provider = SelectionProvider(), publisher = SelectionPublisher()
        let producer = EstimateProducer(provider: provider, location: SelectionLocation(), publisher: publisher)
        producer.configure(store.routes); await producer.refresh()
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let shared = SharedContainer(root: root)
        let controller = ProducerController(store: store, producer: producer, shared: shared)
        controller.synchronizeRoutes()
        XCTAssertEqual(controller.glance(at: Date())?.route.id, store.routes[0].id)
        let original = store.routes
        let success = producer.results[original[4].id]?.lastSuccess
        try store.move(original[4].id, to: 0)
        controller.synchronizeRoutes()
        XCTAssertEqual(controller.glance(at: Date())?.route.id, original[4].id)
        XCTAssertEqual(try shared.readConfiguration().routes, store.routes)
        XCTAssertEqual(producer.results[original[4].id]?.lastSuccess, success)
        XCTAssertEqual(provider.calls, 5)
        let restarted = ProducerController(store: RouteStore(persistence: disk))
        XCTAssertEqual(restarted.glance(at: Date())?.route.id, original[4].id)
        try store.remove(original[4].id)
        controller.synchronizeRoutes()
        XCTAssertEqual(controller.glance(at: Date())?.route.id, original[0].id)
        XCTAssertEqual(provider.calls, 5)
        for route in store.routes { try store.remove(route.id) }
        controller.synchronizeRoutes()
        XCTAssertNil(controller.glance(at: Date()))
    }
    func testConfigurationLoadRetrySynchronizesWithoutCommittedEdits() throws {
        let disk = SelectionMemory(), saved = RouteStore(persistence: disk)
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        try saved.save(RouteConfiguration(name: "A", destination: place, origin: .fixed(place), mode: .driving))
        let data = disk.data
        disk.failsRead = true
        let store = RouteStore(persistence: disk), controller = ProducerController(store: RouteStore(persistence: SelectionMemory()))
        XCTAssertFalse(store.isLoaded)
        XCTAssertNil(controller.glance(at: Date()))
        let tested = ProducerController(store: store)
        tested.reloadRoutes(); XCTAssertFalse(store.isLoaded)
        disk.failsRead = false
        tested.reloadRoutes()
        XCTAssertEqual(tested.glance(at: Date())?.route.id, saved.routes[0].id)
        XCTAssertEqual(disk.data, data)
    }
}
