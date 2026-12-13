import XCTest
@testable import CommutePeekModel

@MainActor final class MenuRouteSelectionTests: XCTestCase {
    let a = RouteID("a"), b = RouteID("b"), c = RouteID("c")
    func testRemovalCopyMatchesReconciliationForEveryPosition() {
        let routes = [a,b,c].enumerated().map { index, id in
            RouteConfiguration(id: id, name: "Route \(index)", destination: SelectedPlace(name: "End", address: "", latitude: 48, longitude: 9), origin: .currentLocation, mode: .driving)
        }
        for (index, route) in routes.enumerated() {
            let selection = MenuRouteSelection(persistence: MemoryPersistence())
            selection.reconcile(routes.map(\.id)); selection.select(route.id, in: routes.map(\.id))
            let message = MenuRouteSelection.removalMessage(for: route.id, selected: selection.routeID, routes: routes)
            selection.reconcile(routes.filter { $0.id != route.id }.map(\.id))
            XCTAssertEqual(selection.routeID, routes[(index+1) % routes.count].id)
            XCTAssertTrue(message.contains("“\(routes[(index+1) % routes.count].name)”"))
            XCTAssertFalse(MenuRouteSelection.removalMessage(for: routes[(index+1) % routes.count].id, selected: route.id, routes: routes).contains("menu bar"))
        }
        let only = [routes[0]]
        XCTAssertTrue(MenuRouteSelection.removalMessage(for: a, selected: a, routes: only).contains("app icon"))
        let selection = MenuRouteSelection(persistence: MemoryPersistence())
        selection.reconcile([a]); selection.reconcile([]); XCTAssertNil(selection.routeID)
    }
    func testRestartReorderDeletionAndWrap() {
        let disk = MemoryPersistence(), order = [a, b, c]
        let selection = MenuRouteSelection(persistence: disk)
        selection.reconcile(order); XCTAssertEqual(selection.routeID, a)
        selection.select(b, in: order)
        selection.reconcile([c, b, a]); XCTAssertEqual(selection.routeID, b)
        let restarted = MenuRouteSelection(persistence: disk)
        restarted.reconcile([c, b, a]); XCTAssertEqual(restarted.routeID, b)
        restarted.reconcile([c, a]); XCTAssertEqual(restarted.routeID, a)
        restarted.reconcile([c]); XCTAssertEqual(restarted.routeID, c)
        restarted.reconcile([]); XCTAssertNil(restarted.routeID)
        selection.reconcile([a, b, c]); selection.select(c, in: order)
        selection.reconcile([a, b]); XCTAssertEqual(selection.routeID, a)
    }
    func testFailureDoesNotClaimSuccessAndCorruptionIsVisible() {
        let disk = MemoryPersistence(), selection = MenuRouteSelection(persistence: MemoryPersistence())
        selection.reconcile([a, b]); selection.select(b, in: [a, b])
        let tested = MenuRouteSelection(persistence: disk)
        tested.reconcile([a, b]); disk.failsWrite = true
        tested.select(a, in: [a,b]); XCTAssertNil(tested.error)
        tested.select(b, in: [a, b]); XCTAssertEqual(tested.routeID, a); XCTAssertNotNil(tested.error)
        tested.reconcile([b]); XCTAssertEqual(tested.routeID, a); XCTAssertNotNil(tested.error)
        disk.failsWrite = false; disk.data = Data("bad".utf8)
        let bad = MenuRouteSelection(persistence: disk)
        bad.reconcile([a, b]); XCTAssertNil(bad.routeID); XCTAssertNotNil(bad.error)
        XCTAssertEqual(disk.data, Data("bad".utf8))
        bad.select(b, in: [a, b]); XCTAssertEqual(bad.routeID, b); XCTAssertNil(bad.error)
    }
    func testMissingRestoredIdentityAndReadFailureAreVisible() {
        let disk = MemoryPersistence(), saved = MenuRouteSelection(persistence: MemoryPersistence())
        saved.reconcile([a])
        let original = MenuRouteSelection(persistence: disk)
        original.reconcile([a,b]); original.select(b, in: [a,b])
        let restored = MenuRouteSelection(persistence: disk)
        restored.reconcile([a]); XCTAssertEqual(restored.routeID, a); XCTAssertNotNil(restored.error)
        restored.select(a, in: [a]); XCTAssertNil(restored.error)
        disk.failsRead = true
        let unavailable = MenuRouteSelection(persistence: disk)
        unavailable.reconcile([a,b]); XCTAssertNil(unavailable.routeID); XCTAssertNotNil(unavailable.error)
    }
    func testAtomicRoundTripAndConfigurationOnly() throws {
        let dir = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let disk = FileRoutePersistence(url: dir.appending(path: "menu.json"))
        let selection = MenuRouteSelection(persistence: disk)
        selection.reconcile([a,b]); selection.select(b, in: [a,b])
        XCTAssertEqual(MenuRouteSelection(persistence: disk).routeID, b)
        let fields = try XCTUnwrap(JSONSerialization.jsonObject(with: XCTUnwrap(disk.read())) as? [String: Any])
        XCTAssertEqual(Set(fields.keys), ["version", "routeID"])
    }
}
