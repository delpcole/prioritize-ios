import SwiftData
import Foundation

/// In-memory SwiftData stack + sample data shared by SwiftUI previews.
@MainActor
enum PreviewContainer {
    static let shared: ModelContainer = {
        let schema = Schema([
            UserProfile.self, Category.self, TaskItem.self, SubtaskItem.self,
            CalendarEvent.self, ImportantDate.self, Expense.self, Bill.self, PaymentRecord.self,
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        seed(container.mainContext)
        return container
    }()

    private static func seed(_ context: ModelContext) {
        let work = Category(name: "Work", colorHex: "#4A90D9", iconName: "briefcase.fill")
        let personal = Category(name: "Personal", colorHex: "#7C5CBF", iconName: "person.fill")
        let health = Category(name: "Health", colorHex: "#E0574C", iconName: "heart.fill")
        [work, personal, health].forEach { context.insert($0) }

        let task1 = TaskItem(title: "Finish quarterly report", priority: .high, dueDate: .now.addingTimeInterval(86400), category: work)
        let task2 = TaskItem(title: "Book dentist appointment", priority: .medium, dueDate: .now.addingTimeInterval(3 * 86400), category: health)
        let task3 = TaskItem(title: "Buy groceries", priority: .low, category: personal)
        [task1, task2, task3].forEach { context.insert($0) }

        let event = CalendarEvent(
            title: "Team standup",
            location: "Zoom",
            startDate: .now.addingTimeInterval(3600),
            endDate: .now.addingTimeInterval(5400),
            category: work
        )
        context.insert(event)

        let birthday = ImportantDate(title: "Mom's Birthday", date: .now.addingTimeInterval(10 * 86400), category: personal)
        context.insert(birthday)

        let bill = Bill(name: "Rent", amount: 1800, dueDate: .now.addingTimeInterval(5 * 86400), recurrence: .monthly)
        context.insert(bill)

        let expense = Expense(amount: 42.50, date: .now, notes: "Groceries", category: personal)
        context.insert(expense)

        try? context.save()
    }
}
