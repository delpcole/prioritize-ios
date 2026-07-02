import SwiftUI
import SwiftData

struct BillEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    let bill: Bill?

    @State private var name = ""
    @State private var amountText = ""
    @State private var dueDate = Date.now
    @State private var recurrence: RecurrenceFrequency = .monthly
    @State private var category: Category?
    @State private var notes = ""

    private var isNew: Bool { bill == nil }

    var body: some View {
        Form {
            Section("Bill") {
                TextField("Name (e.g. Rent, Netflix)", text: $name)
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                Picker("Repeats", selection: $recurrence) {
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

            Section("Notes") {
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(2...4)
            }

            if let bill, let history = bill.paymentHistory, !history.isEmpty {
                Section("Payment History") {
                    ForEach(history.sorted { $0.datePaid > $1.datePaid }) { record in
                        HStack {
                            Text(record.datePaid.formatted(date: .abbreviated, time: .omitted))
                            Spacer()
                            Text(record.amountPaid.formatted(.currency(code: "USD")))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !isNew {
                Section {
                    Button("Delete Bill", role: .destructive) { deleteBill() }
                }
            }
        }
        .navigationTitle(isNew ? "New Bill" : "Edit Bill")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }.disabled(!canSave)
            }
        }
        .onAppear(perform: loadExistingValues)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && Decimal(string: amountText) != nil
    }

    private func loadExistingValues() {
        guard let bill else { return }
        name = bill.name
        amountText = "\(bill.amount)"
        dueDate = bill.dueDate
        recurrence = bill.recurrence
        category = bill.category
        notes = bill.notes
    }

    private func save() {
        guard let amount = Decimal(string: amountText) else { return }
        let target = bill ?? Bill(name: name, amount: amount, dueDate: dueDate)
        target.name = name
        target.amount = amount
        target.dueDate = dueDate
        target.recurrence = recurrence
        target.category = category
        target.notes = notes
        target.updatedAt = .now

        if isNew { modelContext.insert(target) }
        try? modelContext.save()
        NotificationService.scheduleBillReminder(target)
        dismiss()
    }

    private func deleteBill() {
        guard let bill else { return }
        modelContext.delete(bill)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack { BillEditView(bill: nil) }
        .modelContainer(PreviewContainer.shared)
}
