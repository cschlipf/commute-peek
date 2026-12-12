import Foundation
import MapKit

func emit(_ values: [String: Any]) {
    guard let data = try? JSONSerialization.data(withJSONObject: values, options: [.sortedKeys]),
          let line = String(data: data, encoding: .utf8) else { return }
    print(line)
    fflush(stdout)
}

@MainActor func resolve(_ address: String, label: String) async throws -> MKMapItem {
    guard let request = MKGeocodingRequest(addressString: address) else {
        throw NSError(domain: "Probe.InvalidAddress", code: 1)
    }
    let items = try await request.mapItems
    emit(["event": "geocoded", "endpoint": label, "count": items.count,
          "matches": items.map { $0.address?.fullAddress ?? $0.name ?? "unknown" }])
    guard items.count == 1, let item = items.first else {
        throw NSError(domain: "Probe.AmbiguousAddress", code: items.count)
    }
    return item
}

guard CommandLine.arguments.count == 3 else {
    emit(["event": "usage", "arguments": "origin-address destination-address"])
    exit(64)
}

DispatchQueue.global().asyncAfter(deadline: .now() + 90) {
    emit(["event": "timeout", "limitSeconds": 90])
    exit(124)
}

Task { @MainActor in
    var stage = "geocode-origin"
    do {
        let origin = try await resolve(CommandLine.arguments[1], label: "origin")
        stage = "geocode-destination"
        let destination = try await resolve(CommandLine.arguments[2], label: "destination")
        var successes = 0
        for (name, mode) in [("car", MKDirectionsTransportType.automobile), ("transit", .transit)] {
            let request = MKDirections.Request()
            request.source = origin
            request.destination = destination
            request.transportType = mode
            request.departureDate = Date()
            let started = Date()
            emit(["event": "eta-request", "mode": name,
                  "requestedAt": ISO8601DateFormatter().string(from: started)])
            do {
                let result = try await MKDirections(request: request).calculateETA()
                emit(["event": "eta-result", "mode": name,
                      "returnedMode": result.transportType.rawValue,
                      "travelSeconds": result.expectedTravelTime, "distanceMeters": result.distance,
                      "secondsFromRequestToArrival": result.expectedArrivalDate.timeIntervalSince(started),
                      "secondsUntilDeparture": result.expectedDepartureDate.timeIntervalSince(started),
                      "departure": ISO8601DateFormatter().string(from: result.expectedDepartureDate),
                      "arrival": ISO8601DateFormatter().string(from: result.expectedArrivalDate),
                      "latencySeconds": Date().timeIntervalSince(started)])
                successes += 1
            } catch {
                let failure = error as NSError
                emit(["event": "eta-error", "mode": name,
                      "domain": failure.domain, "code": failure.code])
                // Stop all requests on MapKit throttling; never retry automatically.
                if failure.domain == MKErrorDomain && failure.code == MKError.loadingThrottled.rawValue {
                    exit(2)
                }
            }
        }
        exit(successes == 2 ? 0 : 2)
    } catch {
        let failure = error as NSError
        emit(["event": "error", "stage": stage, "domain": failure.domain, "code": failure.code])
        exit(2)
    }
}
dispatchMain()
