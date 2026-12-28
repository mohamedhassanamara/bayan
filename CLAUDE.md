# Bayan

Flutter app (iOS, Android) for memorizing and understanding the Quran. Read `PROGRESS.md` first: the next action is at the top.

## Rules that never bend
1. Quran text comes only from the Tanzil file, by verse index, unmodified. Never type, regenerate or "fix" it. `test/quran_integrity_test.dart` proves every derived piece rejoins to the source for all 6,236 ayahs.
2. Duaa, adhkar and hadith come from a published dataset with book and number. No reference, no item.
3. Every sentence that explains the Quran is copied from a named published source, unchanged. No AI may write, summarize, translate, shorten or correct it, in any language, and that includes you. No source for an ayah: show nothing. Arabic only: show Arabic with the "Arabic only" label. Never show a score, check or status the app did not compute, and never say a scholar or publisher reviewed or endorses the app.
4. Secrets live only in `tool/.env` (gitignored). Never bundle, print, log or commit them.
5. Adab: no guilt or shame copy, no animation of verse text (static highlight colour is fine), no verse text in notifications.
6. Location stays on the device.

## Layout
- `lib/domain/` pure Dart, no Flutter imports. Every tunable number is in `config.dart`.
- `lib/data/` Drift database, repositories, asset loaders. `lib/services/` audio, notifications, location, sounds.
- `lib/design/` tokens and shared widgets. `lib/features/<name>/` screens. `lib/l10n/` ARB files (en, ar).
- `assets/published/` published texts with their source records, written only by `tool/import_sources.dart`. Never edit them by hand: `test/published_test.dart` recomputes every checksum.
- `tool/` data pipeline. `tool/sources/` committed inputs, `tool/cache/` ignored.
- `landing/` static site. `docs/` DESIGN, decisions, SOURCES, legacy parity.

## Conventions
- Material lives in its own package: `import 'package:material_ui/material_ui.dart'`.
- All UI strings in ARB files, both languages. Domain dates are local `YYYY-MM-DD` strings.
- Compare words with `coreWords` (pause signs are attached to words but are not part of them).

- Always normal digits (0-9), in Arabic too, everywhere in the app. Never Arabic-Indic digits. Only a published text keeps the digits its source printed.

## Commands
- `dart run tool/build_data.dart` rebuild bundled data
- `dart run tool/import_sources.dart` rebuild the published texts (`--fetch` downloads the raw files first)
- `dart run tool/build_similar.dart` rebuild the similar ayahs
- `dart run tool/reports.dart pull` read issue reports
- `dart run build_runner build` Drift code, `flutter gen-l10n` strings
- `flutter test`, `dart analyze`
