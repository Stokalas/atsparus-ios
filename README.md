# Atsparus

Atsparus is a Lithuanian-language iOS app for practising how to recognise phishing, scams, and other social-engineering attempts. It combines short lessons, branching SMS and email stories, and AI-assisted practice.

## How to run

1. On a Mac with Xcode 27.2, open `Atsparus.xcodeproj`. Let Xcode resolve the Swift packages on first open.
2. Select the **Atsparus** scheme and an iPhone simulator. Press **⌘R**. To run from Xcode on a physical iPhone, select the device and configure **Signing & Capabilities** with an authorised Apple developer team.
3. Start in **Mokytis** to try a lesson, or choose **Situacijos → Išbandyti paruoštą situaciją** to play a prepared story. Both work as a guest.

For **cloud story generation**, sign in under **Nustatymai**, then choose **Situacijos → Pradėti situaciją** while online. The included `GoogleService-Info.plist` points to the existing Firebase backend. The OpenAI API key is stored in Secret Manager.

For **on-device story generation**, use a compatible physical iPhone. While online, download the model under **Nustatymai → DI modelis įrenginyje**. Then disconnect and choose **Situacijos → Pradėti situaciją**.

## Project structure

| Location | Contents |
| --- | --- |
| [`Atsparus/App`](Atsparus/App) | App entry point, shared state, and tab navigation |
| [`Atsparus/Data`](Atsparus/Data) and [`Atsparus/Models`](Atsparus/Models) | Curriculum, authored content, story templates, and data types |
| [`Atsparus/Views`](Atsparus/Views) and [`Atsparus/ViewModels`](Atsparus/ViewModels) | SwiftUI screens, reusable SMS/email views, and practice state |
| [`Atsparus/Services`](Atsparus/Services) | Authentication, progress sync, AI generation, reminders, and feedback |
| [`functions`](functions) and [`firebase.json`](firebase.json) | Node.js 22 Firebase Cloud Functions and deployment configuration |
| [`Resources/Audio`](Resources/Audio) | Correct-answer and completion sounds |

## Main dependencies

- **SwiftUI and Observation** render the interface and update it as shared state changes.
- **Firebase Auth, Cloud Firestore, Cloud Functions, and Crashlytics** provide accounts, sync, backend calls, and crash reporting. **Google Sign-In** is an additional sign-in provider.
- **MLX Swift LM** runs the 4-bit Qwen3.5-2B model on device. The Hugging Face libraries handle model downloads and tokenisation. The **OpenAI Responses API** is called by the backend for online generation.

## How it works

- **Lessons and stories.** `LessonPlayerView` renders reusable lesson steps, including single-choice and select-all tasks. Each lesson node opens its next incomplete section. Authored and AI-assisted stories share `StoryPlayerView`.
- **Progress.** `ProgressStore` saves completions immediately in `UserDefaults`. For signed-in users, it syncs one Firestore document per completion under `users/{uid}/completions`. Local and remote IDs merge by union, and pending writes clear after server confirmation. Profile totals and achievements are derived from those records.
- **AI practice.** `NWPathMonitor` supplies connection status. Online, the app sends scenario and variation IDs to `generatePracticeStory`, which calls OpenAI and validates the result. Offline, the downloaded model runs on the iPhone. AI supplies story text and the app supplies the choices, outcomes, and teaching feedback.
- **Settings and accounts.** iOS schedules the opt-in 19:00 reminder locally, and Firestore syncs the preference for signed-in users. Confirmed account deletion calls `deleteAccount` to remove the Firebase account and associated data.

See the [developer guide](DEVELOPMENT.md) for backend deployment and verification steps.
