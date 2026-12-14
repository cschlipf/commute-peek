import SwiftUI
import WidgetKit
import AppIntents
import CommutePeekModel

struct Entry: TimelineEntry {
    var date: Date
    var session: UUID?
}
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping @Sendable (Entry) -> Void) {
        Task { @MainActor in completion(entries().first!) }
    }
    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<Entry>) -> Void) {
        Task { @MainActor in completion(Timeline(entries: entries(), policy: .after(Date().addingTimeInterval(300)))) }
    }
    @MainActor private func entries() -> [Entry] {
        let now = Date()
        let snapshot = try? SharedContainer().resultsURL
        let active = snapshot.flatMap { try? FileResultSnapshots(url: $0).readActive(at: now) }
        let dates = [now] + GlancePresentation.transitionDates(snapshot: active, after: now)
        return dates.map { Entry(date: $0, session: active?.session) }
    }
}
struct WidgetView: View {
    let entry: Entry
    @Environment(\.widgetFamily) private var family
    @MainActor var body: some View {
        // Validate against current files even when WidgetKit renders an old cached entry.
        let readAt = Date()
        let now = max(readAt, entry.date)
        let container = try? SharedContainer()
        let count = family == .systemLarge ? 5 : (family == .systemMedium ? 2 : 1)
        let contents = container?.orderedWidgetContents(count: count, at: now, readAt: readAt, expectedSession: entry.session)
            ?? Array(repeating: .recovery(.storageUnavailable), count: count)
        Group {
            if family == .systemLarge {
                LargeWidgetContent(contents: contents, now: now)
            } else if family == .systemMedium {
                MediumWidgetContent(contents: contents, now: now)
            } else {
                SmallWidgetContent(content: contents.first ?? .recovery(.storageUnavailable), now: now)
            }
        }.containerBackground(.background, for: .widget)
    }
}
struct SmallWidgetContent: View {
    let content: WidgetRouteContent
    let now: Date
    private var glance: GlancePresentation? { if case .glance(let value) = content { value } else { nil } }
    var body: some View {
        VStack(spacing: 2) {
            routeContent
            WidgetActionsToolbar()
        }
    }
    private var routeContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let glance {
                Label(glance.route.name, systemImage: glance.symbol).font(.headline).lineLimit(1).help(glance.route.name)
                HStack {
                    Text(glance.durationText).font(.system(size: glance.result?.availability == .previous || glance.result?.duration == nil ? 20 : 28, weight: .bold)).minimumScaleFactor(0.5).lineLimit(1)
                    if let symbol = glance.trendSymbol {
                        Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                    }
                }
                WidgetOrigin(glance: glance, now: now)
                if let summary = glance.widgetErrorSummary {
                    Text(summary).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                }
                if let success = glance.successfulStatusText(at: now) {
                    Text(success).font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
                    if glance.result?.availability == .previous {
                        Text("Not current").font(.caption2).foregroundStyle(.secondary)
                    }
                } else if glance.result?.error == nil {
                    Text(glance.statusText(at: now)).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                }
            } else {
                Label("CommutePeek", systemImage: "point.topleft.down.to.point.bottomright.curvepath").font(.headline)
                if case .recovery(let recovery) = content { Text(recovery.message).font(.caption) }
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(glance?.route.name ?? "CommutePeek")
            .accessibilityValue(glance?.accessibilitySummary(at: now) ?? recoveryMessage)
            .help(glance?.helpText(at: now) ?? recoveryMessage)
            .widgetURL(glance?.mapsHandoff?.url)
    }
}
private extension SmallWidgetContent {
    var recoveryMessage: String { if case .recovery(let recovery) = content { recovery.message } else { "" } }
}
/// One gallery entry; existing placements resolve the current saved order.
struct CommutePeekWidget: Widget {
    let kind = "CommutePeekSmall"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { WidgetView(entry: $0) }
            .configurationDisplayName("CommutePeek")
            .description("Your first route in Small, first two in Medium, and all saved routes in Large. Reorder routes in CommutePeek.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct MediumWidgetContent: View {
    let contents: [WidgetRouteContent]
    let now: Date
    var body: some View {
        VStack(spacing: 2) {
            routeContent
            WidgetActionsToolbar()
        }
    }
    private var routeContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(contents.enumerated()), id: \.offset) { index, content in
                if index > 0 { Divider() }
                if case .glance(let glance) = content {
                    GuardedMapsRow(url: glance.mapsHandoff?.url) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Image(systemName: glance.symbol).foregroundStyle(.blue)
                                Text(glance.route.name).font(.headline).lineLimit(1).truncationMode(.tail).help(glance.route.name)
                                Spacer(minLength: 0)
                                HStack(spacing: 5) {
                                    Text(glance.durationText).font(.title3.bold())
                                    if let symbol = glance.trendSymbol {
                                        Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                                    }
                                }.fixedSize(horizontal: true, vertical: false).layoutPriority(1)
                            }
                            WidgetOrigin(glance: glance, now: now).padding(.leading, 25)
                            if let error = glance.result?.error {
                                Text(glance.widgetErrorSummary ?? error.message).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                            }
                            if let success = glance.successfulStatusText(at: now) {
                                Text(success + (glance.result?.availability == .previous ? " · Not current" : ""))
                                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.85)
                            } else if glance.result?.error == nil {
                                Text(glance.statusText(at: now)).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                            }
                        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }.buttonStyle(.plain).accessibilityLabel("Open Maps for route: \(glance.route.name)")
                        .accessibilityValue(glance.accessibilitySummary(at: now))
                        .help(glance.helpText(at: now))
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(index == 0 ? "First Route" : "Second Route").font(.headline)
                        if case .recovery(let recovery) = content { Text(recovery.message).font(.caption) }
                    }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
#if !WIDGET_RENDER_CHECK
@main struct CommutePeekWidgets: WidgetBundle {
    var body: some Widget { CommutePeekWidget() }
}

#endif

/// Keep a long origin from consuming the departure's layout space.
struct WidgetOrigin: View {
    let glance: GlancePresentation
    let now: Date
    var font: Font = .caption
    var body: some View {
        HStack(spacing: 3) {
            Text(glance.originLabel).lineLimit(1).truncationMode(.tail).frame(minWidth: 0, alignment: .leading)
            if let departure = glance.departureLabel(at: now) {
                Text(departure).fixedSize(horizontal: true, vertical: false).layoutPriority(1)
            }
        }.font(font).accessibilityElement(children: .ignore)
            .accessibilityLabel(glance.originText(at: now)).help(glance.originText(at: now))
    }
}

/// An unavailable journey remains readable without becoming a management link.
private struct GuardedMapsRow<Content: View>: View {
    let url: URL?
    @ViewBuilder let content: () -> Content
    var body: some View {
        if let url { Link(destination: url, label: content) }
        else { content() }
    }
}

/// Pure content: no storage/provider access, also used by synthetic render checks.
struct LargeWidgetContent: View {
    let contents: [WidgetRouteContent]
    let now: Date
    private var routes: [GlancePresentation] {
        Array(contents.compactMap { if case .glance(let glance) = $0 { glance } else { nil } }.prefix(5))
    }
    private var storageUnavailable: Bool {
        contents.contains { if case .recovery(.storageUnavailable) = $0 { true } else { false } }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("CommutePeek").fontWeight(.semibold)
                Spacer()
                if !storageUnavailable { Text("\(routes.count) \(routes.count == 1 ? "route" : "routes")") }
                WidgetActionsToolbar()
            }.font(.system(size: 13)).foregroundStyle(.secondary)
            if storageUnavailable {
                Text("Shared storage unavailable").font(.headline)
                Text(WidgetRecovery.storageUnavailable.message).font(.caption).foregroundStyle(.secondary)
            } else if routes.isEmpty {
                Text("No saved routes").font(.headline)
                Text(WidgetRecovery.noSavedRoutes.message).font(.caption).foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(routes.enumerated()), id: \.element.route.id) { index, glance in
                        if index > 0 { Divider() }
                        LargeWidgetRow(glance: glance, now: now)
                            .frame(maxHeight: 62)
                    }
                }.frame(maxHeight: .infinity, alignment: .top)
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// WidgetKit owns the right-click menu; explicit App Intent buttons provide
/// management/refresh without changing the route's Maps click target.
private struct WidgetActionsToolbar: View {
    var body: some View {
        HStack(spacing: 12) {
            Button(intent: EditWidgetRoutesIntent()) {
                Image(systemName: "pencil").frame(width: 20, height: 18)
            }.accessibilityLabel("Edit Routes").help("Edit Routes")
            Button(intent: RefreshWidgetRoutesIntent()) {
                Image(systemName: "arrow.clockwise").frame(width: 20, height: 18)
            }.accessibilityLabel("Refresh Routes").help("Refresh Routes")
        }.buttonStyle(.plain).font(.system(size: 12)).foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}
private struct LargeWidgetRow: View {
    let glance: GlancePresentation
    let now: Date
    var body: some View {
        GuardedMapsRow(url: glance.mapsHandoff?.url) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: glance.symbol).foregroundStyle(.blue).frame(width: 20)
                    Text(glance.route.name).lineLimit(1).truncationMode(.tail)
                    Spacer(minLength: 0)
                    HStack(spacing: 4) {
                        Text(glance.durationText)
                        if let symbol = glance.trendSymbol {
                            Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                        }
                    }.fixedSize(horizontal: true, vertical: false).layoutPriority(1)
                }.font(.system(size: 16, weight: .semibold))
                // The departure keeps its complete date while only the origin truncates.
                WidgetOrigin(glance: glance, now: now, font: .system(size: 11))
                    .foregroundStyle(.secondary).padding(.leading, 26)
                VStack(alignment: .leading, spacing: 0) {
                    if let error = glance.widgetErrorSummary {
                        Text(error).lineLimit(1).truncationMode(.tail)
                    }
                    if let success = glance.successfulStatusText(at: now) {
                        Text(success + (glance.result?.availability == .previous ? " · Not current" : ""))
                            .lineLimit(1).minimumScaleFactor(0.85)
                    } else if glance.result?.error == nil {
                        Text(glance.statusText(at: now)).lineLimit(1)
                    }
                }.font(.system(size: 10)).foregroundStyle(.secondary).padding(.leading, 26)
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(glance.mapsHandoff == nil ? glance.route.name : "Open Maps for route: \(glance.route.name)")
            .accessibilityValue("\(glance.route.mode.rawValue). \(glance.accessibilitySummary(at: now))")
            .help("\(glance.route.mode.rawValue). \(glance.helpText(at: now))")
    }
}
