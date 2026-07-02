import SwiftUI
import SwiftData

struct ImportantDatesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var importantDates: [ImportantDate]
    @State private var isPresentingNew = false

    private var sorted: [ImportantDate] {
        importantDates
            .filter { !$0.isDeleted }
            .sorted { $0.nextOccurrence() < $1.nextOccurrence() }
    }

    var body: some View {
        Group {
            if sorted.isEmpty {
                ContentUnavailableView {
                    Label("No Important Dates", systemImage: "gift")
                } description: {
                    Text("Track birthdays, anniversaries, renewals, and appointments here.")
                } actions: {
                    Button("Add Important Date") { isPresentingNew = true }
                }
            } else {
                List {
                    ForEach(sorted) { date in
                        NavigationLink(value: date) {
                            ImportantDateRow(date: date)
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
        }
        .navigationTitle("Important Dates")
        .navigationDestination(for: ImportantDate.self) { date in
            ImportantDateEditView(importantDate: date)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { isPresentingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $isPresentingNew) {
            NavigationStack { ImportantDateEditView(importantDate: nil) }
        }
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sorted[index])
        }
        try? modelContext.save()
    }
}

private struct ImportantDateRow: View {
    let date: ImportantDate

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(date.category?.color ?? .pink)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(date.title)
                if date.isYearlyRecurring {
                    Text("Repeats yearly \u{2022} \(date.nextOccurrence().formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text(date.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            let daysAway = Calendar.current.dateComponents([.day], from: .now, to: date.nextOccurrence()).day ?? 0
            if daysAway >= 0 {
                Text(daysAway == 0 ? "Today" : "\(daysAway)d")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    NavigationStack { ImportantDatesListView() }
        .modelContainer(PreviewContainer.shared)
}
