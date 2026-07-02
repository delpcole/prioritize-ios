import SwiftUI
import SwiftData

struct ImportantDateEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    let importantDate: ImportantDate?

    @State private var title = ""
    @State private var notes = ""
    @State private var date = Date.now
    @State private var isYearlyRecurring = true
    @State private var category: Category?
    @State private var reminders: [ReminderOffset] = [.oneWeekBefore, .oneDayBefore]

    private var isNew: Bool { importantDate == nil }

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $title)
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Toggle("Repeats every year", isOn: $isYearlyRecurring)
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("Category") {
                Picker("Category", selection: $category) {
                    Text("None").tag(Category?.none)
                    ForEach(categories) { Text($0.name).tag(Category?.some($0)) }
                }
            }

            Section("Advance Reminders") {
                ForEach(reminders, id: \.self) { reminder in
                    Text(reminder.label)
                }
                .onDelete { reminders.remove(atOffsets: $0) }

                Menu("Add reminder") {
                    Button("Same day") { addReminder(ReminderOffset(value: 0, unit: .minutes)) }
                    Button("1 day before") { addReminder(.oneDayBefore) }
                    Button("1 week before") { addReminder(.oneWeekBefore) }
                    Button("2 weeks before") { addReminder(ReminderOffset(value: 2, unit: .weeks)) }
                    Button("1 month before") { addReminder(ReminderOffset(value: 30, unit: .days)) }
                }
            }

            if !isNew {
                Section {
                    Button("Delete", role: .destructive) { deleteDate() }
                }
            }
        }
        .navigationTitle(isNew ? "New Important Date" : "Edit Important Date")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear(perform: loadExistingValues)
    }

    private func addReminder(_ reminder: ReminderOffset) {
        guard !reminders.contains(reminder) else { return }
        reminders.append(reminder)
    }

    private func loadExistingValues() {
        guard let importantDate else { return }
        title = importantDate.title
        notes = importantDate.notes
        date = importantDate.date
        isYearlyRecurring = importantDate.isYearlyRecurring
        category = importantDate.category
        reminders = importantDate.reminders
    }

    private func save() {
        let target = importantDate ?? ImportantDate(title: title, date: date)
        target.title = title
        target.notes = notes
        target.date = date
        target.isYearlyRecurring = isYearlyRecurring
        target.category = category
        target.reminders = reminders
        target.updatedAt = .now

        if isNew { modelContext.insert(target) }
        try? modelContext.save()
        NotificationService.scheduleImportantDateReminders(target)
        dismiss()
    }

    private func deleteDate() {
        guard let importantDate else { return }
        modelContext.delete(importantDate)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack { ImportantDateEditView(importantDate: nil) }
        .modelContainer(PreviewContainer.shared)
}
