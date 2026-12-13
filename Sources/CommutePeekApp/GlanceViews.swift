import SwiftUI
import CommutePeekModel

/// Native menu actions; favorites belong to the explicit Routes editor.
struct GlanceMenu: View {
    let controller: ProducerController
    var body: some View {
        let now = controller.evaluationDate
        ForEach(controller.store.routes.prefix(5)) { route in
            if let glance = controller.glance(routeID: route.id, at: now) {
                Button {
                    if let link = glance.mapsHandoff { controller.handle(link.url) }
                } label: {
                    Label("\(route.name) — \(glance.durationText)\(trendSuffix(glance))", systemImage: glance.symbol)
                }.disabled(glance.mapsHandoff == nil)
                    .accessibilityLabel("Open Maps for route: \(route.name)")
                    .accessibilityValue(glance.accessibilitySummary(at: now))
                    .help("Open Maps. " + glance.helpText(at: now))
                Text(glance.originText(at: now)).font(.caption)
                if !glance.statusText(at: now).isEmpty { Text(glance.statusText(at: now)).font(.caption) }
                if glance.result?.error?.message.localizedCaseInsensitiveContains("denied") == true {
                    Button("Open Location Settings") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!)
                    }.accessibilityLabel("Open Location Settings for route: \(route.name)")
                }
                if glance.route.mode == .transit && glance.result?.duration != nil { Text("Travel time from departure").font(.caption) }
            }
        }
        if controller.store.routes.isEmpty { Text("Add your first route using Edit Routes…") }
        if let error = controller.store.loadError { Text(error) }
        if let error = controller.sharingError ?? controller.producer?.publicationError { Text(error) }
        if let error = controller.handoffError { Text(error) }
        Button("Refresh Routes", systemImage: "arrow.clockwise") { controller.refresh() }
            .disabled(controller.store.routes.isEmpty || controller.producer?.isRefreshing != false)
        Button("Edit Routes…") { controller.showRoutes() }
        Divider()
        Button("Quit CommutePeek") { NSApplication.shared.terminate(nil) }
    }
    private func trendSuffix(_ glance: GlancePresentation) -> String {
        switch glance.trendSymbol {
        case "arrow.up": " ↑"
        case "arrow.down": " ↓"
        case "arrow.right": " →"
        default: ""
        }
    }
}
