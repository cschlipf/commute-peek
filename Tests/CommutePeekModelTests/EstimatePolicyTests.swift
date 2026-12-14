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
    func trend(_ minutes: [Double], offsets: [Double] = [0,300,600,900,1200,1500]) -> Trend? {
        var window = TrendWindow()
        var result: Trend?
        for (value, offset) in zip(minutes, offsets) {
            result = window.accept(duration: value * 60, requestedAt: t.addingTimeInterval(offset),
                now: t.addingTimeInterval(offset), basis: .driving, origin: nil)
        }
        XCTAssertEqual(window.count, min(5, minutes.count))
        return result
    }
    func testGradualChangesAndNoise() {
        XCTAssertEqual(trend([40,40.5,41,41.5,42,42.5]), .increasing)
        XCTAssertEqual(trend([42.5,42,41.5,41,40.5,40]), .decreasing)
        XCTAssertEqual(trend([40,41,40,41,40,41]), .stable)
        XCTAssertEqual(trend([40,40,40,40,40,40]), .stable)
    }
    func testSpikesStepAndLatestReversalDescribeWholeWindow() {
        XCTAssertEqual(trend([40,40,40,40,40,50]), .stable)
        XCTAssertEqual(trend([40,50,40,40,40,40]), .stable)
        XCTAssertEqual(trend([40,40,40,45,45,45]), .increasing)
        XCTAssertEqual(trend([40,45,45,45,45,45]), .stable)
        // Latest falling does not imply the whole observation window is falling.
        XCTAssertEqual(trend([40,40,40,40,40,50,45], offsets: [0,300,600,900,1200,1500,1800]), .increasing)
    }
    func testUnroundedAbsoluteAndRelativeThresholds() {
        // Binary-exact pair slopes make equality checks independent of rounding noise.
        let times = [0.0,256,512,768,1024,1280]
        for (center, limit) in [(1060.25,120.0),(4000.0,200.0)] {
            for (change, expected) in [(limit,Trend.stable),(-limit,.stable),(limit+0.1,.increasing),(-limit-0.1,.decreasing)] {
                let durations = (0..<6).map { (center + (Double($0)/5 - 0.5)*change)/60 }
                XCTAssertEqual(trend(durations, offsets: times), expected)
            }
        }
    }
    func testWarmupMinimumSpanAndIrregularTimestamps() {
        XCTAssertNil(trend([40,41,42,43,44]))
        XCTAssertNil(trend([40,41,42,43,44,45], offsets: [0,60,120,180,240,300]))
        XCTAssertNotNil(trend([40,41,42,43,44,45], offsets: [0,240,480,720,960,1200]))
        XCTAssertNil(trend([40,41,42,43,44,45], offsets: [0,240,480,720,960,1199]))
        let times = [0.0,240,540,900,1200,1500]
        XCTAssertEqual(trend(times.map { 40 + $0/600 }, offsets: times), .increasing)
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
        for n in 0..<5 { _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(Double(n)*300), now: t.addingTimeInterval(Double(n)*300), basis: .driving, origin: place(Double(n)*50)) }
        XCTAssertNotNil(w.accept(duration: 1000, requestedAt: t.addingTimeInterval(1500), now: t.addingTimeInterval(1500), basis: .driving, origin: place(250)))
        XCTAssertNil(w.accept(duration: 1000, requestedAt: t.addingTimeInterval(1800), now: t.addingTimeInterval(1800), basis: .driving, origin: place(251)))
        XCTAssertEqual(w.count, 1)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(1900), now: t.addingTimeInterval(2500.001), basis: .driving, origin: place(251))
        XCTAssertEqual(w.count, 0)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(2600), now: t.addingTimeInterval(2600), basis: .driving, origin: nil)
        _ = w.accept(duration: 1000, requestedAt: t.addingTimeInterval(2700), now: t.addingTimeInterval(2700), basis: .independentTransit, origin: nil)
        XCTAssertEqual(w.count, 1)
    }
}
