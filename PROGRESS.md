# Progress

**Next action:** settle "Before public release" in `docs/SOURCES.md`, first the rights in Al-Mukhtasar. Pushing to `main` publishes the site.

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
Replaced by "Published sources" below. The old version is on the branch `legacy-ai-content`.

## Phase 6: full test pass
- [x] Unit, widget and screenshot tests; names, tap sizes and contrast checked on every screen (light, dark, both languages)
- [x] End-to-end test: iOS simulator, Android emulator, Android in airplane mode
- [x] Release APK (debug key) and release iOS build (unsigned)
- [x] Release app walked as a new user on Android: status bar icons fixed
- [ ] Not possible here: real phones (qibla, sounds by ear, signing), see the README and `docs/RELEASE.md`

## Phase 7: landing page and reports
- [x] Site in both languages with real captures, report form, rules tested in the emulator, `tool/reports.dart`
- [x] `docs/RELEASE.md` with the deploy commands. Nothing is deployed

## Published sources (replaces phases 5 and 8)
- [x] 0 State saved: commit 8c50dc9, branch `legacy-ai-content`
- [x] 1 AI cards, pipeline, labels and unsourced explanations removed; empty pack 20 for older app versions; `docs/ai-text-audit.md`
- [x] 2 Published data imported: `tool/import_sources.dart`, inspection, differences, word alignment; similar ayahs and check questions proven over all 6236 ayahs
- [x] 3 Ayah sheet, surah introduction, Understand switch, similar ayahs
- [x] 4 Lesson and reviews without written commentary, `understood` apart from memorized, database version 5
- [x] 5 Design pass with screenshots
- [x] 6 Reports and landing page
- [x] 7 Credits
- [x] 8 Tests and final checks
