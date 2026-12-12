import XCTest
@testable import CommutePeekApp

@MainActor final class CurrentLocationTests: XCTestCase {
    func testTechnicalReliabilityBounds() {
        let now = Date(timeIntervalSince1970: 10000)
        func valid(_ accuracy: Double = 250, age: Double = 120, latitude: Double = 48.78, longitude: Double = 9.18) -> Bool {
            CurrentLocationProvider.isReliable(latitude: latitude, longitude: longitude, accuracy: accuracy,
                                               timestamp: now.addingTimeInterval(-age), now: now)
        }
        XCTAssertTrue(valid())
        XCTAssertTrue(valid(0, age: 0))
        XCTAssertFalse(valid(250.001))
        XCTAssertFalse(valid(-0.001))
        XCTAssertFalse(valid(.nan))
        XCTAssertFalse(valid(age: 120.001))
        XCTAssertFalse(valid(age: -0.001))
        XCTAssertFalse(valid(age: .nan))
        XCTAssertFalse(valid(latitude: 90.001))
        XCTAssertFalse(valid(longitude: 180.001))
        XCTAssertFalse(valid(latitude: .infinity))
        XCTAssertFalse(valid(longitude: .nan))
        XCTAssertTrue(valid(latitude: 90, longitude: 180))
    }
}
