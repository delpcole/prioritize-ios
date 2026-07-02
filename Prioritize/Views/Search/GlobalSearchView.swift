import SwiftUI
import SwiftData

private enum SearchSelection: Identifiable {
    case task(TaskItem)
    case event(CalendarEvent)
    case importantDate(ImportantDate)
    case expense(Expense)
    case bill(Bill)

    var id: String {
        switch self {
        case .task(let item): "task-\(item.id)"
        case .event(let item): "event-\(item.id)"
        case .importantDate(let item): "important-\(item.id)"
        case .expense(let item): "expense-\(item.id)"
        case .bill(let item): "bill-\(item.id)"
        }
    }
}

struct GlobalSearchView: View {
    @Query private var tasks: [TaskItem]
    @Query private var events: [CalendarEvent]
    @Query private var importantDates: [ImportantDate]
    @Query private var expenses: [Expense]
    @Query private var bills: [Bill]

    @State private var searchText = ""
    @State private var selection: SearchSelection?

    var body: some View {
        NavigationStack {
            List {
                if !searchText.isEmpty {
                    resultSection(title: "Tasks", icon: "checkmark.circle") {
                        ForEach(matchingTasks) { task in
                            Button { selection = .task(task) } label: { TaskRowView(task: task) }
                        }
                    }
                    resultSection(title: "Events", icon: "calendar") {
                        ForEach(matchingEvents) { event in
                            Button { selection = .event(event) } label: {
                                searchRow(title: event.title, subtitle: event.startDate.formatted(date: .abbreviated, time: .shortened))
                            }
                        }
                    }
                    resultSection(title: "Important Dates", icon: "gift") {
                        ForEach(matchingImportantDates) { date in
                            Button { selection = .importantDate(date) } label: {
                                searchRow(title: date.title, subtitle: date.nextOccurrence().formatted(date: .abbreviated, time: .omitted))
                            }
                        }
                    }
                    resultSection(title: "Expenses", icon: "cart") {
                        ForEach(matchingExpenses) { expense in
                            Button { selection = .expense(expense) } label: {
                                searchRow(title: expense.notes.isEmpty ? (expense.category?.name ?? "Expense") : expense.notes, subtitle: expense.amount.formatted(.currency(code: "USD")))
                            }
                        }
                    }
                    resultSection(title: "Bills", icon: "dollarsign.circle") {
                        ForEach(matchingBills) { bill in
                            Button { selection = .bill(bill) } label: {
                                searchRow(title: bill.name, subtitle: bill.amount.formatted(.currency(code: "USD")))
                            }
                        }
                    }

                    if hasNoResults {
                        ContentUnavailableView.search(text: searchText)
                    }
                } else {
                    ContentUnavailableView("Search Everything", systemImage: "magnifyingglass", description: Text("Find tasks, events, important dates, expenses, and bills."))
                }
            }
            .navigationTitle("Search")
            .searchable(text: $searchText, prompt: "Search Prioritize")
        }
        .sheet(item: $selection) { selection in
            NavigationStack {
                switch selection {
                case .task(let task): TaskEditView(task: task)
                case .event(let event): EventEditView(event: event)
                case .importantDate(let date): ImportantDateEditView(importantDate: date)
                case .expense(let expense): ExpenseEditView(expense: expense)
                case .bill(let bill): BillEditView(bill: bill)
                }
            }
        }
    }

    @ViewBuilder
    private func resultSection<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        let rows = content()
        Section(title) {
            rows
        }
    }

    private func searchRow(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var matchingTasks: [TaskItem] {
        tasks.filter { !$0.isDeleted && ($0.title.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText)) }
    }
    private var matchingEvents: [CalendarEvent] {
        events.filter { !$0.isDeleted && ($0.title.localizedCaseInsensitiveContains(searchText) || $0.location.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText)) }
    }
    private var matchingImportantDates: [ImportantDate] {
        importantDates.filter { !$0.isDeleted && ($0.title.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText)) }
    }
    private var matchingExpenses: [Expense] {
        expenses.filter { !$0.isDeleted && ($0.notes.localizedCaseInsensitiveContains(searchText) || ($0.category?.name.localizedCaseInsensitiveContains(searchText) ?? false)) }
    }
    private var matchingBills: [Bill] {
        bills.filter { !$0.isDeleted && ($0.name.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText)) }
    }

    private var hasNoResults: Bool {
        matchingTasks.isEmpty && matchingEvents.isEmpty && matchingImportantDates.isEmpty && matchingExpenses.isEmpty && matchingBills.isEmpty
    }
}

#Preview {
    GlobalSearchView()
        .modelContainer(PreviewContainer.shared)
}
