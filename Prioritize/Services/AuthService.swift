import AuthenticationServices
import Foundation
import SwiftData
import Observation

enum AuthState: Equatable {
    case signedOut
    case signedIn(UserProfile.ID)

    static func == (lhs: AuthState, rhs: AuthState) -> Bool {
        switch (lhs, rhs) {
        case (.signedOut, .signedOut): true
        case (.signedIn(let l), .signedIn(let r)): l == r
        default: false
        }
    }
}

@Observable
final class AuthService {
    private(set) var state: AuthState = .signedOut
    var lastError: String?

    private let api: APIClient
    private let modelContext: ModelContext
    private let tokenAccount = "current-session"

    init(api: APIClient, modelContext: ModelContext) {
        self.api = api
        self.modelContext = modelContext
        restoreSession()
    }

    private func restoreSession() {
        guard KeychainService.loadToken(account: tokenAccount) != nil else { return }
        let descriptor = FetchDescriptor<UserProfile>()
        if let existing = try? modelContext.fetch(descriptor).first {
            state = .signedIn(existing.id)
        }
    }

    func signUp(email: String, password: String, displayName: String) async {
        await run { try await self.api.signUp(email: email, password: password, displayName: displayName) }
    }

    func signIn(email: String, password: String) async {
        await run { try await self.api.signIn(email: email, password: password) }
    }

    func signOut() {
        if let token = KeychainService.loadToken(account: tokenAccount) {
            Task { try? await api.signOut(token: token) }
        }
        KeychainService.deleteToken(account: tokenAccount)
        state = .signedOut
    }

    /// Continues an in-progress ASAuthorizationController flow. Call after presenting the
    /// Sign in with Apple button; see `SignInWithAppleButtonView`.
    func handleAppleAuthorization(_ authorization: ASAuthorization) async {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = credential.identityToken,
              let identityToken = String(data: tokenData, encoding: .utf8)
        else {
            lastError = "Apple sign-in did not return a usable credential."
            return
        }
        let authCode = credential.authorizationCode.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")

        await run {
            try await self.api.signInWithApple(
                identityToken: identityToken,
                authorizationCode: authCode,
                fullName: fullName.isEmpty ? nil : fullName
            )
        }
    }

    private func run(_ operation: @escaping () async throws -> AuthResponse) async {
        lastError = nil
        do {
            let response = try await operation()
            persist(response)
        } catch APIError.notConfigured {
            // Backend isn't deployed yet: fall back to a local-only account so the app remains usable offline.
            persistLocalOnlyAccount()
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func persist(_ response: AuthResponse) {
        KeychainService.save(token: response.token, account: tokenAccount)
        let profile = UserProfile(id: response.userId, email: response.email, displayName: response.displayName)
        modelContext.insert(profile)
        try? modelContext.save()
        state = .signedIn(profile.id)
    }

    private func persistLocalOnlyAccount() {
        let profile = UserProfile(email: "local@device", displayName: "You")
        modelContext.insert(profile)
        try? modelContext.save()
        KeychainService.save(token: "local", account: tokenAccount)
        state = .signedIn(profile.id)
    }
}
