import SwiftData
import Foundation

@Model
final class Expense {
    var id: UUID = UUID()
    var amount: Decimal = 0
    var date: Date = Date.now
    var notes: String = ""
    @Attribute(.externalStorage) var receiptPhoto: Data?
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    var category: Category?

    init(
        amount: Decimal,
        date: Date = .now,
        notes: String = "",
        receiptPhoto: Data? = nil,
        category: Category? = nil
    ) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.notes = notes
        self.receiptPhoto = receiptPhoto
        self.category = category
        self.createdAt = .now
        self.updatedAt = .now
    }
}
