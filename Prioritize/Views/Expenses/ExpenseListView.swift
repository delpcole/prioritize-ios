import SwiftUI
import SwiftData

struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var editingExpense: Expense?

    private var active: [Expense] { expenses.filter { !$0.isDeleted } }

    var body: some View {
        Group {
            if active.isEmpty {
                ContentUnavailableView {
                    Label("No Expenses", systemImage: "cart")
                } description: {
                    Text("Log a purchase to start tracking your spending.")
                }
            } else {
                List {
                    ForEach(active) { expense in
                        Button {
                            editingExpense = expense
                        } label: {
                            ExpenseRow(expense: expense)
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
        }
        .sheet(item: $editingExpense) { expense in
            NavigationStack { ExpenseEditView(expense: expense) }
        }
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(active[index])
        }
        try? modelContext.save()
    }
}

private struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(expense.category?.color ?? .gray)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.category?.name ?? "Uncategorized")
                    .foregroundStyle(.primary)
                if !expense.notes.isEmpty {
                    Text(expense.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(expense.amount.formatted(.currency(code: "USD")))
                    .font(.callout.monospacedDigit())
                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    ExpenseListView()
        .modelContainer(PreviewContainer.shared)
}
