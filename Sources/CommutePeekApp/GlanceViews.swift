import SwiftUI
import CommutePeekModel

struct GlancePopover: View {
    let controller: ProducerController
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(alignment: .leading, spacing: 12) {
                if let glance = controller.glance(at: context.date) {
                    Button {
                        if let link = glance.mapsHandoff { controller.handle(link.url) }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(glance.route.name, systemImage: glance.symbol).font(.headline).lineLimit(1).help(glance.route.name)
                            HStack {
                                Text(glance.durationText).font(.largeTitle)
                                if let symbol = glance.trendSymbol {
                                    Image(systemName: symbol).foregroundStyle(trendColor(glance))
                                }
                            }
                            Text(glance.originText(at: context.date)).font(.subheadline)
                            Text(glance.statusText(at: context.date)).font(.caption).foregroundStyle(.secondary)
                            if glance.route.mode == .transit { Text("Travel time from departure").font(.caption).foregroundStyle(.secondary) }
                        }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                    }.buttonStyle(.plain).disabled(glance.mapsHandoff == nil)
                    if glance.result?.error != nil {
                        Button("Edit Route…") {
                            manage(add: false)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { NotificationCenter.default.post(name: .editRouteRequested, object: nil) }
                        }
                    }
                    Button("Try Again", systemImage: "arrow.clockwise") { controller.refresh() }.disabled(controller.producer?.isRefreshing != false)
                    if glance.result?.error?.message.localizedCaseInsensitiveContains("denied") == true {
                        Button("Open Location Settings") { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!) }
                    }
                } else {
                    Text("Add your first route").font(.headline)
                    Button("Add Route", systemImage: "plus") { manage(add: true) }
                }
                if let error = controller.store.loadError { Text(error).font(.caption).foregroundStyle(.red) }
                if let error = controller.sharingError ?? controller.producer?.publicationError { Text(error).font(.caption).foregroundStyle(.red).textSelection(.enabled) }
                if let error = controller.handoffError { Text(error).font(.caption).foregroundStyle(.red) }
                Button("Manage Routes…") { manage(add: false) }
                Divider()
                Button("Quit CommutePeek") { NSApplication.shared.terminate(nil) }
            }.padding(16).frame(width: 320).font(.system(size: 14))
        }
    }
    private func manage(add: Bool) {
        openWindow(id: "routes"); NSApplication.shared.activate(ignoringOtherApps: true)
        if add { DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { NotificationCenter.default.post(name: .addRouteRequested, object: nil) } }
    }
    private func trendColor(_ glance: GlancePresentation) -> Color {
        guard glance.route.mode == .driving else { return .secondary }
        return switch glance.result?.trend { case .increasing: .orange; case .decreasing: .green; default: .secondary }
    }
}
