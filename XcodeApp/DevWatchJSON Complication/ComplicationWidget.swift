import DevWatchCore
import SwiftUI
import WidgetKit

@main
struct DevWatchComplicationBundle: WidgetBundle {
    var body: some Widget {
        DevWatchStatusWidget()
    }
}

struct DevWatchStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: DevWatchComplicationKind.status,
            provider: StatusTimelineProvider()
        ) { entry in
            ComplicationEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    ComplicationBackground()
                }
        }
        .configurationDisplayName("status.json")
        .description("Passos, clima e bateria no mostrador.")
        .supportedFamilies([
            .accessoryRectangular,
            .accessoryInline,
            .accessoryCircular,
            .accessoryCorner,
        ])
        .contentMarginsDisabled()
    }
}

struct StatusEntry: TimelineEntry {
    let date: Date
    let snapshot: ComplicationSnapshot
}

struct StatusTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> StatusEntry {
        StatusEntry(date: Date(), snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (StatusEntry) -> Void) {
        let snapshot = context.isPreview
            ? ComplicationSnapshot.sample
            : (ComplicationSnapshotStore.load() ?? .unavailable)
        completion(StatusEntry(date: Date(), snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let now = Date()
        let snapshot = context.isPreview
            ? ComplicationSnapshot.sample
            : (ComplicationSnapshotStore.load() ?? .unavailable)
        let entry = StatusEntry(date: now, snapshot: snapshot)
        let refresh = Calendar.current.date(byAdding: .minute, value: 30, to: now)
            ?? now.addingTimeInterval(30 * 60)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
}
