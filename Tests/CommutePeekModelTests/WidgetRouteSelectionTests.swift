import XCTest
import Foundation
@testable import CommutePeekModel
final class WidgetRouteSelectionTests: XCTestCase {
    func testIndependentSlotsPreserveMissingAndDuplicates() {
        let a = RouteID("a"), b = RouteID("b"), c = RouteID("c")
        XCTAssertEqual(WidgetRouteSelection.slots([a], available: [c,b,a]), [.route(a)])
        XCTAssertEqual(WidgetRouteSelection.slots([b,c], available: [c,b,a]), [.route(b), .route(c)])
        XCTAssertEqual(WidgetRouteSelection.slots([b,c], available: [c,a]), [.missingRoute, .route(c)])
        XCTAssertEqual(WidgetRouteSelection.slots([b,b], available: [a,b]), [.route(b), .duplicateRoute])
        XCTAssertEqual(WidgetRouteSelection.slots([nil,a], available: [a]), [.chooseRoute, .route(a)])
        XCTAssertEqual(WidgetRouteSelection.slots([a], available: []), [.missingRoute])
    }
}

@MainActor final class WidgetRecoveryTests: XCTestCase {
    func testSyntheticSetupMissingEmptyAndStorageStates() throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let container = SharedContainer(root: root)
        let route = RouteConfiguration(name: "Synthetic", destination: SelectedPlace(name: "End", address: "", latitude: 48, longitude: 9), origin: .currentLocation, mode: .driving)
        let now = Date(), session = UUID()
        var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
        let token = result.startAttempt(at: now)
        result.complete(token, with: .success(RouteSuccess(duration: 1200, requestedAt: now, trend: .decreasing)))
        let snapshot = ResultSnapshot(session: session, publishedAt: now, routes: [SnapshotRoute(result: result, originContext: "Synthetic")])
        try FileResultSnapshots(url: container.resultsURL).publish(snapshot)
        func contents(_ ids: [RouteID?]) -> [WidgetRouteContent] { container.widgetContents(ids: ids, at: now, readAt: now, expectedSession: session) }
        func recovery(_ value: WidgetRouteContent) -> WidgetRecovery? { if case .recovery(let state) = value { state } else { nil } }
        try container.writeConfiguration([])
        XCTAssertEqual(recovery(contents([nil])[0]), .noSavedRoutes)
        try container.writeConfiguration([route])
        XCTAssertEqual(recovery(contents([nil])[0]), .chooseRoute)
        let missing = RouteID("deleted")
        XCTAssertEqual(recovery(contents([missing])[0]), .missingRoute)
        let mixed = contents([missing, route.id])
        XCTAssertEqual(recovery(mixed[0]), .missingRoute)
        if case .glance(let glance) = mixed[1] { XCTAssertEqual(glance.route.id, route.id); XCTAssertEqual(glance.result?.duration, 1200); XCTAssertEqual(glance.result?.trend, .decreasing) } else { XCTFail("Valid slot must survive") }
        XCTAssertEqual(recovery(contents([route.id, route.id])[1]), .duplicateRoute)
        try Data("corrupt configuration".utf8).write(to: container.configurationURL)
        XCTAssertEqual(recovery(contents([route.id])[0]), .storageUnavailable)
        XCTAssertEqual(WidgetRecovery.resolve(slot: .missingRoute, hasRoutes: false), .noSavedRoutes)
        XCTAssertFalse(WidgetRecovery.missingRoute.message.contains("add"))
    }
}
