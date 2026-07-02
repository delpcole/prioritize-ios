import SwiftData
import Foundation

@Model
final class TaskItem {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""
    var priority: Priority = Priority.medium
    var dueDate: Date?
    var reminder: ReminderOffset?
    var isCompleted: Bool = false
    var completedAt: Date?
    var recurrence: RecurrenceRule = RecurrenceRule.none
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    var category: Category?

    @Relationship(deleteRule: .cascade, inverse: \SubtaskItem.parentTask)
    var subtasks: [SubtaskItem]? = []

    init(
        title: String,
        notes: String = "",
        priority: Priority = .medium,
        dueDate: Date? = nil,
        reminder: ReminderOffset? = nil,
        category: Category? = nil,
        recurrence: RecurrenceRule = .none
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.priority = priority
        self.dueDate = dueDate
        self.reminder = reminder
        self.category = category
        self.recurrence = recurrence
        self.createdAt = .now
        self.updatedAt = .now
    }

    var subtaskProgress: (completed: Int, total: Int) {
        let items = subtasks ?? []
        return (items.filter(\.isCompleted).count, items.count)
    }

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < .now
    }
}

@Model
final class SubtaskItem {
    var id: UUID = UUID()
    var title: String = ""
    var isCompleted: Bool = false
    var sortOrder: Int = 0

    var parentTask: TaskItem?

    init(title: String, sortOrder: Int = 0) {
        self.id = UUID()
        self.title = title
        self.sortOrder = sortOrder
    }
}
