import SwiftUI
import AuthenticationServices

struct AuthFlowView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var isSubmitting = false

    private enum Mode {
        case signIn, signUp

        var title: String { self == .signIn ? "Welcome back" : "Create your account" }
        var actionLabel: String { self == .signIn ? "Sign In" : "Sign Up" }
        var switchPrompt: String { self == .signIn ? "Don't have an account? Sign Up" : "Already have an account? Sign In" }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text(mode.title)
                        .font(.largeTitle.bold())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 24)

                    if mode == .signUp {
                        TextField("Name", text: $displayName)
                            .textContentType(.name)
                            .textFieldStyle(.roundedBorder)
                    }

                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(mode == .signIn ? .password : .newPassword)
                        .textFieldStyle(.roundedBorder)

                    if let error = environment.auth.lastError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button(action: submit) {
                        if isSubmitting {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(mode.actionLabel)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSubmit || isSubmitting)

                    Button(mode.switchPrompt) {
                        mode = (mode == .signIn) ? .signUp : .signIn
                    }
                    .font(.footnote)

                    dividerRow

                    SignInWithAppleButton(.signIn, onRequest: configureAppleRequest, onCompletion: handleAppleCompletion)
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var dividerRow: some View {
        HStack {
            VStack { Divider() }
            Text("or").font(.caption).foregroundStyle(.secondary)
            VStack { Divider() }
        }
    }

    private var canSubmit: Bool {
        !email.isEmpty && !password.isEmpty && (mode == .signIn || !displayName.isEmpty)
    }

    private func submit() {
        isSubmitting = true
        Task {
            if mode == .signIn {
                await environment.auth.signIn(email: email, password: password)
            } else {
                await environment.auth.signUp(email: email, password: password, displayName: displayName)
            }
            isSubmitting = false
        }
    }

    private func configureAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName, .email]
    }

    private func handleAppleCompletion(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            Task { await environment.auth.handleAppleAuthorization(authorization) }
        case .failure(let error):
            environment.auth.lastError = error.localizedDescription
        }
    }
}

#Preview {
    AuthFlowView()
        .environment(AppEnvironment(modelContext: PreviewContainer.shared.mainContext))
}
