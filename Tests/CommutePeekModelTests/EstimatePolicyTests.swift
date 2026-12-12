import XCTest
@testable import CommutePeekModel

final class EstimatePolicyTests: XCTestCase {
    let t = Date(timeIntervalSince1970: 10000)
    func testTimeBoundsFailClosed() {
        XCTAssertTrue(EstimatePolicy.fresh(t, at: t.addingTimeInterval(600)))
        XCTAssertFalse(EstimatePolicy.fresh(t, at: t.addingTimeInterval(600.001)))
        XCTAssertTrue(EstimatePolicy.retained(t, at: t.addingTimeInterval(1799.999)))
        XCTAssertFalse(EstimatePolicy.retained(t, at: t.addingTimeInterval(1800)))
        XCTAssertFalse(EstimatePolicy.fresh(t, at: t.addingTimeInterval(-1)))
        XCTAssertFalse(EstimatePolicy.retained(t, at: Date(timeIntervalSince1970: .nan)))
    }
    func testTransitSameResponseAndMissingDeparture() throws {
        let response = ProviderEstimate(duration: 2880, departure: t.addingTimeInterval(360), arrival: t.addingTimeInterval(2880), basis: .transitDeparture)
        XCTAssertEqual(try response.validated(mode: .transit).0, 2520)
        XCTAssertThrowsError(try ProviderEstimate(duration: 2880, arrival: t.addingTimeInterval(2880), basis: .transitDeparture).validated(mode: .transit))
        XCTAssertEqual(try ProviderEstimate(duration: 2520, basis: .independentTransit).validated(mode: .transit).0, 2520)
        XCTAssertThrowsError(try ProviderEstimate(duration: -1, basis: .driving).validated(mode: .driving))
    }
    func testFivePriorUnroundedAndTolerance() {
        for (mean, tolerance) in [(1000.25, 120.0), (4000.25, 200.0125)] {
            for (delta, expected) in [(tolerance, Trend.stable), (-tolerance, .stable), (tolerance + 0.01, .increasing), (-tolerance - 0.01, .decreasing)] {
                var window = TrendWindow()
                for n in 0..<5 { XCTAssertNil(window.accept(duration: mean, requestedAt: t.addingTimeInterval(Double(n)*300), now: t.addingTimeInterval(Double(n)*300), basis: .driving, origin: nil)) }
                XCTAssertEqual(window.accept(duration: mean+delta, requestedAt: t.addingTimeInterval(1500), now: t.addingTimeInterval(1500), basis: .driving, origin: nil), expected)
                XCTAssertEqual(window.count, 5)
            }
        }
    }
    func testPriorSampleAgeUsesEvaluationTimeIncludingProviderLatency() {
        for elapsed in [2100.0, 2100.001, 2120] {
            var window = TrendWindow()
            for offset in [0.0, 500, 1000, 1500, 1800] {
                _ = window.accept(duration: 1000, requestedAt: t.addingTimeInterval(offset), now: t.addingTimeInterval(offset), basis: .driving, origin: nil)
            }
            let trend = window.accept(duration: 1000, requestedAt: t.addingTimeInterval(2080), now: t.addingTimeInterval(elapsed), basis: .driving, origin: nil)
            XCTAssertEqual(trend, elapsed == 2100 ? .stable : nil)
            XCTAssertEqual(window.count, elapsed == 2100 ? 5 : 1)
        }
    }
    func testGapAgeAndTimestampReset() {
        for age in [2100.0, 2100.001] {
            var w = TrendWindow()
            for offset in [0.0, 500, 1000, 1500, 1800] { _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(offset), now: t.addingTimeInterval(offset), basis: .driving, origin: nil) }
            XCTAssertEqual(w.accept(duration: 1000, requestedAt: t.addingTimeInterval(age), now: t.addingTimeInterval(age), basis: .driving, origin: nil), age == 2100 ? .stable : nil)
        }
        for gap in [600.0, 600.001, 0, -1] {
            var w = TrendWindow(); _ = w.accept(duration: 1000, requestedAt: t, now: t, basis: .driving, origin: nil)
            _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(gap), now: t.addingTimeInterval(gap), basis: .driving, origin: nil)
            XCTAssertEqual(w.count, gap == 600 ? 2 : 1)
        }
    }
    func testFixedAnchorAccumulatedMovementAndStaleBasisReset() {
        func place(_ meters: Double) -> SelectedPlace { SelectedPlace(name: "Origin", address: "", latitude: 0, longitude: meters / 6_371_000 * 180 / .pi) }
        XCTAssertEqual(EstimatePolicy.distance(place(0), place(250)), 250, accuracy: 1e-10)
        var w = TrendWindow()
        for n in 0..<5 { _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(Double(n)*100), now: t.addingTimeInterval(Double(n)*100), basis: .driving, origin: place(Double(n)*50)) }
        XCTAssertNotNil(w.accept(duration: 1000, requestedAt: t.addingTimeInterval(500), now: t.addingTimeInterval(500), basis: .driving, origin: place(250)))
        XCTAssertNil(w.accept(duration: 1000, requestedAt: t.addingTimeInterval(600), now: t.addingTimeInterval(600), basis: .driving, origin: place(251)))
        XCTAssertEqual(w.count, 1)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(700), now: t.addingTimeInterval(1300.001), basis: .driving, origin: place(251))
        XCTAssertEqual(w.count, 0)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(1400), now: t.addingTimeInterval(1400), basis: .driving, origin: nil)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(1500), now: t.addingTimeInterval(1500), basis: .independentTransit, origin: nil)
        XCTAssertEqual(w.count, 1)
    }
}
