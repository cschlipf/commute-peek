import SwiftUI
import WidgetKit
import AppIntents
import CommutePeekModel

struct RouteEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Route"
    static let defaultQuery = RouteQuery()
    var id: String
    var name: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}
struct RouteQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [RouteEntity] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }
    func suggestedEntities() async throws -> [RouteEntity] {
        try SharedContainer().readConfiguration().routes.map { RouteEntity(id: $0.id.rawValue, name: $0.name) }
    }
}
struct RouteIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Route"
    static let description = IntentDescription("Choose one saved route.")
    @Parameter(title: "Route") var route: RouteEntity?
}
struct Entry: TimelineEntry {
    var date: Date
    var routeID: String?
    var session: UUID?
}
struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now) }
    func snapshot(for configuration: RouteIntent, in context: Context) async -> Entry { await entries(configuration).first! }
    func timeline(for configuration: RouteIntent, in context: Context) async -> Timeline<Entry> {
        Timeline(entries: await entries(configuration), policy: .after(Date().addingTimeInterval(300)))
    }
    @MainActor private func entries(_ configuration: RouteIntent) -> [Entry] {
        let now = Date()
        let snapshot = try? SharedContainer().resultsURL
        let active = snapshot.flatMap { try? FileResultSnapshots(url: $0).readActive(at: now) }
        let dates = [now] + GlancePresentation.transitionDates(snapshot: active, after: now)
        return dates.map { Entry(date: $0, routeID: configuration.route?.id, session: active?.session) }
    }
}
struct WidgetView: View {
    let entry: Entry
    @MainActor var body: some View {
        // Validate against current files even when WidgetKit renders an old cached entry.
        let readAt = Date()
        let now = max(readAt, entry.date)
        let container = try? SharedContainer()
        let content = container?.widgetContents(ids: [entry.routeID.map(RouteID.init)], at: now, readAt: readAt, expectedSession: entry.session).first ?? .recovery(.storageUnavailable)
        SmallWidgetContent(content: content, now: now)
            .containerBackground(.background, for: .widget)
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
            .widgetURL(glance?.mapsHandoff?.url ?? URL(string: "commutepeek://routes")!)
    }
}
private extension SmallWidgetContent {
    var recoveryMessage: String { if case .recovery(let recovery) = content { recovery.message } else { "" } }
}
struct CommutePeekSmallWidget: Widget {
    let kind = "CommutePeekSmall"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: RouteIntent.self, provider: Provider()) { WidgetView(entry: $0) }
            .configurationDisplayName("CommutePeek Route").description("One saved route, using the app’s latest estimate.")
            .supportedFamilies([.systemSmall])
    }
}

struct MediumRouteIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Routes"
    static let description = IntentDescription("Choose two different saved routes.")
    @Parameter(title: "First Route") var firstRoute: RouteEntity?
    @Parameter(title: "Second Route") var secondRoute: RouteEntity?
}
struct MediumEntry: TimelineEntry {
    var date: Date
    var ids: [String?]
    var session: UUID?
}
struct MediumProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> MediumEntry { MediumEntry(date: .now, ids: [nil, nil]) }
    func snapshot(for configuration: MediumRouteIntent, in context: Context) async -> MediumEntry { await entries(configuration).first! }
    func timeline(for configuration: MediumRouteIntent, in context: Context) async -> Timeline<MediumEntry> {
        Timeline(entries: await entries(configuration), policy: .after(Date().addingTimeInterval(300)))
    }
    @MainActor private func entries(_ configuration: MediumRouteIntent) -> [MediumEntry] {
        let now = Date()
        let active = (try? SharedContainer().resultsURL).flatMap { try? FileResultSnapshots(url: $0).readActive(at: now) }
        return ([now] + GlancePresentation.transitionDates(snapshot: active, after: now)).map {
            MediumEntry(date: $0, ids: [configuration.firstRoute?.id, configuration.secondRoute?.id], session: active?.session)
        }
    }
}
struct MediumWidgetView: View {
    let entry: MediumEntry
    @MainActor var body: some View {
        let readAt = Date(), now = max(Date(), entry.date)
        let container = try? SharedContainer()
        let contents = container?.widgetContents(ids: entry.ids.map { $0.map(RouteID.init) }, at: now, readAt: readAt, expectedSession: entry.session) ?? entry.ids.map { _ in .recovery(.storageUnavailable) }
        MediumWidgetContent(contents: contents, now: now)
            .containerBackground(.background, for: .widget)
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
                    Link(destination: glance.mapsHandoff?.url ?? URL(string: "commutepeek://routes")!) {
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
struct CommutePeekMediumWidget: Widget {
    let kind = "CommutePeekMedium"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: MediumRouteIntent.self, provider: MediumProvider()) { MediumWidgetView(entry: $0) }
            .configurationDisplayName("CommutePeek Routes").description("Two independently selected routes, using the app’s latest estimates.")
            .supportedFamilies([.systemMedium])
    }
}
#if !WIDGET_RENDER_CHECK
@main struct CommutePeekWidgets: WidgetBundle {
    var body: some Widget { CommutePeekSmallWidget(); CommutePeekMediumWidget() }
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
