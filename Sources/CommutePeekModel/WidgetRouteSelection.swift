import Foundation

/// Every surface follows the same persisted route order.
public enum OrderedRoutes {
    public static func removalMessage(for removed: RouteID, routes: [RouteConfiguration]) -> String {
        let remaining = routes.filter { $0.id != removed }
        let base = "This route will be removed from your saved routes."
        guard let first = remaining.first else {
            return base + " The menu bar will show the app icon. Choose Edit Routes… in the CommutePeek menu to add a route."
        }
        let second = remaining.dropFirst().first.map { " Medium will show “\(first.name)” and “\($0.name)”." }
            ?? " Medium will show it first and offer guidance to add another route."
        return base + " “\(first.name)” will appear in the menu bar and Small widget." + second
    }
}
public enum WidgetRecovery: Equatable, Sendable {
    case addAnotherRoute, noSavedRoutes, storageUnavailable
    public var message: String {
        switch self {
        case .addAnotherRoute: "Add another route using Edit Routes… in the CommutePeek menu."
        case .noSavedRoutes: "Choose Edit Routes… in the CommutePeek menu to add your first route."
        case .storageUnavailable: "Shared storage unavailable. Choose Edit Routes… in the CommutePeek menu."
        }
    }
}
public enum WidgetRouteContent: Sendable {
    case glance(GlancePresentation)
    case recovery(WidgetRecovery)
}
@MainActor public extension SharedContainer {
    /// Read the snapshot first, then resolve all positions against one atomic current
    /// configuration read. Cached timeline entries contain no route preferences/IDs.
    func orderedWidgetContents(count: Int, at now: Date, readAt: Date, expectedSession: UUID?) -> [WidgetRouteContent] {
        let count = max(0, min(count, 2))
        do {
            let snapshot = try FileResultSnapshots(url: resultsURL).readActive(at: readAt)
            let routes = try readConfiguration().routes
            return (0..<count).map { index in
                guard index < routes.count else { return .recovery(routes.isEmpty ? .noSavedRoutes : .addAnotherRoute) }
                return .glance(GlancePresentation(route: routes[index], snapshot: expectedSession == nil ? nil : snapshot,
                                                 at: now, expectedSession: expectedSession))
            }
        } catch { return Array(repeating: .recovery(.storageUnavailable), count: count) }
    }
}
