import SwiftUI

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let systemImage: String
    let title: String
    let subtitle: String
}

private let pages: [OnboardingPage] = [
    OnboardingPage(
        systemImage: "square.stack.3d.up.fill",
        title: "Everything in one place",
        subtitle: "Your calendar, to-dos, important dates, and bills — together instead of scattered across four apps."
    ),
    OnboardingPage(
        systemImage: "checklist",
        title: "Tasks that fit how you think",
        subtitle: "Organize to-dos into your own categories, set priorities, and never lose track of a deadline."
    ),
    OnboardingPage(
        systemImage: "gift.fill",
        title: "Never miss what matters",
        subtitle: "Birthdays, anniversaries, renewals — get reminded exactly as far in advance as you want."
    ),
    OnboardingPage(
        systemImage: "dollarsign.circle.fill",
        title: "Bills, handled",
        subtitle: "Track spending and recurring payments, and see upcoming bills right alongside your schedule."
    ),
]

struct OnboardingFlowView: View {
    let onFinished: () -> Void
    @State private var pageIndex = 0

    var body: some View {
        VStack {
            TabView(selection: $pageIndex) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                    OnboardingPageView(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button(action: advance) {
                Text(pageIndex == pages.count - 1 ? "Get Started" : "Next")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private func advance() {
        if pageIndex < pages.count - 1 {
            withAnimation { pageIndex += 1 }
        } else {
            onFinished()
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: page.systemImage)
                .font(.system(size: 72))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            Text(page.title)
                .font(.title.bold())
                .multilineTextAlignment(.center)

            Text(page.subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingFlowView(onFinished: {})
}
