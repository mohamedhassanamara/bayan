# Releasing Bayan

Nothing here has been run against a real account. Settle "To confirm" and "Conflicts" in `docs/SOURCES.md` first.

## 1. Firebase (once)
1. Create a project on the free Spark plan at https://console.firebase.google.com and add a Web app, an Android app and an iOS app, all with the id `app.bayan.bayan` for the last two.
2. Turn on Firestore (production mode, a region near your readers) and Hosting.
3. App Check: reCAPTCHA Enterprise for the web app, Play Integrity for Android, App Attest with DeviceCheck for iOS. Turn on enforcement for Firestore after the first reports arrive.
4. Fill `landing/config.json`: `site`, and in `firebase` the `project`, `apiKey`, `appId` and `recaptchaKey` of the web app. These identify the project and are public by design; they are not secrets.

## 2. Landing page

The tests start the Firestore emulator, which needs Java 21. The `firebase` command is the Firebase CLI.

```bash
cd landing && npm test && npm run build
```

```bash
cd landing && firebase login
```

```bash
cd landing && firebase deploy --only firestore:rules,hosting --project YOUR_PROJECT_ID
```

After changing `config.json` (a store link, for example), build and deploy again.

GitHub Pages: `.github/workflows/landing.yml` builds and publishes the page on every push to `main` that changes it or its data. It takes the site address from the Pages settings, not from `config.json`. Pages ignores the headers in `firebase.json`. **So a push publishes the site, with the text pack and the longer tafsirs.** Settle "Before public release" in `docs/SOURCES.md` before pushing, or turn the workflow off.

## 3. App builds

The app gets its Firebase values and the site address at build time. Without them it still works: reports wait on the phone and no text updates are looked for. Put them in a file outside git, for example `tool/release.env`:

```
BAYAN_SITE=https://your-site
BAYAN_FIREBASE_PROJECT=
BAYAN_FIREBASE_API_KEY=
BAYAN_FIREBASE_SENDER=
BAYAN_FIREBASE_APP_ID=
```

`BAYAN_FIREBASE_API_KEY` and `BAYAN_FIREBASE_APP_ID` differ between Android and iOS, so keep one file for each.

### Android
Create a key once, keep it and its password safe (losing it means you cannot update the app):

```bash
keytool -genkey -v -keystore ~/bayan-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias bayan
```

Write `android/key.properties` (gitignored) with `storeFile` (full path), `storePassword`, `keyAlias`, `keyPassword`. Then:

```bash
flutter build apk --release --split-per-abi --dart-define-from-file=tool/release.android.env
```

The APKs are in `build/app/outputs/flutter-apk/`. `arm64-v8a` fits almost every phone. Put it on a release page and set `androidUrl` in `landing/config.json`.

### iPhone
1. Open `ios/Runner.xcworkspace`. For the targets **Runner** and **BayanWidgets**, choose your team under Signing & Capabilities.
2. Both need the App Group `group.app.bayan.bayan`. If that name is taken, pick another and change it in the two `.entitlements` files, `ios/BayanWidgets/BayanWidgets.swift` and `lib/services/home_widgets.dart`.
3. On your own phone:

```bash
flutter run --release
```

4. For the App Store or TestFlight:

```bash
flutter build ipa --release --dart-define-from-file=tool/release.ios.env
```

## 4. Newer editions of the texts without an app release

```bash
dart run tool/import_sources.dart --fetch --bump
```

Then build and deploy the landing page. The app looks for a newer pack, checks its SHA-256 and swaps it in whole.

## 5. Reading reports
Create a service account with the role Cloud Datastore User, save its key **outside** this folder, and set `BAYAN_FIREBASE_PROJECT` and `BAYAN_SERVICE_ACCOUNT` (the path to the key) in `tool/.env`.

```bash
dart run tool/reports.dart pull
```

It compares each reported text with the original and sorts the reports: our bug, for the publisher, ours to fix. `tool/cache/reports/for-publishers.md` holds what to send to each publisher, without anyone's contact. Never edit a published text.

To take a text out of sight until its publisher answers (`show` brings it back), then build and deploy the landing page:

```bash
dart run tool/reports.dart hide mukhtasar-ar 2:158
```

```bash
dart run tool/reports.dart resolve REFERENCE fixed "what changed"
```
