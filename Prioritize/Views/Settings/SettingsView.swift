import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @Query private var profiles: [UserProfile]
    @State private var isPresentingSignOutConfirm = false

    private var currentProfile: UserProfile? {
        guard case .signedIn(let id) = environment.auth.state else { return nil }
        return profiles.first { $0.id == id }
    }

    var body: some View {
        List {
            if let profile = currentProfile {
                Section("Account") {
                    LabeledContent("Name", value: profile.displayName.isEmpty ? "—" : profile.displayName)
                    LabeledContent("Email", value: profile.email)
                }
            }

            Section("Sync") {
                switch environment.sync.status {
                case .offline:
                    Label("Working offline — changes are saved on this device.", systemImage: "icloud.slash")
                        .foregroundStyle(.secondary)
                case .idle:
                    Label("Up to date", systemImage: "checkmark.icloud")
                case .syncing:
                    Label("Syncing…", systemImage: "arrow.triangle.2.circlepath")
                case .error(let message):
                    Label(message, systemImage: "exclamationmark.icloud")
                        .foregroundStyle(.red)
                }
            }

            Section("Legal") {
                NavigationLink("Privacy Policy") { LegalDocumentView(title: "Privacy Policy", text: LegalText.privacyPolicy) }
                NavigationLink("Terms of Service") { LegalDocumentView(title: "Terms of Service", text: LegalText.termsOfService) }
            }

            Section {
                Button("Sign Out", role: .destructive) { isPresentingSignOutConfirm = true }
            }

            Section {
                LabeledContent("Version", value: Bundle.main.appVersionString)
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Sign out of Prioritize?", isPresented: $isPresentingSignOutConfirm, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) { environment.auth.signOut() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

private struct LegalDocumentView: View {
    let title: String
    let text: String

    var body: some View {
        ScrollView {
            Text(text)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension Bundle {
    var appVersionString: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .environment(AppEnvironment(modelContext: PreviewContainer.shared.mainContext))
        .modelContainer(PreviewContainer.shared)
}
