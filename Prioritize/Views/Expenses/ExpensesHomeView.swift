import SwiftUI
import SwiftData

private enum ExpensesSegment: String, CaseIterable, Identifiable {
    case bills = "Bills"
    case expenses = "Expenses"
    case summary = "Summary"
    var id: String { rawValue }
}

struct ExpensesHomeView: View {
    @State private var segment: ExpensesSegment = .bills
    @State private var isPresentingNewBill = false
    @State private var isPresentingNewExpense = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("View", selection: $segment) {
                    ForEach(ExpensesSegment.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding()

                switch segment {
                case .bills: BillsListView()
                case .expenses: ExpenseListView()
                case .summary: MonthlySpendingSummaryView()
                }
            }
            .navigationTitle("Bills & Expenses")
            .toolbar {
                if segment != .summary {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            if segment == .bills { isPresentingNewBill = true } else { isPresentingNewExpense = true }
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $isPresentingNewBill) {
                NavigationStack { BillEditView(bill: nil) }
            }
            .sheet(isPresented: $isPresentingNewExpense) {
                NavigationStack { ExpenseEditView(expense: nil) }
            }
        }
    }
}

#Preview {
    ExpensesHomeView()
        .modelContainer(PreviewContainer.shared)
}
