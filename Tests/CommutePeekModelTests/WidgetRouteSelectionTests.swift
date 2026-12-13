import XCTest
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
