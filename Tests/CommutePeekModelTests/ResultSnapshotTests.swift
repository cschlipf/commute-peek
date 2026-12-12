import XCTest
@testable import CommutePeekModel
@MainActor final class ResultSnapshotTests: XCTestCase {
    func testReaderSessionFreshnessExpiryPastDepartureAndPurge() throws {
        let t = Date(timeIntervalSince1970: 10000), session = UUID()
        let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + "/results.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let file = FileResultSnapshots(url: url)
        var result = RouteResult(routeID: RouteID("r"), comparisonVersion: ComparisonVersion("v"))
        let token = result.startAttempt(at: t)
        result.complete(token, with: .success(RouteSuccess(duration: 2520, requestedAt: t, trend: .stable, departure: t.addingTimeInterval(360))))
        let snapshot = ResultSnapshot(session: session, publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Captured previous location")])
        try file.publish(snapshot)
        XCTAssertEqual(try url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        XCTAssertEqual(try file.read(session: session, at: t.addingTimeInterval(600))?.first?.presentation(at: t.addingTimeInterval(600)).availability, .current)
        XCTAssertNil(try file.read(session: session, at: t.addingTimeInterval(600))?.first?.presentation(at: t.addingTimeInterval(600)).actionableDeparture)
        XCTAssertEqual(try file.read(session: session, at: t.addingTimeInterval(600.001))?.first?.presentation(at: t.addingTimeInterval(600.001)).availability, .previous)
        XCTAssertNotNil(try file.read(session: session, at: t.addingTimeInterval(1799.999))?.first?.success)
        XCTAssertNil(try file.read(session: session, at: t.addingTimeInterval(1800))?.first?.success)
        try file.publish(snapshot); XCTAssertNil(try file.read(session: UUID(), at: t)); XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        XCTAssertNil(snapshot.validated(session: session, at: t.addingTimeInterval(-1)))
        let data = try JSONEncoder().encode(snapshot); let text = String(decoding: data, as: UTF8.self)
        XCTAssertFalse(text.contains("latitude")); XCTAssertFalse(text.contains("samples"))
    }
}
