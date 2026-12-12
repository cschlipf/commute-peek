import Foundation
import MapKit
import CommutePeekModel

/// Every request has its own directions object and a finite deadline.
@MainActor struct AppleEstimateProvider: EstimateProviding {
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        guard route.isValid, origin.isValid else { throw RouteFailure(message: "The route configuration is invalid.") }
        let request = MKDirections.Request()
        request.source = item(origin)
        request.destination = item(route.destination)
        request.transportType = route.mode == .driving ? .automobile : .transit
        request.departureDate = requestedAt
        let operation = ETAOperation(directions: MKDirections(request: request))
        let response = try await operation.run()
        if route.mode == .transit {
            // Same ETA response; never substitute request-to-arrival duration.
            return ProviderEstimate(duration: nil, departure: response.expectedDepartureDate,
                                    arrival: response.expectedArrivalDate, basis: .transitDeparture)
        }
        return ProviderEstimate(duration: response.expectedTravelTime, basis: .driving)
    }
    private func item(_ place: SelectedPlace) -> MKMapItem {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)))
        item.name = place.name
        return item
    }
}

private struct NativeETA: Sendable {
    let expectedTravelTime: TimeInterval
    let expectedDepartureDate: Date
    let expectedArrivalDate: Date
}

@MainActor private final class ETAOperation {
    let directions: MKDirections
    private var continuation: CheckedContinuation<NativeETA, any Error>?
    private var timeout: Task<Void, Never>?
    init(directions: MKDirections) { self.directions = directions }
    func run() async throws -> NativeETA {
        try await withTaskCancellationHandler {
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                self.continuation = continuation
                timeout = Task { [weak self] in
                    do { try await Task.sleep(for: .seconds(30)) } catch { return }
                    self?.finish(.failure(RouteFailure(message: "The estimate request timed out. Try again.")))
                }
                directions.calculateETA { [weak self] response, error in
                    // Copy native reference data before crossing executors.
                    let result: Result<NativeETA, RouteFailure>
                    if let response {
                        result = .success(NativeETA(expectedTravelTime: response.expectedTravelTime,
                                                    expectedDepartureDate: response.expectedDepartureDate,
                                                    expectedArrivalDate: response.expectedArrivalDate))
                    } else if let error = error as? MKError, error.code == .loadingThrottled {
                        result = .failure(RouteFailure(message: "Apple Maps is limiting requests. Please wait before trying again."))
                    } else {
                        result = .failure(RouteFailure(message: "The travel estimate could not be updated."))
                    }
                    Task { @MainActor in self?.finish(result.mapError { $0 as any Error }) }
                }
            }
        } onCancel: { Task { @MainActor in self.finish(.failure(CancellationError())) } }
    }
    private func finish(_ result: Result<NativeETA, any Error>) {
        guard let continuation else { return }
        self.continuation = nil
        timeout?.cancel(); timeout = nil
        directions.cancel()
        continuation.resume(with: result)
    }
}
