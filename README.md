# StudyBuddy

A flashcard and study-tracking app for the **Education and Learning** area
(CW2, Flutter + Dart with a Firebase backend and offline support).

Students create **decks**, add **question/answer cards**, **study** them with a
flip animation, mark each card *Known* or *Again*, and follow their **progress**.
Everything keeps working without internet and syncs when the phone is back online.

## Features

| Area | What the app does |
|---|---|
| Accounts | Register, log in, log out, password reset (Firebase Authentication) |
| Decks | Create, view, edit, delete, search (full CRUD) |
| Cards | Create, view, edit, delete, search, "save and add another" (full CRUD) |
| Study mode | Shuffled session, flip animation, Got it / Again, results summary |
| Progress | Overall mastery ring, totals, progress bar for every deck |
| Offline | Reads and writes work offline, banner and cloud icons show sync state |
| Validation | Every form is validated with clear messages |
| Custom widget | `FlashCardWidget` (3D flip card) |
| State management | Provider with `ChangeNotifier` view models (MVVM) |
| Theme | Material 3, automatic light and dark mode |

## Project structure

```
lib/
  main.dart            start-up, Firebase and offline settings
  app.dart             providers and login/home switching
  core/                constants, validators, error messages, theme
  models/              Deck, FlashCard, StudyStats
  services/            AuthService, FirestoreService, ConnectivityService
  viewmodels/          Auth, Deck, Card, Study, Connectivity view models
  views/               screens (auth, decks, cards, study, dashboard, profile, home)
  widgets/             reusable widgets (FlashCardWidget, DeckTile, OfflineBanner ...)
test/                  unit and widget tests
docs/                  architecture diagrams, test cases, report outline
firestore.rules        Firestore security rules
```

See `docs/architecture.md` for the diagrams.

## How to run it (Android Studio)

This folder contains the Dart code and the project files. The `android/`
folder is created by Flutter on your computer in step 1.

**Needed:** Flutter SDK, Android Studio with the Flutter and Dart plugins,
an Android emulator or a phone, a Google account, Node.js (for the Firebase CLI).

### 1. Create the Android project files

Open a terminal in this folder (`studybuddy`) and run:

```bash
flutter create --project-name studybuddy --org com.yourname --platforms android .
git status
```

`flutter create` may replace a file that already exists. If `git status` shows
changes to `lib/`, `test/` or `pubspec.yaml`, undo them:

```bash
git checkout -- lib test pubspec.yaml
```

Then install the packages:

```bash
flutter pub get
```

### 2. Create your Firebase project

1. Go to https://console.firebase.google.com and create a project.
2. **Authentication** > Get started > turn on **Email/Password**.
3. **Firestore Database** > Create database (start in production mode).
4. In Firestore open the **Rules** tab, paste the contents of `firestore.rules`, and click **Publish**.

### 3. Connect the app to Firebase

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Choose your project and the **android** platform. This replaces
`lib/firebase_options.dart` and adds `android/app/google-services.json`.

### 4. Set the minimum Android version

Open `android/app/build.gradle` (or `build.gradle.kts`) and make sure
`minSdk` is at least **23**, for example `minSdk = 23`.

### 5. Run

Start an emulator (Android Studio > Device Manager) or plug in a phone, then:

```bash
flutter run
```

If the app shows **"Firebase setup required"**, step 3 was not finished.

### 6. Run the automated tests

```bash
flutter test
```

### 7. Build the release APK

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.
Install it on a phone and test it before you submit it.

## Testing the offline feature

1. Add a deck and a card while online.
2. Turn on airplane mode and add another card. The banner appears and the card shows a cloud icon.
3. Turn airplane mode off. After a few seconds the icon disappears and the card is in the Firebase console.

## Git

Make small commits as you work and push them to a **public** GitHub repository:

```bash
git remote add origin https://github.com/<your-user>/studybuddy.git
git push -u origin main
```

The history in this folder was created with the placeholder author
`Your Name <you@example.com>`. Set your own details for new commits:

```bash
git config user.name  "Your real name"
git config user.email "your@email.com"
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter pub get` reports a version conflict | Run `flutter pub upgrade --major-versions`, then `flutter pub get` |
| Build fails with "minSdkVersion" | Set `minSdk = 23` (step 4) |
| Build fails with Gradle or Kotlin version messages | Run `flutter upgrade`, then `flutter clean` and `flutter run` |
| "Missing or insufficient permissions" in the app | Publish `firestore.rules` (step 2.4) |
| Login says "No internet connection" | Sign in and register need the internet. After one login the app works offline. |
| Release APK cannot reach the internet | Check that `android/app/src/main/AndroidManifest.xml` has `<uses-permission android:name="android.permission.INTERNET"/>` |
