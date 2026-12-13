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
        var next = order.first
        if let routeID, let index = previousOrder.firstIndex(of: routeID), !previousOrder.isEmpty {
            next = (1...previousOrder.count).map { previousOrder[(index + $0) % previousOrder.count] }.first(where: order.contains)
        }
        if routeID != next {
            save(next)
            if missingRestoredSelection && error == nil { error = "The previously selected menu route is no longer saved. Choose a route using its star." }
        }
    }
    private func save(_ id: RouteID?) {
        do {
            try persistence.write(JSONEncoder().encode(MenuSelectionFile(routeID: id)))
            routeID = id; error = nil; loaded = true
        } catch { self.error = "Could not save menu selection: \(error.localizedDescription)" }
    }
}
