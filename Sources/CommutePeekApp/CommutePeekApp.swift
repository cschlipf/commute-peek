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
            RoutesView(store: controller.store, menuSelection: controller.menuSelection, reload: controller.reloadRoutes)

        }.defaultSize(width: 640, height: 520)
        MenuBarExtra {
            GlancePopover(controller: controller)
        } label: {
            let now = controller.evaluationDate
            let glance = controller.glance(at: now)
                HStack(spacing: 4) {
                    Image(systemName: glance?.symbol ?? "point.topleft.down.to.point.bottomright.curvepath")
                    if glance?.showsWarning == true { Image(systemName: "exclamationmark.triangle") }
                    if let glance { Text(glance.durationText) }
                    if let glance, let symbol = glance.trendSymbol {
                        Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                    }
                }
                    .help(glance.map { $0.helpText(at: now) } ?? "CommutePeek — Add Route")
        }.menuBarExtraStyle(.window)
    }
}
