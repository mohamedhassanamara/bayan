# Bayan

A Flutter app (iOS and Android) for memorizing and understanding the Quran, one ayah at a time. English and Arabic.

- `PROGRESS.md`: where the work stands and the next action
- `docs/DESIGN.md`, `docs/decisions.md`: how it looks and why it is built this way
- `docs/SOURCES.md`: every data source, its terms, and what to settle before a public release
- `docs/CONTENT.md`: how the AI-written commentary is written and checked
- `docs/RELEASE.md`: signing, Firebase, landing page, content packs

## Run

```bash
flutter run
```

Pick the device when asked. For an iPhone, open `ios/Runner.xcworkspace` once and choose your team (see `docs/RELEASE.md`).

## Check

```bash
flutter test
```

```bash
flutter test integration_test/app_test.dart -d <device id>
```

The end-to-end test clears Bayan's data on that device.

## Rebuild the bundled data

```bash
dart run tool/build_data.dart
```
