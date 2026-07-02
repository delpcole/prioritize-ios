# Prioritize

A native iOS app combining a calendar, categorized to-do list, important-dates tracker, and
expense/bill tracker into one app. SwiftUI, iOS 17+, MVVM, SwiftData for local storage.

## What's built

- **Data models** (`Prioritize/Models`): `TaskItem`/`SubtaskItem`, `CalendarEvent`,
  `ImportantDate`, `Expense`, `Bill`/`PaymentRecord`, `Category`, `UserProfile` — all SwiftData
  `@Model` classes with recurrence and reminder support.
- **All five feature areas**: Calendar (month view + day detail), Tasks (categories, priority,
  subtasks, recurrence), Important Dates (advance reminders, yearly recurrence), Expenses & Bills
  (receipt photos, recurring bills, monthly spending chart), and a unified Agenda + global search.
- **Onboarding + auth UI**: 4-screen onboarding, email/password sign up/in, and a working Sign in
  with Apple button.
- **Offline-first**: the app is fully functional with zero backend — `NoopAPIClient` is the
  default, and auth falls back to a local-only account when no backend is configured. See
  `backend/README.md` for the backend that hasn't been built yet.
- **Local notifications**: reminders for tasks, events, important dates, and bills scheduled via
  `UNUserNotificationCenter`.
- **Unit tests** (`PrioritizeTests`, using Swift Testing): recurrence math, bill payment rollover,
  task overdue/subtask logic, important-date yearly wraparound, and the agenda aggregation logic.

## Important: this was built on Windows, not macOS

All the Swift source was written and organized here, but **none of it has been compiled, run in
the simulator, or visually verified** — that requires Xcode, which only runs on macOS. Treat this
as a strong first draft: expect to fix a handful of build errors (typos, minor API mismatches)
the first time you open it in Xcode. Budget an afternoon for that pass before trusting the app
works end-to-end.

## Project structure

```
Prioritize/
  project.yml              # XcodeGen spec — generates the .xcodeproj (not checked in)
  Prioritize/
    App/                    # App entry point, root navigation, tab bar
    Models/                 # SwiftData models + enums
    Services/                # Auth, API client, sync, notifications, keychain
    ViewModels/              # Recurrence engine, agenda aggregation
    Views/                   # One folder per feature area
    Resources/               # Info.plist config (generated), Assets.xcassets
  PrioritizeTests/          # Unit tests (Swift Testing)
  backend/                  # Not built yet — see backend/README.md
```

## Setup (on a Mac)

1. **Install Xcode 16+** from the Mac App Store (needed for iOS 17 SDK + Swift Testing support).
2. **Install [XcodeGen](https://github.com/yonaskolb/XcodeGen)**: `brew install xcodegen`
   (the project intentionally ships `project.yml` instead of a hand-edited `.xcodeproj`, since
   that file format is fragile to hand-author and merge-conflict-prone — XcodeGen regenerates it
   deterministically).
3. From the `Prioritize/` directory, run:
   ```
   xcodegen generate
   open Prioritize.xcodeproj
   ```
4. In Xcode, select the `Prioritize` target → **Signing & Capabilities**:
   - Set your Team (requires an Apple Developer account for a real device or Sign in with Apple
     testing; the Simulator works without one for most features).
   - Update `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml` (currently
     `com.yourcompany.prioritize`) to your own reverse-DNS identifier, then re-run
     `xcodegen generate`.
   - Confirm **Sign in with Apple** capability is present (it's declared in `project.yml`, but
     Apple requires it also be enabled on the App ID in your Developer account).
5. Build and run on the Simulator (`Cmd+R`). First launch seeds five default categories.
6. Run tests with `Cmd+U`, or `xcodebuild test -scheme Prioritize -destination 'platform=iOS Simulator,name=iPhone 16'`.

### Connecting a backend later

The app runs entirely offline today. Once the backend (see `backend/README.md`) is deployed, add
an environment variable to the `Prioritize` scheme: `PRIORITIZE_API_BASE_URL` = your API's base
URL (e.g. `https://prioritize-api.up.railway.app`). No code changes needed — `AppEnvironment.swift`
picks it up automatically and switches from `NoopAPIClient` to `LiveAPIClient`.

## What's genuinely missing / simplified for v1

- **App icon image**: the asset catalog slot exists (`AppIcon.appiconset`) but has no actual PNG —
  add a 1024×1024 icon before archiving for the App Store.
- **Launch screen**: using Xcode's auto-generated storyboard-less launch screen
  (`INFOPLIST_KEY_UILaunchScreen_Generation`); customize if you want branding.
- **Custom recurrence** (`RecurrenceFrequency.custom`, e.g. "every 2nd Tuesday"): the enum case
  and picker exist but the engine doesn't fully implement arbitrary custom rules yet — only
  daily/weekly/monthly/yearly are computed in `RecurrenceEngine`.
- **Sync engine**: `SyncEngine.swift` is a real skeleton (status tracking, offline detection) but
  the actual push/pull logic against a backend is a `TODO` until the backend exists.
- **Push notifications (APNs)**: device token registration is stubbed
  (`AppDelegate.didRegisterForRemoteNotificationsWithDeviceToken`); all reminders currently fire
  as local notifications, which is sufficient until multi-device sync exists.
- **Privacy Policy / Terms of Service**: placeholder text in
  `Prioritize/Views/Settings/LegalText.swift`, clearly marked — replace with real, reviewed legal
  copy and host it at a public URL before submission.

## App Store submission checklist (manual steps)

These can't be automated — they require your Apple ID, a browser, and human judgment:

- [ ] Enroll in the **Apple Developer Program** ($99/year) if you haven't already.
- [ ] Create an **App ID** in the Developer portal with the Sign in with Apple capability enabled,
      matching your `PRODUCT_BUNDLE_IDENTIFIER`.
- [ ] Add a real **1024×1024 app icon** to `AppIcon.appiconset` (and ideally a full icon set —
      Xcode's single-size slot covers all the required sizes automatically as of recent Xcode
      versions).
- [ ] Replace the placeholder text in `LegalText.swift` with real Privacy Policy and Terms of
      Service copy, and **host both at public URLs** (GitHub Pages, Notion public page, or a
      simple static site all work) — App Store Connect requires a Privacy Policy URL.
- [ ] Fill out the **App Privacy** questionnaire in App Store Connect (what data is collected —
      email, and optionally task/expense content if it ever leaves the device via a backend).
- [ ] Create the app listing in **App Store Connect**: name, subtitle, description, keywords,
      category, age rating, support URL.
- [ ] Generate **App Store screenshots** from the Simulator for each required device size
      (`Cmd+S` in Simulator, or `xcrun simctl io booted screenshot`).
- [ ] Archive the app in Xcode (`Product > Archive`) and upload via **TestFlight** for internal
      testing before public release.
- [ ] Confirm push notification entitlement (`aps-environment`) is set to `production` for the
      release build (it's `development` in `project.yml` for local testing).
- [ ] Submit for review.
