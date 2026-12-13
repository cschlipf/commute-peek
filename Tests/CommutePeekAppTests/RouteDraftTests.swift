import XCTest
import CommutePeekModel
@testable import CommutePeekApp

final class RouteDraftTests: XCTestCase {
    func testBothExplicitModesAndEditIdentitySurviveDraftChanges() {
        let place = SelectedPlace(name: "Library", address: "Stuttgart", latitude: 48, longitude: 9)
        for mode in TravelMode.allCases {
            let saved = RouteConfiguration(name: "Library", destination: place, origin: .currentLocation, mode: mode)
            var draft = RouteDraft(route: saved)
            XCTAssertEqual(draft.mode, mode)
            XCTAssertEqual(draft.configuration(destination: place, fixedOrigin: nil), saved)
            draft.mode = mode == .driving ? .transit : .driving
            let changed = draft.configuration(destination: place, fixedOrigin: nil)
            XCTAssertEqual(changed?.mode, draft.mode)
            XCTAssertEqual(changed?.id, saved.id)
            XCTAssertEqual(saved.mode, mode)
            draft.mode = nil
            XCTAssertNil(draft.configuration(destination: place, fixedOrigin: nil))
        }
    }
    func testRequiredFieldsAndOriginsWithoutLocationServices() {
        let place = SelectedPlace(name: "Library", address: "Stuttgart", latitude: 48, longitude: 9)
        var draft = RouteDraft()
        XCTAssertNil(draft.mode); XCTAssertFalse(draft.usesFixedOrigin)
        XCTAssertNil(draft.configuration(destination: place, fixedOrigin: nil))
        draft.name = " \n "; draft.mode = .driving
        XCTAssertNil(draft.configuration(destination: place, fixedOrigin: nil))
        draft.name = "Office"
        XCTAssertNil(draft.configuration(destination: nil, fixedOrigin: nil))
        XCTAssertEqual(draft.configuration(destination: place, fixedOrigin: nil)?.origin, .currentLocation)
        draft.usesFixedOrigin = true
        XCTAssertNil(draft.configuration(destination: place, fixedOrigin: nil))
        let route = draft.configuration(destination: place, fixedOrigin: place)!
        XCTAssertEqual(route.origin, .fixed(place))
        let edited = RouteDraft(route: route)
        XCTAssertEqual(edited.configuration(destination: place, fixedOrigin: place), route)
    }
}
