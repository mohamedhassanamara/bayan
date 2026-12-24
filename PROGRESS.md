# Progress

**Next action:** surahs 2 and 3 are done, and 4 except 4:19 (first text and a full rewrite were each turned down three times; try again only when the user says so, starting from the wording in docs/decisions.md). The user goes upwards, one surah at a time: wait until they name the next one (5). `tool/content.dart next` still counts down from 24, so choose the units yourself (`5/rub_01` ...); process in `tool/review/README.md`.

## Phase 0: migrate
- [x] 0.1 Audit of the web project
- [x] 0.2 `docs/legacy/FEATURES.md`, 59 screenshots
- [x] 0.3 Web project moved to `_legacy_web/`, Flutter app at the root
- [x] 0.4 Data copied, secrets moved to `tool/.env`
- [x] 0.5 Old commentary not imported
- [x] 0.6 Tanzil text with pause marks, derived data rebuilt (0 differences to the web app's spans and words)
- [x] 0.7 No `progress-export.json` in the folder; import is still ported as J3 in phase 2

## Phase 1: foundation and design system
- [x] 1.1 Packages, structure, l10n, Drift database, asset loaders
- [x] 1.2 `docs/DESIGN.md`, tokens, themes
- [x] 1.3 Components, gallery, golden screenshots
- [x] 1.4 Living sky painter
- [x] 1.5 Sound render script

## Phase 2: core features
- [x] 2.1 Shell and Home  - [x] 2.2 Learn map and units  - [x] 2.3 Five-stage lesson
- [x] 2.4 Reviews  - [x] 2.5 Placement test  - [x] 2.6 Audio (background, downloads)
- [x] 2.7 Read mode  - [x] 2.8 Garden  - [x] 2.9 Tajweed academy
- [x] 2.10 Settings, export/import  - [x] 2.11 Onboarding
- [x] The Report button opens the report form

## Phase 3: daily tools
- [x] 3.1 Prayer times  - [x] 3.2 Qibla  - [x] 3.3 Tasbih  - [x] 3.4 Duaa  - [x] 3.5 Reminders  - [x] 3.6 Widgets
- [x] Seen on the iOS simulator: notification arrives and opens its page, widget, tasbih, adhkar
- [x] Seen on the Android emulator (AVD `bayan_test`): onboarding, full lesson, kill and resume, recitation, notification, alarms after a reboot

## Phase 4: remove `_legacy_web/`
- [x] all five conditions checked (22 Dec 2026)
- [x] `_legacy_web/` deleted on 23 Dec 2026 with the owner's yes. Its git history stays in this repo under `legacy/*` branches

## Phase 5: content engine
- [x] 5.1 Tool, checks, ledger  - [x] 5.2 Pilot (1, 112, 113, 114, 67:1-5)  - [x] 5.3 Surahs 111 to 78  - [x] 5.4 Content packs
- [x] Whole-surah reading of 1, 67:1-5 and 78 to 114; `docs/content/N.md` for each

## Phase 6: full test pass
- [x] Unit, widget and screenshot tests; names, tap sizes and contrast checked on every screen (light, dark, both languages)
- [x] End-to-end test: iOS simulator, Android emulator, Android in airplane mode
- [x] Release APK (debug key) and release iOS build (unsigned)
- [x] Release app walked as a new user on Android: status bar icons fixed
- [ ] Not possible here: real phones (qibla, sounds by ear, signing), see the README and `docs/RELEASE.md`

## Phase 7: landing page and reports
- [x] Site in both languages with real captures, report form, rules tested in the emulator, `tool/reports.dart`
- [x] `docs/RELEASE.md` with the deploy commands. Nothing is deployed

## Phase 8: remaining content (77 back to 2)
Per unit (`dart run tool/content.dart next`): write from passages, `check` clean, `packet`, a fresh reviewer writes `tool/cache/review/<unit>.json`, `record`, fix at most twice or `drop`, whole-surah reading, `finish`, commit. New long surahs need their folder under `assets:` in `pubspec.yaml`. Then `dart run tool/build_pack.dart --bump` and rebuild the site.
- [x] 67 to 77 (416 ayahs), reviewed, read whole, shipped in content pack 3
- Process, briefs and helpers: `tool/review/README.md`. Drafts of a batch in progress stay uncommitted in `tool/content/` until the surah ships
- [x] 50 to 66 (611 ayahs), reviewed, read whole, shipped in content pack 4
- [x] 39 to 49 (572 ayahs), reviewed, read whole, shipped in content pack 5
- [x] 38 (88 ayahs), drafted by another model, reviewed again and corrected. Shipped in content pack 6
- [x] 37 (182 ayahs), reviewed, read whole, shipped in content pack 6
- [x] 36 (83 ayahs), reviewed, read whole, shipped in content pack 7
- [x] 35 (45 ayahs), reviewed, read whole, shipped in content pack 8
- [x] 34 (54 ayahs), reviewed, read whole, shipped in content pack 9
- [x] 33 (73 ayahs), reviewed, read whole, shipped in content pack 10
- [x] 32, 31, 30 (124 ayahs), reviewed, read whole, shipped in content pack 11
- [x] 29, 28 (157 ayahs), reviewed, read whole, shipped in content pack 12
- [x] 27, 26 (318 of 320 ayahs), reviewed, read whole, shipped in content pack 13. 27:42 and 26:198 show the general lesson: their theme was turned down three times and dropped
- [x] 25 (77 ayahs), drafts from another model, reviewed again in full (84 of 479 fields corrected), shipped in content pack 14
- [x] 2 (all 286 ayahs), content packs 15 and 16. 107 of 1434 fields corrected after the first review, then rechecked; read whole once. 2:184 and 2:196 failed three times and were rewritten from scratch, shorter, at the user's request; both passed
- [x] 3 (all 200 ayahs), content pack 17. 57 of 1055 fields corrected after the first review; read whole once (57 edits), then rechecked twice until all passed
- [x] 4 (175 of 176 ayahs), content pack 18. 53 of 975 fields corrected after the first review; read whole once (36 edits), then rechecked. 4:19 left out: its main text, and then a full rewrite, were each turned down three times (how to word the exception about holding a wife back in marriage)
- [ ] 5 to 24 (2186 ayahs), one surah at a time when the user asks

## Reading with commentary
- [x] Reader opens ayah by ayah with commentary, suggestions and word meanings; pages and scroll stay in the reading options
- [x] Ayahs read count for the streak; a page finished ayah by ayah counts for the goal and the khatma
- [x] "Coming soon" where there is no commentary; AI wording only in About, reporting stays on every card
- [x] Tajweed colours on in the reader; a coloured letter opens its rule: see `dart run tool/content.dart status`
