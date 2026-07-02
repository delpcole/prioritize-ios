import SwiftUI
import SwiftData

struct AgendaView: View {
    @Query private var tasks: [TaskItem]
    @Query private var events: [CalendarEvent]
    @Query private var importantDates: [ImportantDate]
    @Query private var bills: [Bill]

    private let calendar = Calendar.current
    private let daysAhead = 6

    private var upcomingDays: [Date] {
        (0...daysAhead).compactMap { calendar.date(byAdding: .day, value: $0, to: calendar.startOfDay(for: .now)) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(upcomingDays, id: \.self) { day in
                    let items = DayAgendaBuilder.items(for: day, tasks: tasks, events: events, importantDates: importantDates, bills: bills)
                    if !items.isEmpty {
                        Section(sectionTitle(for: day)) {
                            ForEach(items) { item in
                                DayAgendaRow(item: item)
                            }
                        }
                    }
                }

                if upcomingDays.allSatisfy({ DayAgendaBuilder.items(for: $0, tasks: tasks, events: events, importantDates: importantDates, bills: bills).isEmpty }) {
                    ContentUnavailableView(
                        "You're all caught up",
                        systemImage: "checkmark.circle",
                        description: Text("Nothing scheduled for the next \(daysAhead + 1) days.")
                    )
                    .listRowSeparator(.hidden)
                }
            }
            .navigationTitle("Agenda")
        }
    }

    private func sectionTitle(for day: Date) -> String {
        if calendar.isDateInToday(day) { return "Today" }
        if calendar.isDateInTomorrow(day) { return "Tomorrow" }
        return day.formatted(.dateTime.weekday(.wide).month().day())
    }
}

#Preview {
    AgendaView()
        .modelContainer(PreviewContainer.shared)
}
