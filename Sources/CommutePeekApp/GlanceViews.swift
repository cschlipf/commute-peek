import SwiftUI
import CommutePeekModel

struct GlancePopover: View {
    let controller: ProducerController
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("CommutePeek").font(.headline)
                    Spacer()
                    Button { controller.refresh() } label: {
                        Image(systemName: "arrow.clockwise").frame(width: 32, height: 32)
                    }.buttonStyle(.plain).help("Refresh routes").accessibilityLabel("Refresh routes")
                        .disabled(controller.store.routes.isEmpty || controller.producer?.isRefreshing != false)
                }
                if controller.store.routes.isEmpty {
                    Text("Add your first route").font(.headline)
                    Button("Add Route", systemImage: "plus") { manage(add: true) }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(controller.store.routes.prefix(5)) { route in
                                if let glance = controller.glance(routeID: route.id, at: context.date) {
                                    row(glance, at: context.date)
                                    Divider()
                                }
                            }
                        }
                    }.frame(maxHeight: 560)
                }
                if let error = controller.menuSelection.error { errorText(error) }
                if let error = controller.store.loadError { errorText(error) }
                if let error = controller.sharingError ?? controller.producer?.publicationError { errorText(error) }
                if let error = controller.handoffError { errorText(error) }
                Button("Edit Routes…") { manage(add: false) }
                Divider()
                Button("Quit CommutePeek") { NSApplication.shared.terminate(nil) }
            }.padding(16).frame(width: 440).font(.system(size: 14)).buttonStyle(.plain)
        }
    }
    private func row(_ glance: GlancePresentation, at now: Date) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 8) {
                Button {
                    if let link = glance.mapsHandoff { controller.handle(link.url) }
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: glance.symbol).foregroundStyle(.blue).frame(width: 22)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(glance.route.name).font(.headline).lineLimit(1).help(glance.route.name)
                            HStack(spacing: 3) {
                                Text(glance.originLabel).lineLimit(1).truncationMode(.tail)
                                if let departure = glance.departureLabel(at: now) {
                                    Text(departure).fixedSize()
                                }
                            }.font(.caption).foregroundStyle(.secondary)
                        }.frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: 6) {
                            if glance.showsWarning { Image(systemName: "exclamationmark.triangle").foregroundStyle(.secondary) }
                            Text(glance.durationText).font(.system(size: 17, weight: .semibold)).fixedSize()
                            if let symbol = glance.trendSymbol {
                                Image(systemName: symbol).foregroundStyle(trendColor(glance))
                            }
                        }.layoutPriority(1)
                    }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(glance.mapsHandoff == nil)
                    .accessibilityLabel("Open Maps for route: \(glance.route.name)")
                    .accessibilityValue("\(glance.durationText). \(glance.originText(at: now)). \(glance.statusText(at: now))")
                    .help("Open Maps for route: \(glance.route.name)")
                Button { controller.selectMenuRoute(glance.route.id) } label: {
                    Image(systemName: controller.menuSelection.routeID == glance.route.id ? "star.fill" : "star")
                        .foregroundStyle(controller.menuSelection.routeID == glance.route.id ? Color.accentColor : .secondary)
                        .frame(width: 32, height: 32)
                }.buttonStyle(.plain)
                    .help("Show in menu bar: \(glance.route.name)")
                    .accessibilityLabel("Show in menu bar: \(glance.route.name)")
                    .accessibilityValue(controller.menuSelection.routeID == glance.route.id ? "Selected" : "Not selected")
            }
            VStack(alignment: .leading, spacing: 6) {
                if !glance.statusText(at: now).isEmpty {
                    Text(glance.statusText(at: now)).font(.caption).foregroundStyle(.secondary)
                }
                if glance.route.mode == .transit && glance.result?.duration != nil {
                    Text("Travel time from departure").font(.caption).foregroundStyle(.secondary)
                }
                if glance.result?.error != nil {
                    Button("Edit Route…") {
                        manage(add: false)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            NotificationCenter.default.post(name: .editRouteRequested, object: glance.route.id)
                        }
                    }.accessibilityLabel("Edit route: \(glance.route.name)")
                }
                if glance.result?.error?.message.localizedCaseInsensitiveContains("denied") == true {
                    Button("Open Location Settings") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!)
                    }.accessibilityLabel("Open Location Settings for route: \(glance.route.name)")
                }
            }
        }.accessibilityElement(children: .contain)
    }
    private func errorText(_ error: String) -> some View { Text(error).font(.caption).foregroundStyle(.red).textSelection(.enabled) }
    private func manage(add: Bool) {
        openWindow(id: "routes"); NSApplication.shared.activate(ignoringOtherApps: true)
        if add { DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { NotificationCenter.default.post(name: .addRouteRequested, object: nil) } }
    }
    private func trendColor(_ glance: GlancePresentation) -> Color {
        guard glance.route.mode == .driving else { return .secondary }
        return switch glance.result?.trend { case .increasing: .orange; case .decreasing: .green; default: .secondary }
    }
}
