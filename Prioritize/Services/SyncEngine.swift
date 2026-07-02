import Foundation
import SwiftData
import Observation

enum SyncStatus {
    case offline
    case idle
    case syncing
    case error(String)
}

/// Placeholder sync coordinator. SwiftData is the single source of truth on-device today, so the
/// app is fully functional offline. Once the backend is deployed, `sync()` should:
///   1. push locally-changed rows (`updatedAt` newer than `lastSyncedAt`) to `/api/v1/sync`,
///   2. pull remote changes and upsert them by `id`, using last-write-wins on `updatedAt` conflicts,
///   3. persist the new `lastSyncedAt` watermark.
@Observable
final class SyncEngine {
    private(set) var status: SyncStatus = .offline
    private(set) var lastSyncedAt: Date?

    private let api: APIClient

    init(api: APIClient) {
        self.api = api
        self.status = (api is NoopAPIClient) ? .offline : .idle
    }

    func sync() async {
        guard !(api is NoopAPIClient) else {
            status = .offline
            return
        }
        status = .syncing
        // TODO: implement push/pull against /api/v1/sync once the backend ships.
        lastSyncedAt = .now
        status = .idle
    }
}
