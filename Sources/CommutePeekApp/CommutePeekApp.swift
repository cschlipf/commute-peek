import SwiftUI
import CommutePeekModel
import Darwin

@main struct CommutePeekApp: App {
    @NSApplicationDelegateAdaptor(ProducerController.self) private var controller
    init() {
        if CommandLine.arguments.contains("--diagnose-sharing") {
            ProducerController.diagnoseSharing()
            exit(EXIT_SUCCESS)
        }
    }
    var body: some Scene {
        Window("Routes — CommutePeek", id: "routes") {
            RoutesView(store: controller.store, reload: controller.reloadRoutes)

        }.defaultSize(width: 640, height: 520)
        MenuBarExtra {
            GlancePopover(controller: controller)
        } label: {
            let now = controller.evaluationDate
            let glance = controller.glance(at: now)
                HStack(spacing: 4) {
                    Image(systemName: glance?.showsWarning == true ? "exclamationmark.triangle" : (glance?.symbol ?? "point.topleft.down.to.point.bottomright.curvepath"))
                    if let glance { Text(glance.durationText) }
                    if let glance, let symbol = glance.trendSymbol {
                        Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                    }
                }
                    .help(glance.map { "\($0.route.name) · \($0.statusText(at: now))" } ?? "CommutePeek — Add Route")
        }.menuBarExtraStyle(.window)
    }
}
