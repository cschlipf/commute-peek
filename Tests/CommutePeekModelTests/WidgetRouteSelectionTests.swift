import XCTest
@testable import CommutePeekModel

@MainActor final class WidgetOrderTests: XCTestCase {
    func testZeroOneTwoFiveAndCurrentOrderOnEveryRead() throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let container = SharedContainer(root: root), now = Date(), session = UUID()
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        let routes = (0..<5).map { RouteConfiguration(name: "Route \($0)", destination: place, origin: .fixed(place), mode: .driving) }
        let snapshot = ResultSnapshot(session: session, publishedAt: now, routes: routes.map { route in
            var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
            let token = result.startAttempt(at: now)
            result.complete(token, with: .success(RouteSuccess(duration: 100, requestedAt: now)))
            return SnapshotRoute(result: result, originContext: "")
        })
        try FileResultSnapshots(url: container.resultsURL).publish(snapshot)
        func contents(_ expected: UUID? = session) -> [WidgetRouteContent] {
            container.orderedWidgetContents(count: 5, at: now, readAt: now, expectedSession: expected)
        }
        func glance(_ content: WidgetRouteContent) -> GlancePresentation? { if case .glance(let value) = content { value } else { nil } }
        func recovery(_ content: WidgetRouteContent) -> WidgetRecovery? { if case .recovery(let value) = content { value } else { nil } }
        for count in [0, 1, 2, 5] {
            try container.writeConfiguration(Array(routes.prefix(count)))
            let rows = contents()
            XCTAssertEqual(rows.count, 5)
            for index in 0..<5 {
                if index < count {
                    XCTAssertEqual(glance(rows[index])?.route.id, routes[index].id)
                    XCTAssertNotNil(glance(rows[index])?.mapsHandoff)
                } else { XCTAssertEqual(recovery(rows[index]), count == 0 ? .noSavedRoutes : .addAnotherRoute) }
            }
        }
        // An existing timeline's session is reused; it carries no IDs that can override a new order.
        try container.writeConfiguration([routes[4], routes[2], routes[0]])
        XCTAssertEqual(contents().compactMap { glance($0)?.route.id }, [routes[4].id, routes[2].id, routes[0].id])
        let restarted = SharedContainer(root: root)
        XCTAssertEqual(restarted.orderedWidgetContents(count: 1, at: now, readAt: now, expectedSession: session).compactMap { glance($0)?.route.id }, [routes[4].id])
        try container.writeConfiguration([routes[2], routes[0]])
        XCTAssertEqual(contents().compactMap { glance($0)?.route.id }, [routes[2].id, routes[0].id])
        XCTAssertTrue(contents(UUID()).compactMap { glance($0) }.allSatisfy { $0.result == nil && $0.mapsHandoff == nil })
        XCTAssertTrue(contents(nil).compactMap { glance($0) }.allSatisfy { $0.result == nil })
        // Cosmetic edits retain each row's own accepted result; semantic edits do not.
        var renamed = routes[2]
        renamed.name = "Cosmetic rename"
        try container.writeConfiguration([renamed, routes[0]])
        XCTAssertEqual(glance(contents()[0])?.route.name, "Cosmetic rename")
        XCTAssertNotNil(glance(contents()[0])?.result)
        XCTAssertEqual(container.orderedWidgetContents(count: 99, at: now, readAt: now, expectedSession: session).count, 5)
        XCTAssertTrue(container.orderedWidgetContents(count: -1, at: now, readAt: now, expectedSession: session).isEmpty)
        var edited = routes[2]
        edited.destination = SelectedPlace(name: "Changed", address: "", latitude: 49, longitude: 10)
        // RouteStore assigns a new comparison revision for semantic edits.
        edited = RouteConfiguration(id: edited.id, name: "Renamed", destination: edited.destination, origin: edited.origin, mode: edited.mode)
        try container.writeConfiguration([edited, routes[0]])
        XCTAssertNil(glance(contents()[0])?.result)
        XCTAssertNotNil(glance(contents()[1])?.result)
        try Data("invalid".utf8).write(to: container.configurationURL)
        XCTAssertEqual(contents().compactMap { recovery($0) }, Array(repeating: .storageUnavailable, count: 5))
    }
    func testRemovalGuidanceExplainsOrderedPromotionAndSetup() {
        let place = SelectedPlace(name: "Origin", address: "", latitude: 48, longitude: 9)
        let routes = ["A", "B", "C"].map { RouteConfiguration(name: $0, destination: place, origin: .fixed(place), mode: .driving) }
        XCTAssertTrue(OrderedRoutes.removalMessage(for: routes[0].id, routes: routes).contains("“B” will appear in the menu bar and Small widget"))
        XCTAssertTrue(OrderedRoutes.removalMessage(for: routes[1].id, routes: routes).contains("“A” and “C”"))
        XCTAssertTrue(OrderedRoutes.removalMessage(for: routes[0].id, routes: [routes[0]]).contains("app icon"))
        XCTAssertTrue(OrderedRoutes.removalMessage(for: routes[1].id, routes: Array(routes.prefix(2))).contains("add another route"))
    }
}
