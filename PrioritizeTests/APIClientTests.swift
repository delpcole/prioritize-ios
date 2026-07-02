import Testing
@testable import Prioritize

struct APIClientTests {
    @Test func noopClientThrowsNotConfiguredSoUIFallsBackToOfflineMode() async {
        let client = NoopAPIClient()
        await #expect(throws: APIError.self) {
            _ = try await client.signIn(email: "a@b.com", password: "secret")
        }
    }
}
