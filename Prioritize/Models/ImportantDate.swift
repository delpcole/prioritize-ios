import SwiftData
import Foundation

@Model
final class ImportantDate {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""
    var date: Date = Date.now
    var isYearlyRecurring: Bool = true
    var reminders: [ReminderOffset] = [.oneWeekBefore, .oneDayBefore]
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    var category: Category?

    init(
        title: String,
        notes: String = "",
        date: Date,
        isYearlyRecurring: Bool = true,
        reminders: [ReminderOffset] = [.oneWeekBefore, .oneDayBefore],
        category: Category? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.date = date
        self.isYearlyRecurring = isYearlyRecurring
        self.reminders = reminders
        self.category = category
        self.createdAt = .now
        self.updatedAt = .now
    }

    /// The next occurrence of this date on or after `referenceDate`, accounting for yearly recurrence.
    func nextOccurrence(after referenceDate: Date = .now, calendar: Calendar = .current) -> Date {
        guard isYearlyRecurring else { return date }

        var components = calendar.dateComponents([.month, .day], from: date)
        let currentYear = calendar.component(.year, from: referenceDate)
        components.year = currentYear

        let candidate = calendar.date(from: components) ?? date
        if candidate >= calendar.startOfDay(for: referenceDate) {
            return candidate
        }
        components.year = currentYear + 1
        return calendar.date(from: components) ?? date
    }
}
