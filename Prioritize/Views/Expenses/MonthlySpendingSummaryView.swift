import SwiftUI
import SwiftData
import Charts

private struct CategorySpend: Identifiable {
    let id: String
    let categoryName: String
    let color: Color
    let total: Decimal
}

struct MonthlySpendingSummaryView: View {
    @Query private var expenses: [Expense]
    @State private var monthOffset = 0

    private var calendar: Calendar { .current }

    private var displayedMonth: Date {
        calendar.date(byAdding: .month, value: monthOffset, to: .now) ?? .now
    }

    private var monthExpenses: [Expense] {
        expenses.filter { !$0.isDeleted && calendar.isDate($0.date, equalTo: displayedMonth, toGranularity: .month) }
    }

    private var totalsByCategory: [CategorySpend] {
        Dictionary(grouping: monthExpenses) { $0.category?.name ?? "Uncategorized" }
            .map { name, items in
                CategorySpend(
                    id: name,
                    categoryName: name,
                    color: items.first?.category?.color ?? .gray,
                    total: items.reduce(Decimal(0)) { $0 + $1.amount }
                )
            }
            .sorted { $0.total > $1.total }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal(0)) { $0 + $1.amount }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Button { monthOffset -= 1 } label: { Image(systemName: "chevron.left") }
                    Spacer()
                    Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.headline)
                    Spacer()
                    Button { monthOffset += 1 } label: { Image(systemName: "chevron.right") }
                        .disabled(monthOffset >= 0)
                }
                .padding(.horizontal)

                Text(monthTotal.formatted(.currency(code: "USD")))
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                if totalsByCategory.isEmpty {
                    ContentUnavailableView("No Spending", systemImage: "chart.bar", description: Text("No expenses logged this month."))
                        .padding(.top, 24)
                } else {
                    Chart(totalsByCategory) { item in
                        BarMark(
                            x: .value("Amount", NSDecimalNumber(decimal: item.total).doubleValue),
                            y: .value("Category", item.categoryName)
                        )
                        .foregroundStyle(item.color)
                    }
                    .frame(height: CGFloat(totalsByCategory.count) * 44 + 20)
                    .padding(.horizontal)

                    VStack(spacing: 0) {
                        ForEach(totalsByCategory) { item in
                            HStack {
                                Circle().fill(item.color).frame(width: 8, height: 8)
                                Text(item.categoryName)
                                Spacer()
                                Text(item.total.formatted(.currency(code: "USD")))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    MonthlySpendingSummaryView()
        .modelContainer(PreviewContainer.shared)
}
