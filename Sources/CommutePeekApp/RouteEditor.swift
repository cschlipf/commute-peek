import SwiftUI
import AppKit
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
                    if destination.selected != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Display name").font(.subheadline).foregroundStyle(.secondary)
                            TextField("Display name", text: $draft.name).labelsHidden()
                                .textFieldStyle(.roundedBorder)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Travel mode").font(.subheadline).foregroundStyle(.secondary)
                            TravelModeControl(selection: $draft.mode).frame(height: 32)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Starting point").font(.subheadline).foregroundStyle(.secondary)
                            Picker("Starting point", selection: $draft.usesFixedOrigin) {
                                Text("Current location").tag(false)
                                Text("Fixed starting point").tag(true)
                            }.pickerStyle(.radioGroup).labelsHidden()
                            .onChange(of: draft.usesFixedOrigin) { _, fixed in
                                if !fixed { NotificationCenter.default.post(name: .currentOriginChosen, object: nil) }
                            }
                            if draft.usesFixedOrigin {
                                PlaceSearchView(search: origin, title: "Starting Point").padding(.leading, 20)
                            }
                            Text("Saving a route does not require location access.").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }.padding(2)
            }
            Spacer(minLength: 0)
            if let error { Text(error).foregroundStyle(.red).textSelection(.enabled) }
            HStack {
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    guard let configuration = draft.configuration(destination: destination.selected, fixedOrigin: origin.selected) else { return }
                    do { try store.save(configuration, editing: draft.original != nil); if configuration.origin == .currentLocation { NotificationCenter.default.post(name: .currentOriginChosen, object: nil) }; dismiss() }
                    catch { self.error = "Could not save route: \(error.localizedDescription)" }
                }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    .disabled(draft.configuration(destination: destination.selected, fixedOrigin: origin.selected) == nil)
            }
        }.padding(24).frame(width: 520, height: 640)
            .onDisappear { destination.cancel(); origin.cancel() }
    }
}

/// AppKit supports an empty selection without adding a third, placeholder segment.
struct TravelModeControl: NSViewRepresentable {
    @Binding var selection: TravelMode?
    func makeCoordinator() -> Coordinator { Coordinator(selection: $selection) }
    func makeNSView(context: Context) -> NSSegmentedControl {
        let control = NSSegmentedControl(labels: ["Driving", "Transit"], trackingMode: .selectOne,
                                         target: context.coordinator, action: #selector(Coordinator.choose(_:)))
        control.segmentStyle = .rounded
        control.segmentDistribution = .fillEqually
        control.setImage(NSImage(systemSymbolName: "car.fill", accessibilityDescription: "Driving"), forSegment: 0)
        control.setImage(NSImage(systemSymbolName: "tram.fill", accessibilityDescription: "Transit"), forSegment: 1)
        control.setAccessibilityLabel("Travel mode")
        control.setToolTip("Driving", forSegment: 0)
        control.setToolTip("Transit", forSegment: 1)
        return control
    }
    func updateNSView(_ control: NSSegmentedControl, context: Context) {
        context.coordinator.selection = $selection
        control.selectedSegment = selection.map { $0 == .driving ? 0 : 1 } ?? -1
    }
    @MainActor final class Coordinator: NSObject {
        var selection: Binding<TravelMode?>
        init(selection: Binding<TravelMode?>) { self.selection = selection }
        @objc func choose(_ sender: NSSegmentedControl) {
            guard sender.selectedSegment == 0 || sender.selectedSegment == 1 else { return }
            selection.wrappedValue = sender.selectedSegment == 0 ? .driving : .transit
        }
    }
}
