import SwiftUI
import WidgetKit
struct Entry: TimelineEntry { let date: Date; let snapshot: Snapshot?; let error: String? }
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now, snapshot: nil, error: "Fixture preview — no ETA") }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(load()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let initial = load()
        let entries = expiryTimelineDates(for: initial.snapshot, now: initial.date).map {
            Entry(date: $0, snapshot: initial.snapshot, error: initial.error)
        }
        completion(Timeline(entries: entries, policy: .after(initial.date.addingTimeInterval(300))))
    }
    func load() -> Entry {
        do { return Entry(date: .now, snapshot: try SnapshotStore().read(), error: nil) }
        catch { return Entry(date: .now, snapshot: nil, error: error.localizedDescription) }
    }
}
struct WidgetView: View {
    let entry: Entry
    var body: some View {
        VStack(alignment: .leading) {
            Text("CommutePeek").font(.headline)
            if let error = entry.error { Text("Unavailable: \(error)").font(.caption) }
            ForEach(Array((entry.snapshot?.entries ?? []).prefix(2))) { value in
                Text("\(value.label): \(value.display(at: entry.date))").font(.caption)
                if let departure = value.departureDisplay(at: entry.date) { Text(departure).font(.caption2) }
                Text(value.requestedAt, style: .relative).font(.caption2)
            }
            if let count = entry.snapshot?.entries.count, count > 2 { Text("+\(count - 2) more in companion").font(.caption2) }
            Link("Open companion / Maps", destination: URL(string: "commuterspike://open")!)
        }.containerBackground(.fill.tertiary, for: .widget)
    }
}
@main struct CommutePeekWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CommuterSpike", provider: Provider()) { WidgetView(entry: $0) }
            .configurationDisplayName("CommutePeek spike").description("Latest companion snapshot; no widget route queries.")
            .supportedFamilies([.systemMedium])
    }
}
