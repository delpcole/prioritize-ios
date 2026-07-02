import SwiftUI
import SwiftData

struct EventEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    let event: CalendarEvent?
    var initialDate: Date = .now

    @State private var title = ""
    @State private var notes = ""
    @State private var location = ""
    @State private var category: Category?
    @State private var isAllDay = false
    @State private var startDate = Date.now
    @State private var endDate = Date.now.addingTimeInterval(3600)
    @State private var recurrenceFrequency: RecurrenceFrequency = .none
    @State private var reminders: [ReminderOffset] = [.oneDayBefore]

    private var isNew: Bool { event == nil }

    var body: some View {
        Form {
            Section("Event") {
                TextField("Title", text: $title)
                TextField("Location", text: $location)
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("When") {
                Toggle("All day", isOn: $isAllDay)
                DatePicker("Starts", selection: $startDate, displayedComponents: isAllDay ? [.date] : [.date, .hourAndMinute])
                DatePicker("Ends", selection: $endDate, in: startDate..., displayedComponents: isAllDay ? [.date] : [.date, .hourAndMinute])
                Picker("Repeat", selection: $recurrenceFrequency) {
                    ForEach(RecurrenceFrequency.allCases.filter { $0 != .custom }) {
                        Text($0.label).tag($0)
                    }
                }
            }

            Section("Category") {
                Picker("Category", selection: $category) {
                    Text("None").tag(Category?.none)
                    ForEach(categories) { Text($0.name).tag(Category?.some($0)) }
                }
            }

            Section("Reminders") {
                ForEach(reminders, id: \.self) { reminder in
                    Text(reminder.label)
                }
                .onDelete { reminders.remove(atOffsets: $0) }

                Menu("Add reminder") {
                    Button("At time of event") { addReminder(ReminderOffset(value: 0, unit: .minutes)) }
                    Button("1 hour before") { addReminder(ReminderOffset(value: 1, unit: .hours)) }
                    Button("1 day before") { addReminder(.oneDayBefore) }
                    Button("1 week before") { addReminder(.oneWeekBefore) }
                }
            }

            if !isNew {
                Section {
                    Button("Delete Event", role: .destructive) { deleteEvent() }
                }
            }
        }
        .navigationTitle(isNew ? "New Event" : "Edit Event")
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
        if let event {
            title = event.title
            notes = event.notes
            location = event.location
            category = event.category
            isAllDay = event.isAllDay
            startDate = event.startDate
            endDate = event.endDate
            recurrenceFrequency = event.recurrence.frequency
            reminders = event.reminders
        } else {
            startDate = initialDate
            endDate = initialDate.addingTimeInterval(3600)
        }
    }

    private func save() {
        let target = event ?? CalendarEvent(title: title, startDate: startDate, endDate: endDate)
        target.title = title
        target.notes = notes
        target.location = location
        target.category = category
        target.isAllDay = isAllDay
        target.startDate = startDate
        target.endDate = max(endDate, startDate)
        target.recurrence = RecurrenceRule(frequency: recurrenceFrequency)
        target.reminders = reminders
        target.updatedAt = .now

        if isNew { modelContext.insert(target) }
        try? modelContext.save()
        NotificationService.scheduleEventReminders(target)
        dismiss()
    }

    private func deleteEvent() {
        guard let event else { return }
        modelContext.delete(event)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack { EventEditView(event: nil) }
        .modelContainer(PreviewContainer.shared)
}
