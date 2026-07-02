import Foundation

enum APIError: Error, LocalizedError {
    case notConfigured
    case unauthorized
    case server(String)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .notConfigured: "The Prioritize backend isn't set up yet, so this only works offline for now."
        case .unauthorized: "Your session expired. Please sign in again."
        case .server(let message): message
        case .transport(let error): error.localizedDescription
        }
    }
}

struct AuthResponse: Codable {
    let token: String
    let userId: UUID
    let email: String
    let displayName: String
}

/// Everything the app needs from a backend. `Prioritize`'s v1 ships with `NoopAPIClient` so the
/// app works fully offline; point `AppEnvironment` at `LiveAPIClient` once the Node/Express +
/// PostgreSQL backend (see /backend) is deployed and its base URL is known.
protocol APIClient {
    func signUp(email: String, password: String, displayName: String) async throws -> AuthResponse
    func signIn(email: String, password: String) async throws -> AuthResponse
    func signInWithApple(identityToken: String, authorizationCode: String, fullName: String?) async throws -> AuthResponse
    func signOut(token: String) async throws
}

/// Default client used until a real backend is deployed. Every call fails with `.notConfigured`,
/// which the UI treats the same as "offline" — local SwiftData storage is always the source of
/// truth on-device regardless of backend availability.
struct NoopAPIClient: APIClient {
    func signUp(email: String, password: String, displayName: String) async throws -> AuthResponse {
        throw APIError.notConfigured
    }

    func signIn(email: String, password: String) async throws -> AuthResponse {
        throw APIError.notConfigured
    }

    func signInWithApple(identityToken: String, authorizationCode: String, fullName: String?) async throws -> AuthResponse {
        throw APIError.notConfigured
    }

    func signOut(token: String) async throws {}
}

/// URLSession-backed client for the real backend, versioned under `/api/v1`.
final class LiveAPIClient: APIClient {
    private let baseURL: URL
    private let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func signUp(email: String, password: String, displayName: String) async throws -> AuthResponse {
        try await post("auth/signup", body: [
            "email": email, "password": password, "displayName": displayName,
        ])
    }

    func signIn(email: String, password: String) async throws -> AuthResponse {
        try await post("auth/signin", body: ["email": email, "password": password])
    }

    func signInWithApple(identityToken: String, authorizationCode: String, fullName: String?) async throws -> AuthResponse {
        var body: [String: String] = [
            "identityToken": identityToken, "authorizationCode": authorizationCode,
        ]
        body["fullName"] = fullName
        return try await post("auth/apple", body: body)
    }

    func signOut(token: String) async throws {
        var request = URLRequest(url: baseURL.appending(path: "api/v1/auth/signout"))
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try await session.data(for: request)
    }

    private func post<T: Decodable>(_ path: String, body: [String: String]) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: "api/v1/\(path)"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.server("Unexpected response from server.")
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 401 { throw APIError.unauthorized }
            let message = (try? JSONDecoder().decode([String: String].self, from: data))?["error"]
            throw APIError.server(message ?? "Server returned status \(http.statusCode).")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
