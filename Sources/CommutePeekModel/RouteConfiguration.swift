import Foundation

public struct SelectedPlace: Codable, Equatable, Sendable {
    public var name: String
    public var address: String
    public var latitude: Double
    public var longitude: Double
    public init(name: String, address: String, latitude: Double, longitude: Double) {
        self.name = name; self.address = address; self.latitude = latitude; self.longitude = longitude
    }
    public var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        latitude.isFinite && longitude.isFinite && (-90...90).contains(latitude) && (-180...180).contains(longitude)
    }
}
public enum RouteOrigin: Codable, Equatable, Sendable {
    case currentLocation
    case fixed(SelectedPlace)
}
public enum TravelMode: String, Codable, CaseIterable, Sendable { case driving, transit }
public struct RouteConfiguration: Codable, Equatable, Identifiable, Sendable {
    public let id: RouteID
    public var name: String
    public var destination: SelectedPlace
    public var origin: RouteOrigin
    public var mode: TravelMode
    public var comparisonVersion: ComparisonVersion
    public init(id: RouteID = RouteID(UUID().uuidString), name: String, destination: SelectedPlace,
                origin: RouteOrigin, mode: TravelMode, comparisonVersion: ComparisonVersion = ComparisonVersion(UUID().uuidString)) {
        self.id = id; self.name = name; self.destination = destination; self.origin = origin
        self.mode = mode; self.comparisonVersion = comparisonVersion
    }
    public var isValid: Bool {
        guard !id.rawValue.isEmpty, !comparisonVersion.rawValue.isEmpty,
              !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, destination.isValid else { return false }
        if case .fixed(let place) = origin { return place.isValid }
        return true
    }
    public func hasSameJourney(as other: Self) -> Bool {
        destination == other.destination && origin == other.origin && mode == other.mode
    }
}
