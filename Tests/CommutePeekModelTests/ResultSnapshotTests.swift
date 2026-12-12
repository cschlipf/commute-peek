import XCTest
@testable import CommutePeekModel
@MainActor final class ResultSnapshotTests: XCTestCase {
    func testCoordinatedConcurrentPublicationSurvivesOldSessionCleanup() throws {
        for sameSession in [false, true] {
            let t = Date(timeIntervalSince1970: 10000), oldSession = UUID()
            let newSession = sameSession ? oldSession : UUID()
            let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + "/results.json")
            defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
            let file = FileResultSnapshots(url: url)
            var result = RouteResult(routeID: RouteID("r"), comparisonVersion: ComparisonVersion("v"))
            let token = result.startAttempt(at: t)
            result.complete(token, with: .success(RouteSuccess(duration: 1000, requestedAt: t)))
            try file.publish(ResultSnapshot(session: oldSession, publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Fixed")]))
            let newer = ResultSnapshot(session: newSession, publishedAt: t.addingTimeInterval(1800), routes: [])
            let newerData = try JSONEncoder().encode(newer)
            let acquired = DispatchSemaphore(value: 0), release = DispatchSemaphore(value: 0), finished = DispatchSemaphore(value: 0)
            DispatchQueue.global().async {
                let coordinator = NSFileCoordinator(filePresenter: nil)
                var error: NSError?
                coordinator.coordinate(writingItemAt: url, options: .forMerging, error: &error) { target in
                    acquired.signal()
                    _ = release.wait(timeout: .now() + 5)
                    try? newerData.write(to: target, options: .atomic)
                }
                finished.signal()
            }
            XCTAssertEqual(acquired.wait(timeout: .now() + 5), .success)
            release.signal()
            // This obsolete expiration read must wait for the other coordinated writer,
            // then reject the new session without removing or rewriting its payload.
            let read = try file.read(session: oldSession, at: t.addingTimeInterval(1800))
            if sameSession { XCTAssertEqual(read?.count, 0) } else { XCTAssertNil(read) }
            XCTAssertEqual(finished.wait(timeout: .now() + 5), .success)
            XCTAssertEqual(try Data(contentsOf: url), newerData)
            XCTAssertNotNil(try file.read(session: newSession, at: t.addingTimeInterval(1800)))
        }
    }
    func testHostAbsentInitialLoadingExpiresAtSnapshotFreshnessBoundary() throws {
        let t = Date(timeIntervalSince1970: 10000), session = UUID()
        let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + "/results.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let file = FileResultSnapshots(url: url)
        var result = RouteResult(routeID: RouteID("pending"), comparisonVersion: ComparisonVersion("v"))
        _ = result.startAttempt(at: t)
        let snapshot = ResultSnapshot(session: session, publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Fixed")])
        try file.publish(snapshot)
        for age in [600.0, 600.001] {
            let now = t.addingTimeInterval(age)
            XCTAssertEqual(snapshot.validated(session: session, at: now)?.first?.isLoading, age == 600)
            let route = try XCTUnwrap(file.read(session: session, at: now)?.first)
            XCTAssertEqual(route.presentation(at: now).isLoading, age == 600)
            XCTAssertEqual(route.presentation(at: now).availability, .unavailable)
        }
        let cleaned = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: url))
        XCTAssertEqual(cleaned.publishedAt, t)
        XCTAssertFalse(cleaned.routes[0].isLoading)
    }
    func testExpiryCleanupDoesNotRenewLoadingFreshness() throws {
        let t = Date(timeIntervalSince1970: 10000), session = UUID()
        let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + "/results.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let file = FileResultSnapshots(url: url)
        var result = RouteResult(routeID: RouteID("r"), comparisonVersion: ComparisonVersion("v"))
        let old = t.addingTimeInterval(-1200)
        let token = result.startAttempt(at: old)
        result.complete(token, with: .success(RouteSuccess(duration: 1000, requestedAt: old)))
        _ = result.startAttempt(at: t)
        try file.publish(ResultSnapshot(session: session, publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Fixed")]))
        let boundary = try XCTUnwrap(file.read(session: session, at: t.addingTimeInterval(600))?.first)
        XCTAssertNil(boundary.success)
        XCTAssertTrue(boundary.isLoading)
        let cleaned = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: url))
        XCTAssertEqual(cleaned.publishedAt, t)
        XCTAssertEqual(try file.read(session: session, at: t.addingTimeInterval(600.001))?.first?.isLoading, false)
    }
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
        try file.publish(snapshot)
        let before = try Data(contentsOf: url)
        XCTAssertNil(try file.read(session: UUID(), at: t))
        XCTAssertEqual(try Data(contentsOf: url), before)
        XCTAssertNil(snapshot.validated(session: session, at: t.addingTimeInterval(-1)))
        let data = try JSONEncoder().encode(snapshot); let text = String(decoding: data, as: UTF8.self)
        XCTAssertFalse(text.contains("latitude")); XCTAssertFalse(text.contains("samples"))
    }
}
