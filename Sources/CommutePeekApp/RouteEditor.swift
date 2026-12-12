import SwiftUI
import CommutePeekModel

struct RouteDraft {
    var name = ""
    var mode: TravelMode?
    var usesFixedOrigin = false
    var original: RouteConfiguration?
    init(route: RouteConfiguration? = nil) {
        original = route
        if let route {
            name = route.name; mode = route.mode
            if case .fixed = route.origin { usesFixedOrigin = true }
        }
    }
    func configuration(destination: SelectedPlace?, fixedOrigin: SelectedPlace?) -> RouteConfiguration? {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let mode, let destination, destination.isValid else { return nil }
        let origin: RouteOrigin
        if usesFixedOrigin { guard let fixedOrigin, fixedOrigin.isValid else { return nil }; origin = .fixed(fixedOrigin) }
        else { origin = .currentLocation }
        return RouteConfiguration(id: original?.id ?? RouteID(UUID().uuidString), name: name,
                                  destination: destination, origin: origin, mode: mode,
                                  comparisonVersion: original?.comparisonVersion ?? ComparisonVersion(UUID().uuidString))
    }
}

struct PlaceSearchView: View {
    @Bindable var search: PlaceSearch
    let title: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            if let place = search.selected {
                Text(place.name).fontWeight(.medium)
                Text(place.address).font(.caption).foregroundStyle(.secondary)
                Button("Choose Another \(title)") { search.replace() }
            } else {
                HStack {
                    TextField("Search for an address or place", text: $search.query).onSubmit { search.search() }
                    Button("Search") { search.search() }.disabled(search.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                switch search.state {
                case .idle: EmptyView()
                case .searching: ProgressView("Searching…").controlSize(.small)
                case .noMatches: Text("No places found. Try a different address or search term.").foregroundStyle(.secondary)
                case .failed:
                    HStack { Text("Places could not be loaded."); Button("Try Again") { search.search() } }
                case .results(let places):
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(Array(places.enumerated()), id: \.offset) { _, place in
                                Button { search.select(place) } label: {
                                    VStack(alignment: .leading) { Text(place.name); Text(place.address).font(.caption).foregroundStyle(.secondary) }
                                        .frame(maxWidth: .infinity, alignment: .leading).padding(6)
                                }.buttonStyle(.bordered)
                            }
                        }
                    }.frame(maxHeight: 150)
                }
            }
        }
    }
}
struct RouteEditor: View {
    let store: RouteStore
    @Environment(\.dismiss) private var dismiss
    @State private var draft: RouteDraft
    @State private var destination: PlaceSearch
    @State private var origin: PlaceSearch
    @State private var error: String?
    init(store: RouteStore, route: RouteConfiguration?) {
        self.store = store; _draft = State(initialValue: RouteDraft(route: route))
        _destination = State(initialValue: PlaceSearch(selected: route?.destination))
        var fixed: SelectedPlace?
        if case .fixed(let place) = route?.origin { fixed = place }
        _origin = State(initialValue: PlaceSearch(selected: fixed))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(draft.original == nil ? "Add Route" : "Edit Route").font(.title2.bold())
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PlaceSearchView(search: destination, title: "Destination")
                    TextField("Display name", text: $draft.name)
                    Picker("Travel mode", selection: $draft.mode) {
                        Text("Choose a mode").tag(nil as TravelMode?)
                        Text("Driving").tag(TravelMode.driving as TravelMode?)
                        Text("Transit").tag(TravelMode.transit as TravelMode?)
                    }.pickerStyle(.segmented)
                    Picker("Starting point", selection: $draft.usesFixedOrigin) {
                        Text("Current location").tag(false)
                        Text("Fixed starting point").tag(true)
                    }.pickerStyle(.radioGroup)
                    .onChange(of: draft.usesFixedOrigin) { _, fixed in
                        if !fixed { NotificationCenter.default.post(name: .currentOriginChosen, object: nil) }
                    }
                    if draft.usesFixedOrigin { PlaceSearchView(search: origin, title: "Starting Point").padding(.leading, 20) }
                    Text("Saving a route does not require location access.").font(.caption).foregroundStyle(.secondary)
                }.padding(2)
            }
            if let error { Text(error).foregroundStyle(.red).textSelection(.enabled) }
            HStack {
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    guard let configuration = draft.configuration(destination: destination.selected, fixedOrigin: origin.selected) else { return }
                    do { try store.save(configuration, editing: draft.original != nil); if configuration.origin == .currentLocation { NotificationCenter.default.post(name: .currentOriginChosen, object: nil) }; dismiss() }
                    catch { self.error = "Could not save route: \(error.localizedDescription)" }
                }.keyboardShortcut(.defaultAction)
                    .disabled(draft.configuration(destination: destination.selected, fixedOrigin: origin.selected) == nil)
            }
        }.padding(24).frame(width: 520, height: 640)
            .onDisappear { destination.cancel(); origin.cancel() }
    }
}
