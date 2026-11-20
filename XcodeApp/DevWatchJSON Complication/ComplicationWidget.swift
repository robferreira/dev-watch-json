import DevWatchCore
import SwiftUI
import WidgetKit

@main
struct DevWatchComplicationBundle: WidgetBundle {
    var body: some Widget {
        DevWatchStatusWidget()
        DevWatchLogoWidget()
    }
}

struct DevWatchLogoWidget: Widget {
    static let kind = "DevWatchJSONLogo"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: LogoTimelineProvider()) { _ in
            LogoComplicationView()
                .containerBackground(for: .widget) {
                    AccessoryWidgetBackground()
                }
        }
        .configurationDisplayName("</>")
        .description("Logo do DevWatch JSON. Abre o app.")
        .supportedFamilies([.accessoryCircular])
    }
}

struct LogoEntry: TimelineEntry {
    let date: Date
}

struct LogoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> LogoEntry {
        LogoEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (LogoEntry) -> Void) {
        completion(LogoEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LogoEntry>) -> Void) {
        completion(Timeline(entries: [LogoEntry(date: Date())], policy: .never))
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
        .description("Data, passos, clima e bateria no mostrador.")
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
        let now = Date()
        let snapshot = context.isPreview
            ? ComplicationSnapshot.sample
            : liveSnapshot(at: now)
        completion(StatusEntry(date: now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let now = Date()
        if context.isPreview {
            completion(Timeline(entries: [StatusEntry(date: now, snapshot: .sample)], policy: .never))
            return
        }
        let calendar = Calendar.autoupdatingCurrent
        let snapshot = liveSnapshot(at: now, calendar: calendar)
        let nextDay = ComplicationSnapshot.nextLocalDay(after: now, calendar: calendar)
        let rollover = snapshot.withLocalDate(nextDay, calendar: calendar)
        completion(Timeline(
            entries: [
                StatusEntry(date: now, snapshot: snapshot),
                StatusEntry(date: nextDay, snapshot: rollover),
            ],
            policy: .after(nextDay)
        ))
    }

    private func liveSnapshot(
        at now: Date,
        calendar: Calendar = .autoupdatingCurrent
    ) -> ComplicationSnapshot {
        let stored = ComplicationSnapshotStore.load() ?? .unavailable
        return stored.withLocalDate(now, calendar: calendar)
    }
}
