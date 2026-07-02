import Testing
import Foundation
@testable import Prioritize

struct BillTests {
    @Test func markPaidOnNonRecurringBillSetsStatusPaid() {
        let bill = Bill(name: "One-time fee", amount: 50, dueDate: .now, recurrence: .none)
        bill.markPaid()
        #expect(bill.status == .paid)
        #expect(bill.paymentHistory?.count == 1)
    }

    @Test func markPaidOnRecurringBillRollsDueDateForwardAndStaysUnpaid() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let dueDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        let bill = Bill(name: "Rent", amount: 1800, dueDate: dueDate, recurrence: .monthly)

        bill.markPaid(on: dueDate, calendar: calendar)

        #expect(bill.status == .unpaid)
        #expect(bill.dueDate == calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!)
        #expect(bill.paymentHistory?.count == 1)
        #expect(bill.paymentHistory?.first?.amountPaid == 1800)
    }

    @Test func isOverdueOnlyWhenUnpaidAndPast() {
        let pastDue = Bill(name: "Overdue", amount: 10, dueDate: .now.addingTimeInterval(-86400))
        #expect(pastDue.isOverdue)

        pastDue.status = .paid
        #expect(!pastDue.isOverdue)

        let future = Bill(name: "Upcoming", amount: 10, dueDate: .now.addingTimeInterval(86400))
        #expect(!future.isOverdue)
    }
}
