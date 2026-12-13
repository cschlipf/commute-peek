import Foundation

/// Preserve configured identities, including missing ones; never compact slots.
public enum WidgetRouteSlot: Equatable, Sendable {
    case route(RouteID), chooseRoute, missingRoute, duplicateRoute
}
public enum WidgetRouteSelection {
    public static func slots(_ ids: [RouteID?], available: [RouteID]) -> [WidgetRouteSlot] {
        var seen = Set<RouteID>()
        return ids.map { id in
            guard let id else { return .chooseRoute }
            guard seen.insert(id).inserted else { return .duplicateRoute }
            return available.contains(id) ? .route(id) : .missingRoute
        }
    }
}

public enum WidgetRecovery: Equatable, Sendable {
    case chooseRoute, missingRoute, noSavedRoutes, storageUnavailable, duplicateRoute
    public var message: String {
        switch self {
        case .chooseRoute: "Choose a route in Edit Widget."
        case .missingRoute: "This route is no longer saved. Choose a replacement in Edit Widget."
        case .noSavedRoutes: "Open CommutePeek to add your first route."
        case .storageUnavailable: "Shared storage unavailable. Open CommutePeek."
        case .duplicateRoute: "Choose a different route in Edit Widget."
        }
    }
    public static func resolve(slot: WidgetRouteSlot, hasRoutes: Bool) -> Self {
        guard hasRoutes else { return .noSavedRoutes }
        switch slot {
        case .missingRoute: return .missingRoute
        case .duplicateRoute: return .duplicateRoute
        default: return .chooseRoute
        }
    }
}

/// The renderer receives only synthetic or explicitly read content, never reads storage itself.
public enum WidgetRouteContent: Sendable {
    case glance(GlancePresentation)
    case recovery(WidgetRecovery)
}
@MainActor public extension SharedContainer {
    func widgetContents(ids: [RouteID?], at now: Date, readAt: Date, expectedSession: UUID?) -> [WidgetRouteContent] {
        do {
            let routes = try readConfiguration().routes
            return WidgetRouteSelection.slots(ids, available: routes.map(\.id)).map { slot in
                if case .route(let id) = slot {
                    do {
                        if let glance = try glance(routeID: id, at: now, readAt: readAt, expectedSession: expectedSession, requireSession: true) {
                            return .glance(glance)
                        }
                        return .recovery(.missingRoute)
                    } catch { return .recovery(.storageUnavailable) }
                }
                return .recovery(.resolve(slot: slot, hasRoutes: !routes.isEmpty))
            }
        } catch { return ids.map { _ in .recovery(.storageUnavailable) } }
    }
}
