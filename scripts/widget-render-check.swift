import SwiftUI
import AppKit
import CommutePeekModel

/// Runs outside the application. No persistence, location or routing providers exist here.
@main struct WidgetRenderCheck {
    @MainActor static func main() throws {
        let output = URL(filePath: CommandLine.arguments[1])
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 13, hour: 23, minute: 58))!
        func glance(error: String? = nil, success: Bool = true, current: Bool = false, departure: Bool = true, trend: Trend? = .increasing, loading: Bool = false, name: String = "A very long synthetic route name", mode: TravelMode = .transit) -> GlancePresentation {
            let place = SelectedPlace(name: "A very long synthetic starting point near Central Station", address: "Synthetic address", latitude: 48, longitude: 9)
            let route = RouteConfiguration(name: name, destination: place, origin: current ? .currentLocation : .fixed(place), mode: mode)
            var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
            if success {
                let token = result.startAttempt(at: now)
                result.complete(token, with: .success(RouteSuccess(duration: 4320, requestedAt: now, trend: trend, departure: departure ? now.addingTimeInterval(600) : nil)))
            }
            if let error {
                let token = result.startAttempt(at: now)
                result.complete(token, with: .failure(RouteFailure(message: error)))
            }
            if loading { _ = result.startAttempt(at: now) }
            let snapshot = ResultSnapshot(session: UUID(), publishedAt: now, routes: [SnapshotRoute(result: result, originContext: "Synthetic")])
            return GlancePresentation(route: route, snapshot: snapshot, at: now)
        }
        func render<V: View>(_ name: String, _ view: V, width: CGFloat, height: CGFloat, dark: Bool = false) throws {
            let renderer = ImageRenderer(content: view.padding(16).frame(width: width, height: height).background(dark ? Color.black : Color.white).environment(\.colorScheme, dark ? .dark : .light))
            renderer.scale = 2
            guard let cgImage = renderer.cgImage else { throw CocoaError(.fileWriteUnknown) }
            let bitmap = NSBitmapImageRep(cgImage: cgImage)
            guard let data = bitmap.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
            try data.write(to: output.appending(path: name + ".png"))
            print("Rendered \(name): \(width) × \(height) pt, \(cgImage.width) × \(cgImage.height) px")
        }
        let cases: [(String, WidgetRouteContent)] = [
            ("generic-error", .glance(glance(error: "Travel time could not be updated. Try again later."))),
            ("denied-error", .glance(glance(error: "Location access is denied. Open Location Settings or edit this route to use a fixed starting point."))),
            ("throttled-error", .glance(glance(error: "Too many requests. Please try again later."))),
            ("first-failure", .glance(glance(error: "Location access is denied.", success: false))),
            ("long-origin-next-day", .glance(glance())),
            ("current-origin-next-day", .glance(glance(current: true))),
            ("missing-departure-no-trend", .glance(glance(departure: false, trend: nil))),
            ("add-another", .recovery(.addAnotherRoute)),
            ("empty", .recovery(.noSavedRoutes)), ("storage", .recovery(.storageUnavailable))
        ]
        for (name, content) in cases {
            try render("small-" + name, SmallWidgetContent(content: content, now: now), width: 170, height: 170)
            try render("medium-" + name, MediumWidgetContent(contents: [content, .glance(glance())], now: now), width: 364, height: 170)
        }
        try render("medium-one-route", MediumWidgetContent(contents: [.glance(glance()), .recovery(.addAnotherRoute)], now: now), width: 364, height: 170)
        try render("medium-no-routes", MediumWidgetContent(contents: [.recovery(.noSavedRoutes), .recovery(.noSavedRoutes)], now: now), width: 364, height: 170)
        let healthy: [WidgetRouteContent] = (0..<5).map { .glance(glance(name: ["Office", "Home", "Library", "Station", "Gym"][$0], mode: $0 % 2 == 0 ? .driving : .transit)) }
        let errors: [WidgetRouteContent] = (0..<5).map { _ in .glance(glance(error: "Location access is denied. Open Location Settings or edit this route to use a fixed starting point.")) }
        let mixed: [WidgetRouteContent] = [errors[0], healthy[1], .glance(glance(error: "Location unavailable", success: false)), .glance(glance(departure: false, trend: nil)), .glance(glance(success: false, loading: true))]
        for dark in [false, true] {
            for (name, contents) in [("five-success", healthy), ("mixed", mixed), ("five-long-errors", errors), ("empty", [.recovery(.noSavedRoutes)]), ("one", Array(healthy.prefix(1))), ("two", Array(healthy.prefix(2))), ("long-origin-next-day", (0..<5).map { _ in WidgetRouteContent.glance(glance()) }), ("no-departure-loading", (0..<5).map { _ in WidgetRouteContent.glance(glance(success: false, loading: true)) }), ("storage", [.recovery(.storageUnavailable)])] {
                try render("large-" + name + (dark ? "-dark" : "-light"), LargeWidgetContent(contents: contents, now: now), width: 358, height: 382, dark: dark)
            }
        }
        // Repository previews use sample routes, never the user's shared container.
        let previewNow = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 8, minute: 42))!
        func preview(_ name: String, origin: String, mode: TravelMode, minutes: Double, trend: Trend?, departure: Bool = false) -> WidgetRouteContent {
            let place = SelectedPlace(name: origin, address: "Sample data", latitude: 48, longitude: 9)
            let route = RouteConfiguration(name: name, destination: place, origin: .fixed(place), mode: mode)
            var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
            let token = result.startAttempt(at: previewNow)
            result.complete(token, with: .success(RouteSuccess(duration: minutes * 60, requestedAt: previewNow, trend: trend,
                departure: departure ? previewNow.addingTimeInterval(720) : nil)))
            let snapshot = ResultSnapshot(session: UUID(), publishedAt: previewNow, routes: [SnapshotRoute(result: result, originContext: origin)])
            return .glance(GlancePresentation(route: route, snapshot: snapshot, at: previewNow))
        }
        let sampleRoutes = [preview("Office", origin: "Home", mode: .driving, minutes: 42, trend: .stable),
                            preview("Library", origin: "Central Station", mode: .transit, minutes: 36, trend: nil, departure: true),
                            preview("Home", origin: "Office", mode: .driving, minutes: 28, trend: .decreasing)]
        try render("readme-small", SmallWidgetContent(content: sampleRoutes[0], now: previewNow), width: 170, height: 170)
        try render("readme-medium", MediumWidgetContent(contents: Array(sampleRoutes.prefix(2)), now: previewNow), width: 364, height: 170)
        try render("readme-large", LargeWidgetContent(contents: sampleRoutes, now: previewNow), width: 358, height: 382)
        print("Synthetic standard SwiftUI only; WidgetKit margins, system tint and spoken VoiceOver still require native verification.")
    }
}
