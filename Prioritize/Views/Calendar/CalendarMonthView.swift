import SwiftUI
import SwiftData

struct CalendarMonthView: View {
    @Query private var tasks: [TaskItem]
    @Query private var events: [CalendarEvent]
    @Query private var importantDates: [ImportantDate]
    @Query private var bills: [Bill]

    @State private var displayedMonth = Date.now
    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var isPresentingNewEvent = false

    private let calendar = Calendar.current

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthHeader
                weekdayHeader
                monthGrid
                Divider()
                DayDetailListView(day: selectedDay, tasks: tasks, events: events, importantDates: importantDates, bills: bills)
            }
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isPresentingNewEvent = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $isPresentingNewEvent) {
                NavigationStack { EventEditView(event: nil, initialDate: selectedDay) }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button { changeMonth(by: -1) } label: { Image(systemName: "chevron.left") }
            Spacer()
            Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.headline)
            Spacer()
            Button { changeMonth(by: 1) } label: { Image(systemName: "chevron.right") }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var weekdayHeader: some View {
        HStack {
            ForEach(calendar.veryShortWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 4)
    }

    private var monthGrid: some View {
        let days = daysInGrid()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
            ForEach(days, id: \.self) { day in
                if calendar.isDate(day, equalTo: displayedMonth, toGranularity: .month) {
                    DayCell(
                        day: day,
                        isSelected: calendar.isDate(day, inSameDayAs: selectedDay),
                        isToday: calendar.isDateInToday(day),
                        hasItems: !DayAgendaBuilder.items(for: day, tasks: tasks, events: events, importantDates: importantDates, bills: bills).isEmpty
                    )
                    .onTapGesture { selectedDay = day }
                } else {
                    Color.clear.frame(height: 40)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
    }

    private func changeMonth(by delta: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: delta, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }

    private func daysInGrid() -> [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingEmpty = firstWeekday - calendar.firstWeekday
        guard let gridStart = calendar.date(byAdding: .day, value: -leadingEmpty, to: monthInterval.start) else { return [] }

        var days: [Date] = []
        var current = gridStart
        while days.count < 42 {
            days.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        return days
    }
}

private struct DayCell: View {
    let day: Date
    let isSelected: Bool
    let isToday: Bool
    let hasItems: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text("\(Calendar.current.component(.day, from: day))")
                .font(.callout)
                .frame(width: 32, height: 32)
                .background(isSelected ? Color.accentColor : .clear, in: Circle())
                .foregroundStyle(isSelected ? .white : (isToday ? Color.accentColor : .primary))
                .overlay {
                    if isToday && !isSelected {
                        Circle().stroke(Color.accentColor, lineWidth: 1)
                    }
                }

            Circle()
                .fill(hasItems ? Color.accentColor : .clear)
                .frame(width: 4, height: 4)
        }
        .frame(height: 40)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

#Preview {
    CalendarMonthView()
        .modelContainer(PreviewContainer.shared)
}
