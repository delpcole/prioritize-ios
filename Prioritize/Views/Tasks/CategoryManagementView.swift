import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.sortOrder) private var categories: [Category]
    @State private var isPresentingNew = false
    @State private var editingCategory: Category?

    var body: some View {
        List {
            ForEach(categories) { category in
                Button {
                    editingCategory = category
                } label: {
                    HStack {
                        Image(systemName: category.iconName)
                            .foregroundStyle(category.color)
                            .frame(width: 24)
                        Text(category.name)
                            .foregroundStyle(.primary)
                        Spacer()
                        let taskCount = category.tasks?.count ?? 0
                        if taskCount > 0 {
                            Text("\(taskCount)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .onDelete(perform: delete)
        }
        .overlay {
            if categories.isEmpty {
                ContentUnavailableView("No Categories", systemImage: "tag", description: Text("Add a category to organize tasks and expenses."))
            }
        }
        .navigationTitle("Categories")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { isPresentingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $isPresentingNew) {
            NavigationStack { CategoryEditView(category: nil) }
        }
        .sheet(item: $editingCategory) { category in
            NavigationStack { CategoryEditView(category: category) }
        }
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(categories[index])
        }
        try? modelContext.save()
    }
}

private let iconChoices = [
    "folder.fill", "briefcase.fill", "person.fill", "cart.fill", "heart.fill",
    "dollarsign.circle.fill", "house.fill", "car.fill", "airplane", "book.fill",
    "gamecontroller.fill", "gift.fill", "pawprint.fill", "leaf.fill", "star.fill",
]

private let colorChoices = [
    "#4A90D9", "#7C5CBF", "#3FA66B", "#E0574C", "#D9A441",
    "#4AB8C4", "#C45FA0", "#8D6E63", "#546E7A", "#EF6C00",
]

private struct CategoryEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let category: Category?

    @State private var name = ""
    @State private var colorHex = colorChoices[0]
    @State private var iconName = iconChoices[0]

    private var isNew: Bool { category == nil }

    var body: some View {
        Form {
            Section("Name") {
                TextField("Category name", text: $name)
            }
            Section("Color") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                    ForEach(colorChoices, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 32, height: 32)
                            .overlay {
                                if hex == colorHex {
                                    Image(systemName: "checkmark").foregroundStyle(.white)
                                }
                            }
                            .onTapGesture { colorHex = hex }
                    }
                }
                .padding(.vertical, 4)
            }
            Section("Icon") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                    ForEach(iconChoices, id: \.self) { icon in
                        Image(systemName: icon)
                            .font(.title3)
                            .frame(width: 32, height: 32)
                            .background(icon == iconName ? Color(hex: colorHex).opacity(0.2) : .clear, in: Circle())
                            .foregroundStyle(icon == iconName ? Color(hex: colorHex) : .primary)
                            .onTapGesture { iconName = icon }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(isNew ? "New Category" : "Edit Category")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            guard let category else { return }
            name = category.name
            colorHex = category.colorHex
            iconName = category.iconName
        }
    }

    private func save() {
        let target = category ?? Category(name: name, colorHex: colorHex, iconName: iconName)
        target.name = name
        target.colorHex = colorHex
        target.iconName = iconName
        target.updatedAt = .now
        if isNew { modelContext.insert(target) }
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack { CategoryManagementView() }
        .modelContainer(PreviewContainer.shared)
}
