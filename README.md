# Office Cricket League

A private, offline-friendly live cricket scoring app for our office team.
Not published to the Play Store — installed directly via APK shared on WhatsApp.

## Status: Module 1 of 6 complete

| Module | Status | Contents |
|---|---|---|
| 1 | ✅ Done | Project scaffold, Firebase setup, Auth, Player Management (full CRUD), theme, CI/APK pipeline |
| 2 | ⏳ Next | Team Generator, Match Setup, Toss |
| 3 | ⏳ | Live Scoring engine |
| 4 | ⏳ | Stats engine, Match Result, History |
| 5 | ⏳ | Career stats, Leaderboards, Dashboard, Player Profile |
| 6 | ⏳ | Notifications, Search, Settings/Backup/Export |

---

## 1. One-time project setup

### A. Install Flutter
Download from https://docs.flutter.dev/get-started/install and run:
```bash
flutter doctor
```
Fix anything it flags (Android SDK / licenses especially — run `flutter doctor --android-licenses`).

### B. Create your Firebase project
1. Go to https://console.firebase.google.com → "Add project" → name it (e.g. `office-cricket-league`).
2. Enable **Authentication** → Sign-in method → Email/Password.
3. Enable **Cloud Firestore** → start in production mode (rules are provided in `firestore.rules`).
4. Enable **Storage**.

### C. Connect this project to your Firebase project
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
Pick your Firebase project when prompted, select Android (and iOS if you ever need it).
This **overwrites** `lib/firebase_options.dart` with your real keys — the file in this
repo right now is a non-functional placeholder.

### D. Deploy security rules
```bash
npm install -g firebase-tools
firebase login
firebase init firestore   # point it at firestore.rules in this repo
firebase deploy --only firestore:rules
```

### E. Install dependencies
```bash
flutter pub get
```

### F. Create your Admin account (one-time)
Run the app once (`flutter run`), and temporarily call
`registerAdmin(email: ..., password: ..., displayName: ...)` from a debug
button — or simplest: add yourself directly in Firebase Console → Authentication
(create the user), then add a matching document in Firestore at
`users/{that-uid}` with `role: "admin"`. After that, you sign in normally
through the app's Login screen.

---

## 2. Running locally during development
```bash
flutter run
```

## 3. Getting an APK without touching Android Studio (recommended)

This repo includes `.github/workflows/build_apk.yml`. Once you push this
project to a GitHub repository:

1. Push your code: `git push origin main`.
2. GitHub Actions automatically builds a **release APK** and publishes it
   as a **GitHub Release** with the APK attached.
3. Go to your repo's **Releases** tab → copy the `.apk` link → share it on
   WhatsApp.
4. On a teammate's phone: open the link → download → tap the APK → if prompted,
   allow "Install from unknown sources" for the browser/file app → Install.

Every future `git push` automatically produces a brand-new dated release with
a fresh APK — exactly the "every update = new APK + download link" workflow
you asked for, with zero local Android build setup required.

### If you'd rather build the APK locally instead:
```bash
flutter build apk --release
```
Output lands at `build/app/outputs/flutter-apk/app-release.apk` — share that
file directly.

---

## Architecture

Clean Architecture, three layers per feature:
```
lib/features/<feature>/
  domain/         <- pure Dart, zero Firebase imports. The "rules" of the feature.
    entities/     <- plain data classes (e.g. Player)
    repositories/ <- abstract interfaces
    usecases/     <- business logic operations (added as features need them)
  data/           <- Firebase-aware implementations of the domain interfaces
    models/       <- Firestore (de)serialization
    repositories/
  presentation/   <- everything Flutter-UI related
    providers/    <- Riverpod state management
    pages/
    widgets/
```
**Why this matters for you long-term:** the Live Scoring engine (Module 3) is
the most complex part of this app. Because Player Management already follows
this pattern, Module 3 can be built and tested independently, then wired in,
without risking breakage to Auth or Players.

State management: **Riverpod** (chosen over Provider/Bloc for this app because
of its compile-safe dependency graph — handy given how interlinked match →
innings → balls → stats → leaderboards will get from Module 3 onward).

## Database
See `firestore_schema.md` for the complete schema — including collections
not yet built in code, specified now so nothing needs restructuring later.

## Theming
Material 3, single seed-color system (`lib/core/theme/app_theme.dart`) —
change two color constants and the whole app (light + dark) re-themes itself.
