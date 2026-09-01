import Foundation

enum WidgetShared {
    static let appGroup = "group.com.kevinterrier.Pebble"
    static let snapshotKey = "PebbleWidgetSnapshot"
    static let widgetKind = "PebbleWidget"
}

struct PebbleWidgetSnapshot: Codable {
    let text: String
    let context: String
    let belief: String
    let updatedAt: Date
}
