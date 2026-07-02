import SwiftUI
import SwiftData

struct BillsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Bill.dueDate) private var bills: [Bill]
    @State private var editingBill: Bill?

    private var unpaid: [Bill] { bills.filter { !$0.isDeleted && $0.status == .unpaid } }
    private var paid: [Bill] { bills.filter { !$0.isDeleted && $0.status == .paid } }

    var body: some View {
        Group {
            if bills.isEmpty {
                ContentUnavailableView {
                    Label("No Bills", systemImage: "dollarsign.circle")
                } description: {
                    Text("Add rent, subscriptions, or utilities to track upcoming payments.")
                }
            } else {
                List {
                    if !unpaid.isEmpty {
                        Section("Upcoming") {
                            ForEach(unpaid) { bill in
                                BillRow(bill: bill, onTap: { editingBill = bill }, onMarkPaid: { markPaid(bill) })
                            }
                        }
                    }
                    if !paid.isEmpty {
                        Section("Paid") {
                            ForEach(paid) { bill in
                                BillRow(bill: bill, onTap: { editingBill = bill }, onMarkPaid: nil)
                            }
                        }
                    }
                }
            }
        }
        .sheet(item: $editingBill) { bill in
            NavigationStack { BillEditView(bill: bill) }
        }
    }

    private func markPaid(_ bill: Bill) {
        bill.markPaid()
        try? modelContext.save()
        NotificationService.scheduleBillReminder(bill)
    }
}

private struct BillRow: View {
    let bill: Bill
    let onTap: () -> Void
    let onMarkPaid: (() -> Void)?

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Circle()
                    .fill(bill.category?.color ?? .orange)
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(bill.name).foregroundStyle(.primary)
                    Text("Due \(bill.dueDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(bill.isOverdue ? .red : .secondary)
                }

                Spacer()

                Text(bill.amount.formatted(.currency(code: "USD")))
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.primary)

                if let onMarkPaid {
                    Button(action: onMarkPaid) {
                        Image(systemName: "checkmark.circle")
                    }
                    .buttonStyle(.borderless)
                    .tint(.green)
                }
            }
        }
    }
}

#Preview {
    BillsListView()
        .modelContainer(PreviewContainer.shared)
}
