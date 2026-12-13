import Foundation
import Observation

private struct MenuSelectionFile: Codable { var version = 1; var routeID: RouteID? }

/// Durable configuration only. Writes succeed before the displayed choice changes.
@MainActor @Observable public final class MenuRouteSelection {
    public private(set) var routeID: RouteID?
    public private(set) var error: String?
    @ObservationIgnored private let persistence: any RoutePersistence
    @ObservationIgnored private var previousOrder: [RouteID] = []
    @ObservationIgnored private var loaded = false
    public init(persistence: any RoutePersistence = FileRoutePersistence(url: URL.applicationSupportDirectory.appending(path: "CommutePeek/menu-selection.json"))) {
        self.persistence = persistence
        do {
            if let data = try persistence.read() {
                let file = try JSONDecoder().decode(MenuSelectionFile.self, from: data)
                guard file.version == 1, file.routeID?.rawValue.isEmpty != true else { throw RouteStoreError.invalid }
                routeID = file.routeID
            }
            loaded = true
        } catch { self.error = "Could not load menu selection: \(error.localizedDescription)" }
    }
    public func select(_ id: RouteID, in order: [RouteID]) {
        guard order.contains(id), id != routeID || error != nil else { return }
        save(id)
    }
    public func reconcile(_ order: [RouteID]) {
        defer { if routeID.map(order.contains) ?? true { previousOrder = order } }
        guard loaded else { return }
        if let routeID, order.contains(routeID) { return }
        let missingRestoredSelection = routeID != nil && previousOrder.isEmpty
        let next = Self.fallback(for: routeID, previousOrder: previousOrder, remaining: order)
        if routeID != next {
            save(next)
            if missingRestoredSelection && error == nil { error = "The previously selected menu route is no longer saved. Choose a route using its star." }
        }
    }
    /// Shared by reconciliation and the removal confirmation, including wraparound.
    public static func fallback(for selected: RouteID?, previousOrder: [RouteID], remaining: [RouteID]) -> RouteID? {
        if let selected, let index = previousOrder.firstIndex(of: selected), !previousOrder.isEmpty {
            return (1...previousOrder.count).map { previousOrder[(index + $0) % previousOrder.count] }.first(where: remaining.contains)
        }
        return remaining.first
    }
    public static func removalMessage(for removed: RouteID, selected: RouteID?, routes: [RouteConfiguration]) -> String {
        let base = "This route will be removed from your saved routes."
        guard removed == selected else { return base }
        let remaining = routes.filter { $0.id != removed }
        if let id = fallback(for: selected, previousOrder: routes.map(\.id), remaining: remaining.map(\.id)),
           let next = remaining.first(where: { $0.id == id }) {
            return base + " “\(next.name)” will appear in the menu bar."
        }
        return base + " The menu bar will show the app icon. Open CommutePeek to add a route."
    }
    private func save(_ id: RouteID?) {
        do {
            try persistence.write(JSONEncoder().encode(MenuSelectionFile(routeID: id)))
            routeID = id; error = nil; loaded = true
        } catch { self.error = "Could not save menu selection: \(error.localizedDescription)" }
    }
}
