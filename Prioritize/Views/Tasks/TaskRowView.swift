import SwiftUI

struct TaskRowView: View {
    let task: TaskItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(task.category?.color ?? .gray)
                .frame(width: 10, height: 10)
                .padding(.top, 5)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                HStack(spacing: 8) {
                    if let dueDate = task.dueDate {
                        Label(dueDate.formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                            .foregroundStyle(task.isOverdue ? .red : .secondary)
                    }
                    let progress = task.subtaskProgress
                    if progress.total > 0 {
                        Label("\(progress.completed)/\(progress.total)", systemImage: "checklist")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.caption)
            }

            Spacer()

            PriorityBadge(priority: task.priority)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

struct PriorityBadge: View {
    let priority: Priority

    var body: some View {
        Text(priority.label)
            .font(.caption2.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(priority.color.opacity(0.2), in: Capsule())
            .foregroundStyle(priority.color)
    }
}

#Preview {
    List {
        TaskRowView(task: TaskItem(title: "Sample task", priority: .high, dueDate: .now))
    }
}
