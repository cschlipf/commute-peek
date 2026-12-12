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
        let glance = entry.routeID.flatMap { id in try? container?.glance(routeID: RouteID(id), at: now, readAt: readAt, expectedSession: entry.session, requireSession: true) }
        VStack(alignment: .leading, spacing: 6) {
            if let glance {
                Label(glance.route.name, systemImage: glance.symbol).font(.headline).lineLimit(1).help(glance.route.name)
                HStack {
                    Text(glance.durationText).font(.title.bold()).minimumScaleFactor(0.65).lineLimit(1)
                    if let symbol = glance.trendSymbol {
                        Image(systemName: symbol).foregroundStyle(glance.route.mode == .driving ? (glance.result?.trend == .increasing ? Color.orange : (glance.result?.trend == .decreasing ? Color.green : Color.secondary)) : Color.secondary)
                    }
                }
                Text(glance.originText(at: now)).font(.caption).lineLimit(2)
                Text(glance.statusText(at: now)).font(.caption2).foregroundStyle(.secondary).lineLimit(3)
            } else {
                Label("CommutePeek", systemImage: "point.topleft.down.to.point.bottomright.curvepath").font(.headline)
                Text(container == nil ? "Shared storage unavailable. Open CommutePeek." : "Choose a route in Edit Widget. Open CommutePeek to add routes.").font(.caption)
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(.background, for: .widget)
            .widgetURL(glance?.mapsHandoff?.url ?? URL(string: "commutepeek://routes")!)
    }
}
@main struct CommutePeekWidget: Widget {
    let kind = "CommutePeekSmall"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: RouteIntent.self, provider: Provider()) { WidgetView(entry: $0) }
            .configurationDisplayName("CommutePeek Route").description("One saved route, using the app’s latest estimate.")
            .supportedFamilies([.systemSmall])
    }
}
