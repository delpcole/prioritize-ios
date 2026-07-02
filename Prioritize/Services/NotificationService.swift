import UserNotifications
import Foundation

/// Schedules local notifications for reminders. All reminders are local for v1 since scheduling
/// is deterministic from on-device data; APNs (see backend `/api/v1/push`) is reserved for
/// cross-device pushes once sync is live (e.g. a bill someone else on the account marked paid).
enum NotificationService {
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func scheduleTaskReminder(_ task: TaskItem) {
        guard let dueDate = task.dueDate, let reminder = task.reminder, !task.isCompleted else {
            cancel(identifier: "task-\(task.id)")
            return
        }
        schedule(
            identifier: "task-\(task.id)",
            title: task.title,
            body: task.notes.isEmpty ? "Task due soon" : task.notes,
            fireDate: dueDate.addingTimeInterval(-reminder.timeInterval)
        )
    }

    static func scheduleEventReminders(_ event: CalendarEvent) {
        cancelAll(prefix: "event-\(event.id)-")
        for (index, reminder) in event.reminders.enumerated() {
            schedule(
                identifier: "event-\(event.id)-\(index)",
                title: event.title,
                body: event.location.isEmpty ? "Event starting soon" : "at \(event.location)",
                fireDate: event.startDate.addingTimeInterval(-reminder.timeInterval)
            )
        }
    }

    static func scheduleImportantDateReminders(_ date: ImportantDate) {
        cancelAll(prefix: "important-\(date.id)-")
        let occurrence = date.nextOccurrence()
        for (index, reminder) in date.reminders.enumerated() {
            schedule(
                identifier: "important-\(date.id)-\(index)",
                title: date.title,
                body: "Coming up on \(occurrence.formatted(date: .abbreviated, time: .omitted))",
                fireDate: occurrence.addingTimeInterval(-reminder.timeInterval)
            )
        }
    }

    static func scheduleBillReminder(_ bill: Bill, daysBefore: Int = 3) {
        cancel(identifier: "bill-\(bill.id)")
        guard bill.status == .unpaid else { return }
        let fireDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: bill.dueDate) ?? bill.dueDate
        schedule(
            identifier: "bill-\(bill.id)",
            title: "\(bill.name) due soon",
            body: "$\(bill.amount) due \(bill.dueDate.formatted(date: .abbreviated, time: .omitted))",
            fireDate: fireDate
        )
    }

    private static func schedule(identifier: String, title: String, body: String, fireDate: Date) {
        guard fireDate > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private static func cancel(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    private static func cancelAll(prefix: String) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.hasPrefix(prefix) }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}
