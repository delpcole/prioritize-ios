import SwiftUI

struct DayDetailListView: View {
    let day: Date
    let tasks: [TaskItem]
    let events: [CalendarEvent]
    let importantDates: [ImportantDate]
    let bills: [Bill]

    private var items: [DayAgendaItem] {
        DayAgendaBuilder.items(for: day, tasks: tasks, events: events, importantDates: importantDates, bills: bills)
    }

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView(
                    "Nothing scheduled",
                    systemImage: "calendar.badge.checkmark",
                    description: Text(day.formatted(date: .complete, time: .omitted))
                )
                .padding(.top, 24)
            } else {
                List {
                    Section(day.formatted(date: .complete, time: .omitted)) {
                        ForEach(items) { item in
                            DayAgendaRow(item: item)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

struct DayAgendaRow: View {
    let item: DayAgendaItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.iconName)
                .foregroundStyle(item.color)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? .secondary : .primary)
                if let subtitle = item.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let time = item.time {
                Text(time.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DayDetailListView(day: .now, tasks: [], events: [], importantDates: [], bills: [])
}
