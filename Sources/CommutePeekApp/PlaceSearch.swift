import Foundation
import MapKit
import Observation
import CommutePeekModel

@MainActor protocol PlaceSearchService {
    func search(_ query: String) async throws -> [SelectedPlace]
}
@MainActor struct ApplePlaceSearch: PlaceSearchService {
    func search(_ query: String) async throws -> [SelectedPlace] {
        let request = MKLocalSearch.Request(); request.naturalLanguageQuery = query
        let response = try await MKLocalSearch(request: request).start()
        return response.mapItems.map {
            SelectedPlace(name: $0.name ?? "Place", address: $0.placemark.title ?? "",
                          latitude: $0.placemark.coordinate.latitude, longitude: $0.placemark.coordinate.longitude)
        }
    }
}
enum SearchState: Equatable { case idle, searching, results([SelectedPlace]), noMatches, failed }
@MainActor @Observable final class PlaceSearch {
    var query = "" { didSet { if query != oldValue { invalidate(); selected = nil; state = .idle } } }
    private(set) var selected: SelectedPlace?
    private(set) var state: SearchState = .idle
    @ObservationIgnored private var generation = UUID()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let service: any PlaceSearchService
    init(service: any PlaceSearchService = ApplePlaceSearch(), selected: SelectedPlace? = nil) {
        self.service = service; self.selected = selected
    }
    func invalidate() { generation = UUID(); task?.cancel(); task = nil }
    func cancel() { invalidate(); state = .idle }
    func replace() { invalidate(); selected = nil; query = ""; state = .idle }
    func select(_ place: SelectedPlace) { invalidate(); selected = place; state = .idle }
    func search() {
        invalidate(); selected = nil
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { state = .idle; return }
        state = .searching; let token = generation
        task = Task {
            do {
                let places = try await service.search(text)
                guard generation == token else { return }
                state = places.isEmpty ? .noMatches : .results(places)
            } catch { guard generation == token else { return }; state = .failed }
        }
    }
}
