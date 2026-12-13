import SwiftUI
import CommutePeekModel

private struct EditorSelection: Identifiable { let id = UUID(); let route: RouteConfiguration? }
struct RoutesView: View {
    let store: RouteStore
    let reload: () -> Void
    @State private var editor: EditorSelection?
    @State private var removal: RouteConfiguration?
    @State private var error: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Routes").font(.title2.bold())
            if !store.isLoaded {
                Text(store.loadError ?? "Could not load saved routes.").textSelection(.enabled)
                Button("Try Again", action: reload)
            } else {
                Text("\(store.routes.count) of 5 routes").foregroundStyle(.secondary)
                Text("The first route appears in the menu bar and Small widget. Medium shows the first two. Drag routes to change the order.").font(.callout).foregroundStyle(.secondary)
                if store.routes.isEmpty {
                    ContentUnavailableView("Your first route", systemImage: "point.topleft.down.to.point.bottomright.curvepath", description: Text("Save your usual journeys here."))
                } else {
                    List {
                        ForEach(Array(store.routes.enumerated()), id: \.element.id) { index, route in
                            HStack(spacing: 10) {
                                Menu {
                                    Button("Move Up") { perform { try store.move(route.id, to: index - 1) } }.disabled(index == 0)
                                    Button("Move Down") { perform { try store.move(route.id, to: index + 1) } }.disabled(index == store.routes.count - 1)
                                } label: { Image(systemName: "line.3.horizontal").frame(width: 24, height: 32) }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().help("Drag to reorder or choose Move Up / Move Down. Route: \(route.name)").accessibilityLabel("Reorder route: \(route.name)")
                                Image(systemName: route.mode == .driving ? "car.fill" : "tram.fill").foregroundStyle(.blue)
                                VStack(alignment: .leading) {
                                    Text(route.name).font(.system(size: 16, weight: .semibold)).lineLimit(1).help(route.name)
                                    Text(summary(route)).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                }
                                Spacer()
                                Button { editor = EditorSelection(route: route) } label: { Image(systemName: "square.and.pencil").frame(width: 32, height: 32) }
                                    .help("Edit route: \(route.name)").accessibilityLabel("Edit route: \(route.name)")
                                Button { removal = route } label: { Image(systemName: "trash").frame(width: 32, height: 32) }
                                    .help("Remove route: \(route.name)").accessibilityLabel("Remove route: \(route.name)")
                            }.accessibilityElement(children: .contain).buttonStyle(.borderless).padding(.vertical, 6)
                        }.onMove { offsets, target in
                            guard let source = offsets.first else { return }
                            perform { try store.move(store.routes[source].id, to: target > source ? target - 1 : target) }
                        }
                    }.listStyle(.inset)
                }
                if store.routes.count == 5 { Text("Maximum 5 routes. Remove one to add another.").foregroundStyle(.secondary) }
                Button("Add Route", systemImage: "plus") { editor = EditorSelection(route: nil) }
                    .buttonStyle(.borderedProminent).disabled(store.routes.count >= 5).keyboardShortcut("n", modifiers: .command)
            }
            if let error { Text(error).foregroundStyle(.red).textSelection(.enabled) }
        }.padding(24).frame(minWidth: 580, minHeight: 400)
            .onReceive(NotificationCenter.default.publisher(for: .editRouteRequested)) { notification in
                if let id = notification.object as? RouteID, let route = store.routes.first(where: { $0.id == id }) { editor = EditorSelection(route: route) }
            }
            .onReceive(NotificationCenter.default.publisher(for: .addRouteRequested)) { _ in
                if store.isLoaded && store.routes.count < 5 { editor = EditorSelection(route: nil) }
            }
            .sheet(item: $editor) { selection in RouteEditor(store: store, route: selection.route) }
            .confirmationDialog("Remove “\(removal?.name ?? "")”?", isPresented: Binding(get: { removal != nil }, set: { if !$0 { removal = nil } }), titleVisibility: .visible) {
                if let route = removal { Button("Remove", role: .destructive) { perform { try store.remove(route.id) }; removal = nil } }
                Button("Cancel", role: .cancel) { removal = nil }
            } message: { Text(removal.map { OrderedRoutes.removalMessage(for: $0.id, routes: store.routes) } ?? "") }
    }
    private func perform(_ action: () throws -> Void) {
        do { try action(); error = nil } catch { self.error = "Could not save changes: \(error.localizedDescription)" }
    }
    private func summary(_ route: RouteConfiguration) -> String {
        let origin: String
        switch route.origin { case .currentLocation: origin = "Current location"; case .fixed(let place): origin = place.name }
        return "\(origin) → \(route.destination.name) · \(route.mode == .driving ? "Driving" : "Transit")"
    }
}

extension Notification.Name { static let addRouteRequested = Notification.Name("CommutePeek.addRouteRequested") }

extension Notification.Name { static let editRouteRequested = Notification.Name("CommutePeek.editRouteRequested") }
