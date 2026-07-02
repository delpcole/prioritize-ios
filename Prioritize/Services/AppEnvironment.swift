import Foundation
import SwiftData

/// Central place to swap the offline `NoopAPIClient` for `LiveAPIClient` once the backend
/// is deployed — set `PRIORITIZE_API_BASE_URL` in the scheme's environment variables.
@Observable
final class AppEnvironment {
    let api: APIClient
    let auth: AuthService
    let sync: SyncEngine

    init(modelContext: ModelContext) {
        if let urlString = ProcessInfo.processInfo.environment["PRIORITIZE_API_BASE_URL"],
           let url = URL(string: urlString) {
            api = LiveAPIClient(baseURL: url)
        } else {
            api = NoopAPIClient()
        }
        auth = AuthService(api: api, modelContext: modelContext)
        sync = SyncEngine(api: api)
    }
}
