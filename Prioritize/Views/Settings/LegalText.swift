import Foundation

/// PLACEHOLDER TEXT — flagged for the user to replace with real, reviewed legal copy
/// before App Store submission. Also mirrored at /docs/privacy-policy.md and
/// /docs/terms-of-service.md so it can be hosted at a public URL (required by App Store
/// Connect's Privacy Policy URL field).
enum LegalText {
    static let privacyPolicy = """
    Privacy Policy for Prioritize

    Last updated: [DATE]

    This is placeholder text. Replace before submitting to the App Store.

    Prioritize collects the information you provide directly: your email address, tasks, \
    events, important dates, expenses, and any receipt photos you attach. This data is stored \
    on your device and, if you're signed in, synced to our servers so it's available across \
    your devices.

    We do not sell your data or share it with third parties for advertising. Data is used only \
    to provide the app's functionality (sync, reminders, and account access).

    You can delete your account and all associated data at any time from Settings.

    Contact: [SUPPORT EMAIL]
    """

    static let termsOfService = """
    Terms of Service for Prioritize

    Last updated: [DATE]

    This is placeholder text. Replace before submitting to the App Store.

    By using Prioritize, you agree to use the app only for lawful purposes. The app is provided \
    "as is" without warranties of any kind. We are not liable for any loss of data, though we \
    take reasonable steps (local caching, sync) to prevent it.

    We may update these terms from time to time; continued use of the app after changes \
    constitutes acceptance of the updated terms.

    Contact: [SUPPORT EMAIL]
    """
}
