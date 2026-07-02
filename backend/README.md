# Prioritize Backend (not yet built)

This session focused on the iOS app first (per project decision — see root README). The backend
is stubbed out on the iOS side (`NoopAPIClient` in `Prioritize/Services/APIClient.swift`) so the
app is fully usable offline in the meantime.

When it's time to build this:

- **Stack:** Node.js + Express + PostgreSQL
- **Hosting:** Railway
- **API contract:** versioned under `/api/v1/...`; the endpoints the iOS app already expects are
  documented as the `APIClient` protocol in `Prioritize/Services/APIClient.swift` — implement
  those first (`/auth/signup`, `/auth/signin`, `/auth/apple`, `/auth/signout`), then a sync
  endpoint for tasks/events/important dates/expenses/bills/categories.
- **Auth:** email/password (hash with bcrypt/argon2) + Sign in with Apple (verify the identity
  token server-side against Apple's public keys).
- **Sync:** last-write-wins on `updatedAt` per the design in `SyncEngine.swift` — each table needs
  `id` (UUID, matches the client-generated id), `updated_at`, and `is_deleted` for soft deletes.

To wire a deployed backend into the app, set `PRIORITIZE_API_BASE_URL` in the Xcode scheme's
environment variables (see `AppEnvironment.swift`) — no app code changes needed.
