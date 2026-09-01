import WidgetKit
import SwiftUI

struct PebbleWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: PebbleWidgetSnapshot?
}

struct PebbleWidgetProvider: TimelineProvider {
    func placeholder(
        in context: Context
    ) -> PebbleWidgetEntry {
        PebbleWidgetEntry(
            date: Date(),
            snapshot: PebbleWidgetSnapshot(
                text: "I am confident.",
                context: "Social",
                belief: "Getting there",
                updatedAt: Date()
            )
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (PebbleWidgetEntry) -> Void
    ) {
        completion(
            PebbleWidgetEntry(
                date: Date(),
                snapshot: loadSnapshot()
            )
        )
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (
            Timeline<PebbleWidgetEntry>
        ) -> Void
    ) {
        let entry = PebbleWidgetEntry(
            date: Date(),
            snapshot: loadSnapshot()
        )

        let timeline = Timeline(
            entries: [entry],
            policy: .never
        )

        completion(timeline)
    }

    private func loadSnapshot() -> PebbleWidgetSnapshot? {
        guard
            let defaults = UserDefaults(
                suiteName: WidgetShared.appGroup
            ),
            let data = defaults.data(
                forKey: WidgetShared.snapshotKey
            ),
            let snapshot = try? JSONDecoder().decode(
                PebbleWidgetSnapshot.self,
                from: data
            )
        else {
            return nil
        }

        return snapshot
    }
}

struct PebbleWidgetEntryView: View {
    let entry: PebbleWidgetEntry

    var body: some View {
        if let snapshot = entry.snapshot {
            VStack(
                alignment: .leading,
                spacing: 8
            ) {
                Text("pebble")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

                Text(snapshot.text)
                    .font(.headline)
                    .lineLimit(3)

                Spacer(minLength: 0)

                Text(
                    "\(snapshot.context) · \(snapshot.belief)"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
            .padding()
            .containerBackground(
                .fill.tertiary,
                for: .widget
            )
        } else {
            VStack(
                alignment: .leading,
                spacing: 8
            ) {
                Text("pebble")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

                Text("No active Pebbles")
                    .font(.headline)

                Text(
                    "Create a Pebble to see it here."
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                Spacer(minLength: 0)
            }
            .padding()
            .containerBackground(
                .fill.tertiary,
                for: .widget
            )
        }
    }
}

struct PebbleWidget: Widget {
    let kind: String = WidgetShared.widgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: PebbleWidgetProvider()
        ) { entry in
            PebbleWidgetEntryView(
                entry: entry
            )
        }
        .configurationDisplayName("Pebble")
        .description(
            "Keep an active Pebble nearby."
        )
        .supportedFamilies([
            .systemSmall
        ])
    }
}

#Preview(
    as: .systemSmall
) {
    PebbleWidget()
} timeline: {
    PebbleWidgetEntry(
        date: Date(),
        snapshot: PebbleWidgetSnapshot(
            text: "I am confident.",
            context: "Social",
            belief: "Getting there",
            updatedAt: Date()
        )
    )
}
