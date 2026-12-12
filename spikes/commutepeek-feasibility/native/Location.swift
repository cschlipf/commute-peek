import CoreLocation
import Foundation

// Host only. Each request owns its manager; finish clears its delegate and one-shot work.
@MainActor final class OneShotLocation: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<LocationFix?, Never>?
    private var timeout: Task<Void, Never>?
    private var requestedFix = false
    private var cancelled = false
    private var completion = OneShotCompletion()
    func locate(explicit: Bool) async -> LocationFix? {
        await withTaskCancellationHandler(operation: {
            await withCheckedContinuation { continuation in
                guard !cancelled else { continuation.resume(returning: nil); return }
                self.continuation = continuation
                manager.delegate = self
                manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
                timeout = Task { [weak self] in
                    do { try await Task.sleep(nanoseconds: 20_000_000_000) } catch { return }
                    self?.finish(nil)
                }
                switch locationAction(permission: permission, explicit: explicit, servicesEnabled: CLLocationManager.locationServicesEnabled()) {
                case .unavailable: finish(nil)
                case .requestPermission: manager.requestWhenInUseAuthorization()
                case .requestFix: requestFix()
                }
            }
        }, onCancel: { Task { @MainActor in self.cancelled = true; self.finish(nil) } })
    }
    private var permission: LocationPermission {
        switch manager.authorizationStatus {
        case .notDetermined: return .unknown
        case .authorized, .authorizedAlways: return .allowed
        default: return .denied
        }
    }
    private func requestFix() {
        guard continuation != nil, !requestedFix else { return }
        requestedFix = true
        manager.requestLocation()
    }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard continuation != nil else { return }
        switch permission {
        case .allowed: requestFix()
        case .denied: finish(nil)
        case .unknown: break
        }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let now = Date()
        let fixes = locations.map { LocationFix(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude,
                                              accuracy: $0.horizontalAccuracy, timestamp: $0.timestamp) }
        finish(fixes.filter { $0.isValid(at: now) }.max { $0.timestamp < $1.timestamp })
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { finish(nil) }
    private func finish(_ fix: LocationFix?) {
        guard let continuation, completion.claim() else { return }
        self.continuation = nil
        timeout?.cancel(); timeout = nil
        manager.stopUpdatingLocation(); manager.delegate = nil
        continuation.resume(returning: fix)
    }
}
