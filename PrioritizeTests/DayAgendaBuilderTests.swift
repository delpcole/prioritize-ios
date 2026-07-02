import Testing
import Foundation
@testable import Prioritize

struct DayAgendaBuilderTests {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test func includesTaskOnlyOnItsDueDate() {
        let onDay = TaskItem(title: "Due today", dueDate: date(2026, 5, 1, hour: 9))
        let otherDay = TaskItem(title: "Due tomorrow", dueDate: date(2026, 5, 2))

        let items = DayAgendaBuilder.items(
            for: date(2026, 5, 1), tasks: [onDay, otherDay], events: [], importantDates: [], bills: [],
            calendar: calendar
        )

        #expect(items.count == 1)
        #expect(items.first?.title == "Due today")
    }

    @Test func expandsRecurringEventOntoMatchingWeekday() {
        let event = CalendarEvent(
            title: "Standup",
            startDate: date(2026, 5, 1, hour: 9),
            endDate: date(2026, 5, 1, hour: 10),
            recurrence: RecurrenceRule(frequency: .weekly)
        )

        let items = DayAgendaBuilder.items(
            for: date(2026, 5, 15), tasks: [], events: [event], importantDates: [], bills: [],
            calendar: calendar
        )

        #expect(items.count == 1)
        #expect(items.first?.kind == .event)
    }

    @Test func combinesMultipleFeatureAreasOnSameDay() {
        let day = date(2026, 5, 1)
        let task = TaskItem(title: "Task", dueDate: day)
        let bill = Bill(name: "Bill", amount: 20, dueDate: day)
        let importantDate = ImportantDate(title: "Anniversary", date: day, isYearlyRecurring: false)

        let items = DayAgendaBuilder.items(
            for: day, tasks: [task], events: [], importantDates: [importantDate], bills: [bill],
            calendar: calendar
        )

        #expect(items.count == 3)
        #expect(Set(items.map(\.kind)) == [.task, .bill, .importantDate])
    }

    @Test func excludesSoftDeletedItems() {
        let task = TaskItem(title: "Deleted", dueDate: date(2026, 5, 1))
        task.isDeleted = true

        let items = DayAgendaBuilder.items(
            for: date(2026, 5, 1), tasks: [task], events: [], importantDates: [], bills: [],
            calendar: calendar
        )

        #expect(items.isEmpty)
    }
}
