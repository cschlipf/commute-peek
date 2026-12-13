import XCTest
@testable import CommutePeekModel

@MainActor final class MenuRouteSelectionTests: XCTestCase {
    let a = RouteID("a"), b = RouteID("b"), c = RouteID("c")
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
