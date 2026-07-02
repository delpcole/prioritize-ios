import SwiftData
import SwiftUI

@Model
final class Category {
    var id: UUID = UUID()
    var name: String = ""
    var colorHex: String = "#4A90D9"
    var iconName: String = "folder.fill"
    var scope: CategoryScope = CategoryScope.shared
    var sortOrder: Int = 0
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var isDeleted: Bool = false

    @Relationship(deleteRule: .nullify, inverse: \TaskItem.category)
    var tasks: [TaskItem]? = []

    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense]? = []

    @Relationship(deleteRule: .nullify, inverse: \CalendarEvent.category)
    var events: [CalendarEvent]? = []

    @Relationship(deleteRule: .nullify, inverse: \Bill.category)
    var bills: [Bill]? = []

    init(
        name: String,
        colorHex: String = "#4A90D9",
        iconName: String = "folder.fill",
        scope: CategoryScope = .shared,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
        self.iconName = iconName
        self.scope = scope
        self.sortOrder = sortOrder
        self.createdAt = .now
        self.updatedAt = .now
    }

    var color: Color { Color(hex: colorHex) }
}

extension Category {
    static let defaultSeed: [(String, String, String)] = [
        ("Work", "#4A90D9", "briefcase.fill"),
        ("Personal", "#7C5CBF", "person.fill"),
        ("Errands", "#3FA66B", "cart.fill"),
        ("Health", "#E0574C", "heart.fill"),
        ("Finance", "#D9A441", "dollarsign.circle.fill"),
    ]
}

extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
