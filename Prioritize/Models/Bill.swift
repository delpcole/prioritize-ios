import SwiftData
import Foundation

@Model
final class Bill {
    var id: UUID = UUID()
    var name: String = ""
    var amount: Decimal = 0
    var dueDate: Date = Date.now
    var recurrence: RecurrenceFrequency = RecurrenceFrequency.monthly
    var status: PaymentStatus = PaymentStatus.unpaid
    var notes: String = ""
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    var category: Category?

    @Relationship(deleteRule: .cascade, inverse: \PaymentRecord.bill)
    var paymentHistory: [PaymentRecord]? = []

    init(
        name: String,
        amount: Decimal,
        dueDate: Date,
        recurrence: RecurrenceFrequency = .monthly,
        status: PaymentStatus = .unpaid,
        notes: String = "",
        category: Category? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.amount = amount
        self.dueDate = dueDate
        self.recurrence = recurrence
        self.status = status
        self.notes = notes
        self.category = category
        self.createdAt = .now
        self.updatedAt = .now
    }

    var isOverdue: Bool {
        status == .unpaid && dueDate < Calendar.current.startOfDay(for: .now)
    }

    /// Marks paid, records history, and rolls `dueDate` forward for recurring bills.
    func markPaid(on date: Date = .now, calendar: Calendar = .current) {
        let record = PaymentRecord(amountPaid: amount, datePaid: date)
        record.bill = self
        paymentHistory?.append(record)

        if recurrence == .none {
            status = .paid
        } else {
            dueDate = Self.nextDueDate(after: dueDate, recurrence: recurrence, calendar: calendar)
            status = .unpaid
        }
        updatedAt = .now
    }

    static func nextDueDate(after date: Date, recurrence: RecurrenceFrequency, calendar: Calendar = .current) -> Date {
        RecurrenceEngine.nextDate(after: date, frequency: recurrence, calendar: calendar)
    }
}

@Model
final class PaymentRecord {
    var id: UUID = UUID()
    var amountPaid: Decimal = 0
    var datePaid: Date = Date.now

    var bill: Bill?

    init(amountPaid: Decimal, datePaid: Date = .now) {
        self.id = UUID()
        self.amountPaid = amountPaid
        self.datePaid = datePaid
    }
}
