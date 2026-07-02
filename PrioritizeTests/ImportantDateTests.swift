import Testing
import Foundation
@testable import Prioritize

struct ImportantDateTests {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test func nextOccurrenceWrapsToNextYearWhenDatePassed() {
        let birthday = ImportantDate(title: "Birthday", date: date(1990, 3, 10), isYearlyRecurring: true)
        let reference = date(2026, 6, 1)
        let next = birthday.nextOccurrence(after: reference, calendar: calendar)
        #expect(next == date(2027, 3, 10))
    }

    @Test func nextOccurrenceStaysInCurrentYearWhenUpcoming() {
        let birthday = ImportantDate(title: "Birthday", date: date(1990, 12, 25), isYearlyRecurring: true)
        let reference = date(2026, 6, 1)
        let next = birthday.nextOccurrence(after: reference, calendar: calendar)
        #expect(next == date(2026, 12, 25))
    }

    @Test func nonRecurringDateReturnsExactDate() {
        let renewal = ImportantDate(title: "Passport renewal", date: date(2026, 8, 1), isYearlyRecurring: false)
        let next = renewal.nextOccurrence(after: date(2026, 1, 1), calendar: calendar)
        #expect(next == date(2026, 8, 1))
    }
}
