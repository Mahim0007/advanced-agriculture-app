# Firebase Setup

The app runs in local mode without Firebase credentials. To connect a real
Firebase project, use the steps below.

## 1. Create Firebase Apps

Create a Firebase project, then add the platform apps you need:

- Web app for browser builds
- Android app with package `com.smartagri.smart_agri_app`
- iOS app with bundle id `com.smartagri.smartplant`

Enable Firestore in Native mode. Enable Anonymous Authentication if you want to
keep the bundled rules exactly as-is.

## 2. Provide Flutter Config

Recommended:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This creates `lib/firebase_options.dart`. You can then replace
`lib/data/firebase_options.dart` or update `lib/main.dart` to import the
generated file.

Current zero-secret option:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=your-api-key \
  --dart-define=FIREBASE_APP_ID=your-app-id \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id \
  --dart-define=FIREBASE_PROJECT_ID=your-project-id \
  --dart-define=FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com \
  --dart-define=FIREBASE_STORAGE_BUCKET=your-project.appspot.com
```

For VS Code, create `.env.json` beside `.env.example`:

```json
{
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_MESSAGING_SENDER_ID": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_AUTH_DOMAIN": "",
  "FIREBASE_STORAGE_BUCKET": ""
}
```

Then run `Smart Plant - Web Firebase`.

## 3. Deploy Rules

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

## 4. Seed Demo Farm

The demo document is represented in `seed/firestore_demo_seed.json`. Import it
with your preferred Firebase admin script or console tooling into:

```text
farms/demo-greenhouse
```

The app reads that farm id by default.
