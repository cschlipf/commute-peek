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
                WidgetOrigin(glance: glance, now: now)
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
        let routes = (try? container?.readConfiguration().routes) ?? []
        let slots = WidgetRouteSelection.slots(entry.ids.map { $0.map(RouteID.init) }, available: routes.map(\.id))
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(slots.enumerated()), id: \.offset) { index, slot in
                if index > 0 { Divider() }
                if case .route(let id) = slot,
                   let glance = try? container?.glance(routeID: id, at: now, readAt: readAt, expectedSession: entry.session, requireSession: true) {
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
                                Text(error.message).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                            }
                            if let success = glance.result?.successfulRequestedAt {
                                Text("Last success \(GlancePresentation.time(success, relativeTo: now))" + (glance.result?.availability == .previous ? " · Not current" : ""))
                                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.85)
                            } else if glance.result?.error == nil {
                                Text(glance.statusText(at: now)).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                            }
                        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }.buttonStyle(.plain).accessibilityLabel("Open Maps for route: \(glance.route.name)")
                        .accessibilityValue("\(glance.durationText). \(glance.originText(at: now)). \(glance.statusText(at: now))")
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(index == 0 ? "First Route" : "Second Route").font(.headline)
                        Text(container == nil ? "Shared storage unavailable. Open CommutePeek." : (slot == .duplicateRoute ? "Choose a different route in Edit Widget." : "Choose a replacement route in Edit Widget.")).font(.caption)
                    }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(.background, for: .widget)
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
@main struct CommutePeekWidgets: WidgetBundle {
    var body: some Widget { CommutePeekSmallWidget(); CommutePeekMediumWidget() }
}

/// Keep a long origin from consuming the departure's layout space.
struct WidgetOrigin: View {
    let glance: GlancePresentation
    let now: Date
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 3) {
                Text(glance.originLabel).lineLimit(1).truncationMode(.tail)
                if let departure = glance.departureLabel(at: now) { Text(departure).fixedSize() }
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(glance.originLabel).lineLimit(1).truncationMode(.tail)
                if let departure = glance.departureLabel(at: now) { Text(departure).fixedSize(horizontal: false, vertical: true) }
            }
        }.font(.caption).accessibilityElement(children: .ignore)
            .accessibilityLabel(glance.originText(at: now)).help(glance.originText(at: now))
    }
}
