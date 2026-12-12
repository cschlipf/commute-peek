import AppKit
import MapKit
import CommutePeekModel

@MainActor func openMaps(_ journey: MapsJourney) {
    func item(_ place: SelectedPlace) -> MKMapItem {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)))
        item.name = place.name; return item
    }
    MKMapItem.openMaps(with: [item(journey.origin), item(journey.destination)], launchOptions: [MKLaunchOptionsDirectionsModeKey: journey.mode == .driving ? MKLaunchOptionsDirectionsModeDriving : MKLaunchOptionsDirectionsModeTransit])
}
