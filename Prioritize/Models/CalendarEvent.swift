import SwiftData
import Foundation

@Model
final class CalendarEvent {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""
    var location: String = ""
    var startDate: Date = Date.now
    var endDate: Date = Date.now.addingTimeInterval(3600)
    var isAllDay: Bool = false
    var recurrence: RecurrenceRule = RecurrenceRule.none
    var reminders: [ReminderOffset] = []
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    var category: Category?

    init(
        title: String,
        notes: String = "",
        location: String = "",
        startDate: Date,
        endDate: Date,
        isAllDay: Bool = false,
        category: Category? = nil,
        recurrence: RecurrenceRule = .none,
        reminders: [ReminderOffset] = [.oneDayBefore]
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.location = location
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.category = category
        self.recurrence = recurrence
        self.reminders = reminders
        self.createdAt = .now
        self.updatedAt = .now
    }
}
