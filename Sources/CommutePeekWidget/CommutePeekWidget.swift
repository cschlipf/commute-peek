import SwiftUI
import WidgetKit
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
        let count = family == .systemMedium ? 2 : 1
        let contents = container?.orderedWidgetContents(count: count, at: now, readAt: readAt, expectedSession: entry.session)
            ?? Array(repeating: .recovery(.storageUnavailable), count: count)
        Group {
            if family == .systemMedium {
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
            .description("Your first route in Small and first two routes in Medium. Reorder routes in CommutePeek to change them.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct MediumWidgetContent: View {
    let contents: [WidgetRouteContent]
    let now: Date
    var body: some View {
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
    var body: some View {
        HStack(spacing: 3) {
            Text(glance.originLabel).lineLimit(1).truncationMode(.tail).frame(minWidth: 0, alignment: .leading)
            if let departure = glance.departureLabel(at: now) {
                Text(departure).fixedSize(horizontal: true, vertical: false).layoutPriority(1)
            }
        }.font(.caption).accessibilityElement(children: .ignore)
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
