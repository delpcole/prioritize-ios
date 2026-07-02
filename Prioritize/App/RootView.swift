import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var environment: AppEnvironment?

    var body: some View {
        Group {
            if let environment {
                content(environment: environment)
            } else {
                ProgressView()
                    .task { environment = AppEnvironment(modelContext: modelContext) }
            }
        }
    }

    @ViewBuilder
    private func content(environment: AppEnvironment) -> some View {
        if !hasCompletedOnboarding {
            OnboardingFlowView(onFinished: { hasCompletedOnboarding = true })
                .environment(environment)
        } else if case .signedOut = environment.auth.state {
            AuthFlowView()
                .environment(environment)
        } else {
            MainTabView()
                .environment(environment)
                .task { await CategorySeeder.seedIfNeeded(modelContext: modelContext) }
        }
    }
}

enum CategorySeeder {
    @MainActor
    static func seedIfNeeded(modelContext: ModelContext) async {
        let descriptor = FetchDescriptor<Category>()
        guard let count = try? modelContext.fetchCount(descriptor), count == 0 else { return }
        for (index, seed) in Category.defaultSeed.enumerated() {
            let category = Category(name: seed.0, colorHex: seed.1, iconName: seed.2, sortOrder: index)
            modelContext.insert(category)
        }
        try? modelContext.save()
    }
}
