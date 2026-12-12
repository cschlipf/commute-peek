// Compile/link fixture only. This is not an installed or registered widget.
import SwiftUI
import WidgetKit

struct CheckEntry: TimelineEntry {
    let date: Date
}

struct CheckProvider: TimelineProvider {
    func placeholder(in context: Context) -> CheckEntry { CheckEntry(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (CheckEntry) -> Void) {
        completion(CheckEntry(date: .now))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<CheckEntry>) -> Void) {
        completion(Timeline(entries: [CheckEntry(date: .now)], policy: .after(.now.addingTimeInterval(300))))
    }
}

struct CompileCheckWidget: Widget {
    let kind = "CommutePeekCompileCheck"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CheckProvider()) { entry in
            VStack {
                Text("CommutePeek · Test fixture")
                Text(entry.date, style: .time)
            }
            .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("CommutePeek Compile Check")
        .description("Compilation fixture, no real ETA or runtime verification.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
