import SwiftUI

enum Priority: Int, Codable, CaseIterable, Identifiable, Comparable {
    case low = 0
    case medium = 1
    case high = 2
    case urgent = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        case .urgent: "Urgent"
        }
    }

    var color: Color {
        switch self {
        case .low: .blue
        case .medium: .yellow
        case .high: .orange
        case .urgent: .red
        }
    }

    static func < (lhs: Priority, rhs: Priority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum RecurrenceFrequency: String, Codable, CaseIterable, Identifiable {
    case none
    case daily
    case weekly
    case monthly
    case yearly
    case custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: "Does not repeat"
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        case .custom: "Custom"
        }
    }
}

/// Embedded value type describing how an event/task/bill repeats.
/// Stored inline on the owning model (SwiftData supports Codable structs as attributes).
struct RecurrenceRule: Codable, Equatable {
    var frequency: RecurrenceFrequency = .none
    /// For `.custom`: repeat every `interval` units of `frequency`'s base unit (e.g. every 2 weeks).
    var interval: Int = 1
    /// For weekly/custom-weekly: which weekdays (1 = Sunday ... 7 = Saturday). Empty = same weekday as start date.
    var weekdays: [Int] = []
    /// Optional end date for the recurrence. Nil = repeats forever.
    var endDate: Date?

    static let none = RecurrenceRule(frequency: .none)

    var isRecurring: Bool { frequency != .none }
}

/// Reminder lead time before a due date/event/important date.
/// Equatable/Hashable by value so it works as a stable Picker tag and ForEach id.
struct ReminderOffset: Codable, Hashable {
    enum Unit: String, Codable, CaseIterable {
        case minutes, hours, days, weeks
    }

    var value: Int
    var unit: Unit

    var timeInterval: TimeInterval {
        switch unit {
        case .minutes: TimeInterval(value * 60)
        case .hours: TimeInterval(value * 3600)
        case .days: TimeInterval(value * 86400)
        case .weeks: TimeInterval(value * 604800)
        }
    }

    var label: String {
        let unitLabel = value == 1 ? String(unit.rawValue.dropLast()) : unit.rawValue
        return "\(value) \(unitLabel) before"
    }

    static let oneDayBefore = ReminderOffset(value: 1, unit: .days)
    static let oneWeekBefore = ReminderOffset(value: 1, unit: .weeks)
}

enum PaymentStatus: String, Codable, CaseIterable, Identifiable {
    case unpaid
    case paid

    var id: String { rawValue }
    var label: String { self == .paid ? "Paid" : "Unpaid" }
}

/// Kind tag used so a single Category can be filtered per feature area
/// while still being shared across Tasks and Expenses where useful.
enum CategoryScope: String, Codable, CaseIterable, Identifiable {
    case tasks
    case expenses
    case shared

    var id: String { rawValue }
}

/// Used by global search to tag result rows with their origin so the UI can route taps correctly.
enum SearchResultKind: String {
    case task, event, importantDate, expense, bill
}
