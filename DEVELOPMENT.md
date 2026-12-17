# Atsparus

A SwiftUI application for practising how to recognise phishing and other social-engineering attempts. Learning units contain predefined lessons and stories; the Situacijos tab provides local AI practice.

Open `Atsparus.xcodeproj` in Xcode and select the Atsparus scheme. Prepared practice can run in the simulator; test local model generation on a supported iPhone.

## Run the unit tests

1. Open `Atsparus.xcodeproj` and select the **Atsparus** scheme.
2. Select an installed iPhone simulator.
3. Choose **Product → Test** or press **⌘U**. The results appear in Xcode’s Test navigator. You can also run a single test from the play icon beside it.

The [Swift Testing suite](AtsparusTests) covers sequential lesson unlocking, review selection, and offline progress storage and merging. It runs with local test data and requires no sign-in or AI model. Xcode resolves the app’s Swift packages on the first build.

From the repository root, you can also run the suite in Terminal. Replace `iPhone 17` with the name of an installed simulator.

```sh
xcodebuild test -project Atsparus.xcodeproj -scheme Atsparus \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Project structure

```text
Atsparus/                       # Repository
├── Atsparus.xcodeproj/
├── Resources/
│   └── Audio/                   # Correct-answer and completion sounds
└── Atsparus/                    # Application source and configuration
    ├── App/                     # App entry point and main tab navigation
    ├── Data/
    │   ├── Curriculum/          # Unit/map catalogue
    │   ├── Lessons/             # Authored lessons and review construction
    │   └── Stories/
    │       ├── Predefined/      # Stories launched from learning units
    │       └── Practice/        # Templates and catalogue for AI practice
    ├── Models/
    │   ├── Curriculum/          # Map nodes, units, and learning sources
    │   ├── Lessons/             # Lesson/course/question definitions
    │   ├── Messages/            # Email sender presentation data
    │   ├── Progress/            # Completion records, sync status, summary totals
    │   ├── Settings/            # Appearance preference
    │   └── Stories/
    │       └── Practice/        # Practice patterns, templates, generation result
    ├── Services/
    │   ├── AI/                  # Local model loading and generation
    │   ├── Authentication/      # Firebase authentication session
    │   ├── Feedback/            # Audio and haptic feedback
    │   ├── Practice/            # Local practice rotation/history
    │   └── Progress/            # Guest and Firebase learning progress
    ├── ViewModels/              # Observable state coordinating practice
    ├── Views/
    │   ├── Advice/              # In-app advice browser
    │   ├── Authentication/      # Sign-in screen
    │   ├── Components/
    │   │   └── Messages/        # Shared SMS bubble and email card
    │   ├── Home/
    │   │   └── Components/      # Status bar, unit header, lesson node
    │   ├── Lessons/
    │   │   ├── Components/      # Lesson source disclosure
    │   │   └── Questions/       # Question formats and selectable message text
    │   ├── Profile/             # Progress summary
    │   ├── Settings/            # Settings screen
    │   ├── Stories/
    │   │   └── Practice/        # Practice landing/preparation screens
    │   └── Styles/              # Colour palette and shared button styles
    ├── Assets.xcassets/
    ├── GoogleService-Info.plist
    └── Info.plist
```

## Where changes belong

- **Models** describe the data. For example, `Lesson` is a node on the map, `LessonDefinition` is a playable lesson, and `LessonCourse` groups several lessons under one node.
- **Data** contains the authored content and catalogues that build those models. Add new lesson content under `Data/Lessons`, a unit story under `Data/Stories/Predefined`, or an AI practice pattern under `Data/Stories/Practice`.
- **Views** render the interface and handle local presentation state. Keep reusable message layouts under `Views/Components/Messages` and shared appearance in `Views/Styles`.
- **ViewModels** coordinate screen state and asynchronous work. `PracticeStoryViewModel` prepares a story and handles cancellation and fallback content.
- **Services** handle authentication, persistence, local generation, and device feedback.
- **App** creates shared state and chooses the main tabs.

These are folders within one Swift target. Moving a file between them does not create another module or change its access level.

## Story flows

- Unit stories are registered by `SampleStories` in `Data/Stories/Predefined` and launched from `Views/Home/HomeView.swift`.
- Dynamic practice selects a template through `PracticeCatalog`. `PracticeStoryViewModel` uses `CloudStoryGenerator` when online and a downloaded local model when offline. Users can choose a prepared story when either route is unavailable. Manage model files in **Nustatymai → DI modelis įrenginyje**.
- Both flows use `Views/Stories/StoryPlayerView.swift` and the shared SMS/email components.

## Deploy OpenAI generation

1. Enable API billing in your OpenAI project, then create a project API key.
2. Switch the app's Firebase project to the Blaze plan. Use Node.js 22 and sign in to the Firebase CLI with an account that can deploy to the project.
3. From the repository root, run the following commands with your Firebase project ID. Enter the key only at the interactive secret prompt.

```sh
npm --prefix functions install
npx firebase-tools login
npx firebase-tools functions:secrets:set OPENAI_API_KEY --project YOUR_FIREBASE_PROJECT_ID
npx firebase-tools deploy --only functions:generatePracticeStory --project YOUR_FIREBASE_PROJECT_ID
```

Build and run Atsparus, sign in, and select **Situacijos → Pradėti situaciją**. The **DI · OPENAI** label confirms that the cloud response passed validation. When an online request fails, the user can retry or choose the prepared story. To test offline generation on an iPhone, use **Nustatymai → DI modelis įrenginyje → Atsisiųsti modelį** while online. Then disconnect and tap **Situacijos → Pradėti situaciją**. The **DI · ĮRENGINYJE** label confirms the local route. To test a missing model, delete it in the same Settings section before going offline.

The callable uses GPT-6 Luna through the Responses API. The app sends a predefined scenario ID and a variation ID. The IDs select the cloud prompt and matching verification result. OpenAI can add a brief opening detail and vary the two incoming messages, while the app supplies the trusted verification result, choices, and endings. Deploy the updated callable before testing a new app build. Existing builds can still send just the scenario ID. The function requires a Firebase account and applies a server-side daily limit of 15 requests per account and 60 across the project. Both counters are in the server-managed `storyGenerationUsage` Firestore collection. Keep this collection inaccessible to client reads and writes in Firestore Rules. The function accesses it through the Admin SDK, so an existing deny-by-default ruleset needs no change. Limits reset at 00:00 UTC.

## Crashlytics

The iOS target uses the existing Firebase project for automatic crash reports. The last Xcode build phase uploads the dSYM files so Firebase can show Swift function names and source lines. The app adds no custom account identifiers or story content to crash reports.

To verify on an iPhone, install the **Debug** build from Xcode, stop the Xcode run, and open Atsparus from the Home Screen. Tap **Nustatymai → Diagnostika → Sukelti bandomąją strigtį** to terminate the app. Open Atsparus again with internet access so it can send the report, then check **Crashlytics** in the Firebase console. The test button is only compiled into Debug builds.

## Xcode file membership

The application source folder uses Xcode's file-system-synchronised group. New Swift files placed inside `Atsparus/` are picked up by that target. Keep standalone verification programs outside this source folder so their separate entry points are not compiled into the app.

Audio files are referenced explicitly through the Resources → Audio group and remain in the app's Copy Bundle Resources phase. The sound filenames used by `LessonFeedbackPlayer` are unchanged.

## Learning reminders

**Nustatymai → Pranešimai → Kasdienis priminimas** schedules a local notification each day at 19:00. The switch starts off. iOS permission applies per device. Each weekday has a message in `Atsparus/Data/Settings/LearningReminderMessages.swift`.

Guest preferences stay on the device. A signed-in preference is saved immediately on the device and synced to `users/{userID}/preferences/learningReminder`. Each device applies the account preference when the app next receives it. Local notifications can fire with the app closed. A preference change on another device is applied when this app reconnects and runs.

To enable account sync, in **Firebase Console → Firestore Database → Rules**, add the following match inside `match /databases/{database}/documents`. Keep the existing rules and click **Publish**.

```text
match /users/{userID}/preferences/learningReminder {
  allow get: if request.auth != null && request.auth.uid == userID;
  allow create, update: if request.auth != null
    && request.auth.uid == userID
    && request.resource.data.keys().hasOnly(['enabled'])
    && request.resource.data.enabled is bool;
}
```

## Account deletion

**Nustatymai → Paskyra → Ištrinti paskyrą** asks for confirmation. The user must be online and signed in. The callable deletes the account's Firestore profile, including progress and reminder preferences, and removes per-account AI usage counters before deleting the Firebase Authentication record. The initiating device signs out and clears its local account data and Firestore cache.

### Enable deletion in Firebase

1. In **Firestore Database → Rules**, add the helper below inside `match /databases/{database}/documents`. Add `&& accountCanWrite(userID)` to the existing completion and reminder preference write conditions. Keep the current ownership and field checks. Apply the guard to any other rule that allows writes under `users/{userID}`, since any matching allow rule can grant access. Keep `accountDeletionLocks` inaccessible to clients.

   ```text
   function accountCanWrite(userID) {
     let lock = /databases/$(database)/documents/accountDeletionLocks/$(userID);
     return !exists(lock) || get(lock).data.expiresAt <= request.time;
   }
   ```

2. In the Google Cloud console, open **Firestore → Time-to-live**, add a policy for collection group `accountDeletionLocks` and field `expiresAt`, and wait for it to become active. This removes temporary locks after their two-hour expiry. Firestore TTL deletion is asynchronous.
3. Deploy both functions from the updated repository root. In Cloud Shell, upload the updated `firebase.json` and `functions` folder first.

   ```sh
   npm --prefix functions install
   npx firebase-tools deploy --only functions:deleteAccount,functions:generatePracticeStory --project YOUR_FIREBASE_PROJECT_ID
   ```

Test with a disposable account. Create a completion and a reminder preference, then cancel the deletion prompt once and confirm it on the second attempt. Check that the app signs out, the Auth user and profile documents are gone, and another account's data is intact.

## Progress storage

- `ProgressStore` updates observable progress immediately and writes a local copy before submitting a Firebase write. `LocalProgressCache` stores completion IDs and pending upload IDs in a small versioned UserDefaults dictionary, separately for each Firebase UID and for guests.
- Firestore keeps using `users/{uid}/completions/{id}` with `{ "completed": true }`. Existing records and the existing rules remain compatible. No extra Firebase package or collection is needed.
- Firestore's default persistent offline queue retries when connectivity returns. The app also restores pending IDs after relaunch and resubmits idempotent writes. Network monitoring helps refresh the listener after reconnecting; a network connection alone is not treated as proof that the server accepted progress.
- Cached and server completions merge by union. Only a successful write callback or a server-confirmed document removes an ID from the pending queue. This is an additive completion model: reset/deletion is still an inactive placeholder.
- Guest work migrates from the previous guest key and is claimed once by the next signed-in account. The guest entry is then cleared alongside saving the account entry. Account progress is never copied to another account.
- `ProfileView` derives totals, per-unit progress, and achievements from the current catalogue. It is available in the signed-in Profile tab and through Settings → Mano progresas, including for guests. Home counters show completed lesson parts and unit stories.
- Unit stories count only on a successful ending. AI practice stays separate; it does not advance the curriculum. Counts represent unique completions, so reviews do not increase them repeatedly. Achievements are derived from completions and need no separate cloud records.
- Sync runs while the app is running. New sign-ins need a connection; an existing restored sign-in can keep learning offline. Removing the app removes its unsynced local progress.

### Manual offline check

1. Sign in and wait for **Progresas sinchronizuotas** in Profile or Settings.
2. Enable airplane mode, complete the next lesson part, and check that the map unlocks the next part and the profile totals update immediately.
3. Close and reopen the app while still offline. Confirm that the part stays completed and that pending records are reported.
4. Restore internet with the app open. Wait for **Progresas sinchronizuotas** and zero pending records. Verify the numeric completion document in Firebase, or sign in on another installation to check the same totals.
5. Sign out and use a different account. Its own saved progress should be shown. Guest work, if any, is transferred once to the next account that signs in.

The standalone verification harness is kept outside the app source in the Codex workspace under `outputs/offline-progress/`. It checks local migration, persistence across cache recreation, pending confirmations, merging, account separation, guest transfer, and catalogue-based summary totals. A full Xcode/device run is still required to verify Firebase delivery and the UI.
