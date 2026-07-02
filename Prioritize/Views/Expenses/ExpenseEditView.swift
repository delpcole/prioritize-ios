import SwiftUI
import SwiftData
import PhotosUI

struct ExpenseEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.sortOrder) private var categories: [Category]

    let expense: Expense?

    @State private var amountText = ""
    @State private var date = Date.now
    @State private var notes = ""
    @State private var category: Category?
    @State private var receiptPhotoData: Data?
    @State private var photoPickerItem: PhotosPickerItem?

    private var isNew: Bool { expense == nil }

    var body: some View {
        Form {
            Section("Expense") {
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Picker("Category", selection: $category) {
                    Text("None").tag(Category?.none)
                    ForEach(categories) { Text($0.name).tag(Category?.some($0)) }
                }
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(2...4)
            }

            Section("Receipt") {
                if let receiptPhotoData, let uiImage = UIImage(data: receiptPhotoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Button("Remove Photo", role: .destructive) { self.receiptPhotoData = nil }
                } else {
                    PhotosPicker("Add Receipt Photo", selection: $photoPickerItem, matching: .images)
                }
            }

            if !isNew {
                Section {
                    Button("Delete Expense", role: .destructive) { deleteExpense() }
                }
            }
        }
        .navigationTitle(isNew ? "New Expense" : "Edit Expense")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }.disabled(Decimal(string: amountText) == nil)
            }
        }
        .onAppear(perform: loadExistingValues)
        .onChange(of: photoPickerItem) { _, newValue in
            Task {
                receiptPhotoData = try? await newValue?.loadTransferable(type: Data.self)
            }
        }
    }

    private func loadExistingValues() {
        guard let expense else { return }
        amountText = "\(expense.amount)"
        date = expense.date
        notes = expense.notes
        category = expense.category
        receiptPhotoData = expense.receiptPhoto
    }

    private func save() {
        guard let amount = Decimal(string: amountText) else { return }
        let target = expense ?? Expense(amount: amount, date: date)
        target.amount = amount
        target.date = date
        target.notes = notes
        target.category = category
        target.receiptPhoto = receiptPhotoData
        target.updatedAt = .now

        if isNew { modelContext.insert(target) }
        try? modelContext.save()
        dismiss()
    }

    private func deleteExpense() {
        guard let expense else { return }
        modelContext.delete(expense)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack { ExpenseEditView(expense: nil) }
        .modelContainer(PreviewContainer.shared)
}
