import SwiftUI
import SwiftData

struct TaskEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    let task: TaskItem?

    @State private var title = ""
    @State private var notes = ""
    @State private var priority: Priority = .medium
    @State private var category: Category?
    @State private var hasDueDate = false
    @State private var dueDate = Date.now.addingTimeInterval(3600)
    @State private var hasReminder = false
    @State private var reminder: ReminderOffset = .oneDayBefore
    @State private var recurrenceFrequency: RecurrenceFrequency = .none
    @State private var subtaskTitles: [String] = []
    @State private var newSubtaskTitle = ""

    private var isNew: Bool { task == nil }

    var body: some View {
        Form {
            Section("Task") {
                TextField("Title", text: $title)
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("Details") {
                Picker("Priority", selection: $priority) {
                    ForEach(Priority.allCases) { Text($0.label).tag($0) }
                }
                Picker("Category", selection: $category) {
                    Text("None").tag(Category?.none)
                    ForEach(categories) { Text($0.name).tag(Category?.some($0)) }
                }
            }

            Section("Due Date") {
                Toggle("Has due date", isOn: $hasDueDate.animation())
                if hasDueDate {
                    DatePicker("Due", selection: $dueDate)
                    Toggle("Remind me", isOn: $hasReminder.animation())
                    if hasReminder {
                        Picker("Reminder", selection: $reminder) {
                            Text("At time of due date").tag(ReminderOffset(value: 0, unit: .minutes))
                            Text("1 hour before").tag(ReminderOffset(value: 1, unit: .hours))
                            Text("1 day before").tag(ReminderOffset.oneDayBefore)
                            Text("1 week before").tag(ReminderOffset.oneWeekBefore)
                        }
                    }
                    Picker("Repeat", selection: $recurrenceFrequency) {
                        ForEach(RecurrenceFrequency.allCases.filter { $0 != .custom }) {
                            Text($0.label).tag($0)
                        }
                    }
                }
            }

            Section("Subtasks") {
                ForEach(Array(subtaskTitles.enumerated()), id: \.offset) { index, title in
                    Text(title)
                }
                .onDelete { subtaskTitles.remove(atOffsets: $0) }

                HStack {
                    TextField("Add subtask", text: $newSubtaskTitle)
                    Button("Add") {
                        guard !newSubtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        subtaskTitles.append(newSubtaskTitle)
                        newSubtaskTitle = ""
                    }
                    .disabled(newSubtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            if !isNew {
                Section {
                    Button("Delete Task", role: .destructive) {
                        deleteTask()
                    }
                }
            }
        }
        .navigationTitle(isNew ? "New Task" : "Edit Task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear(perform: loadExistingValues)
    }

    private func loadExistingValues() {
        guard let task else { return }
        title = task.title
        notes = task.notes
        priority = task.priority
        category = task.category
        if let due = task.dueDate {
            hasDueDate = true
            dueDate = due
        }
        if let reminder = task.reminder {
            hasReminder = true
            self.reminder = reminder
        }
        recurrenceFrequency = task.recurrence.frequency
        subtaskTitles = (task.subtasks ?? []).sorted { $0.sortOrder < $1.sortOrder }.map(\.title)
    }

    private func save() {
        let target = task ?? TaskItem(title: title)
        target.title = title
        target.notes = notes
        target.priority = priority
        target.category = category
        target.dueDate = hasDueDate ? dueDate : nil
        target.reminder = (hasDueDate && hasReminder) ? reminder : nil
        target.recurrence = RecurrenceRule(frequency: hasDueDate ? recurrenceFrequency : .none)
        target.updatedAt = .now

        if isNew {
            modelContext.insert(target)
        }

        syncSubtasks(on: target)
        try? modelContext.save()
        NotificationService.scheduleTaskReminder(target)
        dismiss()
    }

    private func syncSubtasks(on target: TaskItem) {
        for existing in target.subtasks ?? [] {
            modelContext.delete(existing)
        }
        target.subtasks = subtaskTitles.enumerated().map { index, title in
            let subtask = SubtaskItem(title: title, sortOrder: index)
            subtask.parentTask = target
            return subtask
        }
    }

    private func deleteTask() {
        guard let task else { return }
        modelContext.delete(task)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        TaskEditView(task: nil)
    }
    .modelContainer(PreviewContainer.shared)
}
