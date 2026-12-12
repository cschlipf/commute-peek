import CoreLocation
import Foundation
import CommutePeekModel

/// One-shot location only. Automatic refresh never requests permission.
@MainActor final class CurrentLocationProvider: NSObject, CurrentLocationProviding {
    private let permissionManager = CLLocationManager()
    /// Call only from the user's choice of current origin, never from a timer.
    func authorize() { permissionManager.requestWhenInUseAuthorization() }
    func currentLocation() async throws -> SelectedPlace {
        try await LocationOperation().run()
    }
    /// Technical reliability bounds, not a geographic accuracy guarantee.
    static func isReliable(latitude: Double, longitude: Double, accuracy: Double, timestamp: Date, now: Date) -> Bool {
        let age = now.timeIntervalSince(timestamp)
        return latitude.isFinite && longitude.isFinite && (-90...90).contains(latitude) && (-180...180).contains(longitude)
            && accuracy.isFinite && (0...250).contains(accuracy) && age.isFinite && (0...120).contains(age)
    }
}

@MainActor private final class LocationOperation: NSObject, @preconcurrency CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<SelectedPlace, any Error>?
    private var timeout: Task<Void, Never>?
    func run() async throws -> SelectedPlace {
        try await withTaskCancellationHandler {
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                self.continuation = continuation
                guard CLLocationManager.locationServicesEnabled() else {
                    finish(.failure(RouteFailure(message: "Location is unavailable. Try again or edit the route."))); return
                }
                switch manager.authorizationStatus {
                case .authorized, .authorizedAlways: break
                case .denied, .restricted:
                    finish(.failure(RouteFailure(message: "Location access is denied. Open Location Settings or edit the route."))); return
                default:
                    finish(.failure(RouteFailure(message: "Location access is needed. Choose current location in Edit Route to request access."))); return
                }
                manager.delegate = self
                manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
                timeout = Task { [weak self] in
                    do { try await Task.sleep(for: .seconds(20)) } catch { return }
                    self?.finish(.failure(RouteFailure(message: "Location is unavailable. Try again or edit the route.")))
                }
                manager.requestLocation()
            }
        } onCancel: { Task { @MainActor in self.finish(.failure(CancellationError())) } }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let now = Date()
        guard let fix = locations.filter({ CurrentLocationProvider.isReliable(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude,
                                                                               accuracy: $0.horizontalAccuracy, timestamp: $0.timestamp, now: now) })
            .max(by: { $0.timestamp < $1.timestamp }) else {
            finish(.failure(RouteFailure(message: "A reliable current location is unavailable. Try again or edit the route."))); return
        }
        finish(.success(SelectedPlace(name: "Captured current location", address: "Current location at last successful request",
                                      latitude: fix.coordinate.latitude, longitude: fix.coordinate.longitude)))
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let denied = (error as? CLError)?.code == .denied
        finish(.failure(RouteFailure(message: denied ? "Location access is denied. Open Location Settings or edit the route." : "Location is unavailable. Try again or edit the route.")))
    }
    private func finish(_ result: Result<SelectedPlace, any Error>) {
        guard let continuation else { return }
        self.continuation = nil
        timeout?.cancel(); timeout = nil
        manager.stopUpdatingLocation(); manager.delegate = nil
        continuation.resume(with: result)
    }
}
