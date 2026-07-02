import SwiftUI
import SwiftData

private enum TaskSort: String, CaseIterable, Identifiable {
    case dueDate = "Due Date"
    case priority = "Priority"
    case created = "Date Created"
    var id: String { rawValue }
}

private enum TaskCompletionFilter: String, CaseIterable, Identifiable {
    case active = "Active"
    case all = "All"
    case completed = "Completed"
    var id: String { rawValue }
}

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TaskItem.dueDate) private var allTasks: [TaskItem]
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    @State private var completionFilter: TaskCompletionFilter = .active
    @State private var sort: TaskSort = .dueDate
    @State private var selectedCategory: Category?
    @State private var isPresentingNewTask = false

    var body: some View {
        NavigationStack {
            Group {
                if filteredTasks.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(filteredTasks) { task in
                            NavigationLink(value: task) {
                                TaskRowView(task: task)
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    toggleCompletion(task)
                                } label: {
                                    Label("Complete", systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
                                }
                                .tint(.green)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    delete(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Tasks")
            .navigationDestination(for: TaskItem.self) { task in
                TaskEditView(task: task)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Sort", selection: $sort) {
                            ForEach(TaskSort.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Show", selection: $completionFilter) {
                            ForEach(TaskCompletionFilter.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Category", selection: $selectedCategory) {
                            Text("All Categories").tag(Category?.none)
                            ForEach(categories) { category in
                                Text(category.name).tag(Category?.some(category))
                            }
                        }
                    } label: {
                        Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingNewTask = true
                    } label: {
                        Label("Add Task", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingNewTask) {
                NavigationStack {
                    TaskEditView(task: nil)
                }
            }
        }
    }

    private var filteredTasks: [TaskItem] {
        var tasks = allTasks.filter { !$0.isDeleted }

        switch completionFilter {
        case .active: tasks = tasks.filter { !$0.isCompleted }
        case .completed: tasks = tasks.filter(\.isCompleted)
        case .all: break
        }

        if let selectedCategory {
            tasks = tasks.filter { $0.category?.id == selectedCategory.id }
        }

        switch sort {
        case .dueDate:
            tasks.sort { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
        case .priority:
            tasks.sort { $0.priority > $1.priority }
        case .created:
            tasks.sort { $0.createdAt > $1.createdAt }
        }
        return tasks
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Tasks", systemImage: "checkmark.circle")
        } description: {
            Text(completionFilter == .completed ? "Nothing completed yet." : "Add a task to get started.")
        } actions: {
            if completionFilter != .completed {
                Button("Add Task") { isPresentingNewTask = true }
            }
        }
    }

    private func toggleCompletion(_ task: TaskItem) {
        let completing = !task.isCompleted
        if completing, task.recurrence.isRecurring, let dueDate = task.dueDate {
            // Recurring tasks roll forward instead of staying completed, mirroring Bill.markPaid.
            task.dueDate = RecurrenceEngine.nextDate(after: dueDate, frequency: task.recurrence.frequency)
            task.isCompleted = false
            task.completedAt = nil
        } else {
            task.isCompleted = completing
            task.completedAt = completing ? .now : nil
        }
        task.updatedAt = .now
        NotificationService.scheduleTaskReminder(task)
        try? modelContext.save()
    }

    private func delete(_ task: TaskItem) {
        modelContext.delete(task)
        try? modelContext.save()
    }
}

#Preview {
    TaskListView()
        .modelContainer(PreviewContainer.shared)
}
