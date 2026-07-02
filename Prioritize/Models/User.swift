import SwiftData
import Foundation

/// Locally cached copy of the signed-in user's profile. The backend is the source of truth;
/// this model just lets the app show account info and gate sync while offline.
@Model
final class UserProfile {
    var id: UUID = UUID()
    var email: String = ""
    var displayName: String = ""
    var appleUserIdentifier: String?
    var createdAt: Date = Date.now

    init(id: UUID = UUID(), email: String, displayName: String, appleUserIdentifier: String? = nil) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.appleUserIdentifier = appleUserIdentifier
        self.createdAt = .now
    }
}
