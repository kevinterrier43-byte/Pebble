import Foundation
import SwiftData

@Model
final class Pebble {
    var id: UUID
    var text: String
    var context: PebbleContext
    var createdAt: Date
    var startingBelief: BeliefLevel
    var currentBelief: BeliefLevel
    var reinforcementCount: Int
    var status: PebbleStatus
    var believedAt: Date?

    var reminderEnabled: Bool = false
    var reminderHour: Int?
    var reminderMinute: Int?

    init(
        id: UUID = UUID(),
        text: String,
        context: PebbleContext,
        createdAt: Date = Date(),
        startingBelief: BeliefLevel,
        currentBelief: BeliefLevel? = nil,
        reinforcementCount: Int = 0,
        status: PebbleStatus = .active,
        believedAt: Date? = nil,
        reminderEnabled: Bool = false,
        reminderHour: Int? = nil,
        reminderMinute: Int? = nil
    ) {
        self.id = id
        self.text = text
        self.context = context
        self.createdAt = createdAt
        self.startingBelief = startingBelief
        self.currentBelief = currentBelief ?? startingBelief
        self.reinforcementCount = reinforcementCount
        self.status = status
        self.believedAt = believedAt
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }
}

enum PebbleContext: String, Codable, CaseIterable {
    case social = "Social"
    case work = "Work"
    case study = "Study"
    case workout = "Workout"
    case dating = "Dating"
    case anytime = "Anytime"
}

enum BeliefLevel: String, Codable, CaseIterable {
    case notYet = "Not yet"
    case aLittle = "A little"
    case gettingThere = "Getting there"
    case mostlyTrue = "Mostly true"
}

enum PebbleStatus: String, Codable {
    case active = "Active"
    case believed = "Believed"
}
