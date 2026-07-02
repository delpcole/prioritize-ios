import SwiftUI

struct DayAgendaItem: Identifiable {
    let id: String
    let kind: SearchResultKind
    let title: String
    let subtitle: String?
    let time: Date?
    let color: Color
    let isDone: Bool

    var iconName: String {
        switch kind {
        case .task: "checkmark.circle"
        case .event: "calendar"
        case .importantDate: "gift"
        case .bill: "dollarsign.circle"
        case .expense: "cart"
        }
    }
}

/// Builds the unified list of everything scheduled on a given day, pulling from all four
/// feature areas. Shared by the Calendar day-detail sheet and the Agenda tab.
enum DayAgendaBuilder {
    static func items(
        for day: Date,
        tasks: [TaskItem],
        events: [CalendarEvent],
        importantDates: [ImportantDate],
        bills: [Bill],
        calendar: Calendar = .current
    ) -> [DayAgendaItem] {
        var items: [DayAgendaItem] = []
        let dayStart = calendar.startOfDay(for: day)

        for task in tasks where !task.isDeleted {
            guard let dueDate = task.dueDate, calendar.isDate(dueDate, inSameDayAs: day) else { continue }
            items.append(DayAgendaItem(
                id: "task-\(task.id)", kind: .task, title: task.title,
                subtitle: task.category?.name, time: dueDate,
                color: task.category?.color ?? task.priority.color, isDone: task.isCompleted
            ))
        }

        for event in events where !event.isDeleted {
            let occurs = event.recurrence.isRecurring
                ? RecurrenceEngine.occursOn(day: day, start: event.startDate, rule: event.recurrence, calendar: calendar)
                : calendar.isDate(event.startDate, inSameDayAs: day)
            guard occurs else { continue }
            items.append(DayAgendaItem(
                id: "event-\(event.id)", kind: .event, title: event.title,
                subtitle: event.location.isEmpty ? nil : event.location,
                time: event.isAllDay ? nil : event.startDate,
                color: event.category?.color ?? .blue, isDone: false
            ))
        }

        for importantDate in importantDates where !importantDate.isDeleted {
            let occurrence = importantDate.nextOccurrence(after: dayStart, calendar: calendar)
            guard calendar.isDate(occurrence, inSameDayAs: day) else { continue }
            items.append(DayAgendaItem(
                id: "important-\(importantDate.id)", kind: .importantDate, title: importantDate.title,
                subtitle: importantDate.category?.name, time: nil,
                color: importantDate.category?.color ?? .pink, isDone: false
            ))
        }

        for bill in bills where !bill.isDeleted {
            guard calendar.isDate(bill.dueDate, inSameDayAs: day) else { continue }
            items.append(DayAgendaItem(
                id: "bill-\(bill.id)", kind: .bill, title: bill.name,
                subtitle: bill.amount.formatted(.currency(code: "USD")), time: nil,
                color: bill.category?.color ?? .orange, isDone: bill.status == .paid
            ))
        }

        return items.sorted { lhs, rhs in
            switch (lhs.time, rhs.time) {
            case (.some(let l), .some(let r)): l < r
            case (.some, .none): true
            case (.none, .some): false
            case (.none, .none): lhs.title < rhs.title
            }
        }
    }
}
