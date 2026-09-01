import Foundation
import SwiftData
import WidgetKit

enum WidgetDataService {
    @MainActor
    static func refresh(
        modelContext: ModelContext
    ) {
        let descriptor = FetchDescriptor<Pebble>(
            sortBy: [
                SortDescriptor(
                    \Pebble.createdAt,
                    order: .reverse
                )
            ]
        )

        let pebbles =
            (try? modelContext.fetch(descriptor)) ?? []

        let activePebbles =
            pebbles.filter {
                $0.status == .active
            }

        if let featuredPebble = activePebbles.first {
            let snapshot = PebbleWidgetSnapshot(
                text: featuredPebble.text,
                context: featuredPebble.context.rawValue,
                belief: featuredPebble.currentBelief.rawValue,
                updatedAt: Date()
            )

            save(snapshot)
        } else {
            clearSnapshot()
        }

        WidgetCenter.shared.reloadTimelines(
            ofKind: WidgetShared.widgetKind
        )
    }

    private static func save(
        _ snapshot: PebbleWidgetSnapshot
    ) {
        guard
            let defaults = UserDefaults(
                suiteName: WidgetShared.appGroup
            ),
            let data =
                try? JSONEncoder().encode(snapshot)
        else {
            return
        }

        defaults.set(
            data,
            forKey: WidgetShared.snapshotKey
        )
    }

    private static func clearSnapshot() {
        let defaults = UserDefaults(
            suiteName: WidgetShared.appGroup
        )

        defaults?.removeObject(
            forKey: WidgetShared.snapshotKey
        )
    }
}
