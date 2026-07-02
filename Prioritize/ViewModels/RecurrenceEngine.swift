import Foundation

enum RecurrenceEngine {
    static func nextDate(after date: Date, frequency: RecurrenceFrequency, calendar: Calendar = .current) -> Date {
        switch frequency {
        case .none, .custom: date
        case .daily: calendar.date(byAdding: .day, value: 1, to: date) ?? date
        case .weekly: calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .monthly: calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .yearly: calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }

    /// Whether a recurring item that first occurred on `start` also occurs on `day`.
    /// Used to expand events onto the calendar grid without materializing per-occurrence rows.
    static func occursOn(day: Date, start: Date, rule: RecurrenceRule, calendar: Calendar = .current) -> Bool {
        let dayStart = calendar.startOfDay(for: day)
        let startDay = calendar.startOfDay(for: start)
        guard dayStart >= startDay else { return false }
        if let endDate = rule.endDate, dayStart > calendar.startOfDay(for: endDate) { return false }

        switch rule.frequency {
        case .none:
            return dayStart == startDay
        case .daily:
            return true
        case .weekly, .custom:
            let daysBetween = calendar.dateComponents([.day], from: startDay, to: dayStart).day ?? 0
            let interval = max(rule.interval, 1) * 7
            return daysBetween % interval == 0
        case .monthly:
            let startComponents = calendar.dateComponents([.day], from: startDay)
            let dayComponents = calendar.dateComponents([.day], from: dayStart)
            guard startComponents.day == dayComponents.day else { return false }
            let monthsBetween = calendar.dateComponents([.month], from: startDay, to: dayStart).month ?? 0
            return monthsBetween % max(rule.interval, 1) == 0
        case .yearly:
            let startComponents = calendar.dateComponents([.month, .day], from: startDay)
            let dayComponents = calendar.dateComponents([.month, .day], from: dayStart)
            return startComponents.month == dayComponents.month && startComponents.day == dayComponents.day
        }
    }
}
