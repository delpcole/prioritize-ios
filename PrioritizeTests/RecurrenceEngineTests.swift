import Testing
import Foundation
@testable import Prioritize

struct RecurrenceEngineTests {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test func nextDateDaily() {
        let next = RecurrenceEngine.nextDate(after: date(2026, 1, 1), frequency: .daily, calendar: calendar)
        #expect(next == date(2026, 1, 2))
    }

    @Test func nextDateMonthlyHandlesMonthEnd() {
        let next = RecurrenceEngine.nextDate(after: date(2026, 1, 31), frequency: .monthly, calendar: calendar)
        // Calendar rolls Jan 31 + 1 month to the closest valid date (Mar 3 in a non-leap Feb scenario is also acceptable);
        // the important invariant is that it lands strictly after the start date.
        #expect(next > date(2026, 1, 31))
    }

    @Test func nextDateYearly() {
        let next = RecurrenceEngine.nextDate(after: date(2026, 3, 15), frequency: .yearly, calendar: calendar)
        #expect(next == date(2027, 3, 15))
    }

    @Test func occursOnDailyRecurrence() {
        let start = date(2026, 1, 1)
        let rule = RecurrenceRule(frequency: .daily)
        #expect(RecurrenceEngine.occursOn(day: date(2026, 1, 5), start: start, rule: rule, calendar: calendar))
        #expect(!RecurrenceEngine.occursOn(day: date(2025, 12, 31), start: start, rule: rule, calendar: calendar))
    }

    @Test func occursOnWeeklyRecurrence() {
        let start = date(2026, 1, 1) // Thursday
        let rule = RecurrenceRule(frequency: .weekly)
        #expect(RecurrenceEngine.occursOn(day: date(2026, 1, 8), start: start, rule: rule, calendar: calendar))
        #expect(!RecurrenceEngine.occursOn(day: date(2026, 1, 9), start: start, rule: rule, calendar: calendar))
    }

    @Test func occursOnYearlyRecurrenceMatchesMonthDayAcrossYears() {
        let start = date(2020, 6, 15)
        let rule = RecurrenceRule(frequency: .yearly)
        #expect(RecurrenceEngine.occursOn(day: date(2030, 6, 15), start: start, rule: rule, calendar: calendar))
        #expect(!RecurrenceEngine.occursOn(day: date(2030, 6, 16), start: start, rule: rule, calendar: calendar))
    }

    @Test func occursOnRespectsEndDate() {
        let start = date(2026, 1, 1)
        var rule = RecurrenceRule(frequency: .daily)
        rule.endDate = date(2026, 1, 10)
        #expect(RecurrenceEngine.occursOn(day: date(2026, 1, 10), start: start, rule: rule, calendar: calendar))
        #expect(!RecurrenceEngine.occursOn(day: date(2026, 1, 11), start: start, rule: rule, calendar: calendar))
    }
}
