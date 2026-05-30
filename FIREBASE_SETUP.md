# Firebase Setup Guide

## Prerequisites
- Google account
- FlutterFire CLI: `dart pub global activate flutterfire_cli`
- Firebase CLI: `npm install -g firebase-tools`

---

## Step 1 — Create Firebase Project

1. Go to https://console.firebase.google.com
2. Click **Add project** → name it `gridnflow-snake` (or similar)
3. Enable **Google Analytics** when prompted → select or create a GA account

---

## Step 2 — Register Android App

1. In Firebase Console → **Project settings** → **Add app** → Android
2. Android package name: `com.gridnflow.snake_game`
3. Download `google-services.json`
4. Place it at: `android/app/google-services.json`
   > ⚠️ This file is in `.gitignore` — never commit it.

---

## Step 3 — Enable Google Services plugin

`android/build.gradle.kts` — add to `plugins` block:
```kotlin
id("com.google.gms.google-services") version "4.4.2" apply false
```

`android/app/build.gradle.kts` — add to `plugins` block:
```kotlin
id("com.google.gms.google-services")
```

---

## Step 4 — Run FlutterFire configure

```bash
firebase login
flutterfire configure --project=<your-firebase-project-id>
```

This generates `lib/firebase_options.dart` automatically.
> ⚠️ `lib/firebase_options.dart` is in `.gitignore` — never commit it.

---

## Step 5 — Initialize Firebase in main.dart

Uncomment the Firebase init block in `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // ... rest of init
}
```

---

## Step 6 — Verify Analytics

Run the app and open **Firebase Console → Analytics → DebugView** to confirm events are flowing.

```bash
flutter run -d emulator-5554
```
