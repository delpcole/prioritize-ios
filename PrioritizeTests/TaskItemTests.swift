import Testing
import Foundation
import SwiftData
@testable import Prioritize

@MainActor
struct TaskItemTests {
    private func makeContext() throws -> ModelContext {
        let schema = Schema([TaskItem.self, SubtaskItem.self, Category.self])
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return container.mainContext
    }

    @Test func subtaskProgressCountsCompletedItems() throws {
        let context = try makeContext()
        let task = TaskItem(title: "Plan trip")
        context.insert(task)

        let done = SubtaskItem(title: "Book flights")
        done.isCompleted = true
        done.parentTask = task
        let pending = SubtaskItem(title: "Pack bags")
        pending.parentTask = task
        task.subtasks = [done, pending]

        let progress = task.subtaskProgress
        #expect(progress.completed == 1)
        #expect(progress.total == 2)
    }

    @Test func isOverdueTrueOnlyForPastIncompleteTasks() {
        let overdue = TaskItem(title: "Late", dueDate: .now.addingTimeInterval(-3600))
        #expect(overdue.isOverdue)

        overdue.isCompleted = true
        #expect(!overdue.isOverdue)

        let upcoming = TaskItem(title: "Soon", dueDate: .now.addingTimeInterval(3600))
        #expect(!upcoming.isOverdue)

        let noDueDate = TaskItem(title: "Someday")
        #expect(!noDueDate.isOverdue)
    }
}
