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
