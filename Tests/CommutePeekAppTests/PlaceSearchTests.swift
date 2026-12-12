import XCTest
import CommutePeekModel
@testable import CommutePeekApp

@MainActor final class ControlledSearch: PlaceSearchService {
    var pending: [String: CheckedContinuation<[SelectedPlace], Error>] = [:]
    func search(_ query: String) async throws -> [SelectedPlace] {
        try await withCheckedThrowingContinuation { pending[query] = $0 }
    }
}
final class PlaceSearchTests: XCTestCase {
    @MainActor func testStatesRetryAndObsoleteCompletions() async {
        let service = ControlledSearch(); let search = PlaceSearch(service: service)
        let place = SelectedPlace(name: "Place", address: "Address", latitude: 1, longitude: 2)
        search.query = "old"; search.search(); XCTAssertEqual(search.state, .searching)
        await Task.yield()
        search.query = "new"; search.search(); await Task.yield()
        service.pending.removeValue(forKey: "old")?.resume(returning: [place]); await Task.yield()
        XCTAssertEqual(search.state, .searching)
        service.pending.removeValue(forKey: "new")?.resume(returning: []); await settle()
        XCTAssertEqual(search.state, .noMatches)
        search.search(); await Task.yield()
        service.pending.removeValue(forKey: "new")?.resume(throwing: NSError(domain: "test", code: 1)); await settle()
        XCTAssertEqual(search.state, .failed)
        search.search(); await Task.yield()
        service.pending.removeValue(forKey: "new")?.resume(returning: [place]); await settle()
        XCTAssertEqual(search.state, .results([place]))
        search.select(place); XCTAssertEqual(search.selected, place)
        search.replace(); XCTAssertNil(search.selected); XCTAssertEqual(search.state, .idle)
        search.query = "cancel"; search.search(); await Task.yield(); search.cancel()
        service.pending.removeValue(forKey: "cancel")?.resume(returning: [place]); await settle()
        XCTAssertEqual(search.state, .idle)
    }
    @MainActor private func settle() async { for _ in 0..<10 { await Task.yield() } }
}
