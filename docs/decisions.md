# Decisions

- **Tanzil export without the rub sign.** The default export writes the quarter mark as a separate token before 199 verses, which would become its own "word". Pause and sajdah signs are kept; the quarter mark is drawn from metadata.
- **Core words.** A pause sign stays attached to the word before it. Comparisons, tiles and word banks use the word without the sign; the verse itself always shows it.
- **Pause signs are never coloured** by a tajweed span that crosses a word boundary.
- **Placement tests over 15 ayahs are split** into near-equal parts, also inside a Rub' and for surahs 78-114.
- **Old git history** is kept as local `legacy/*` branches. They contain the old commentary; do not push them to a public repository.
- **The web project's uncommitted work** was saved in its own repository on `backup/pre-mobile-worktree`.
- **`_legacy_web/` holds things the brief did not mention**: two Firebase config files for a different app, ignored benchmark data, feed backups. Raise before deleting.
- **Bundle id** `app.bayan.bayan` is a placeholder and can change until the first store upload.
- **Sounds are silent during recitation** (the web app only softened them).
- **Timings and translation** were reused from the web project's validated cache instead of being downloaded again.
- **Normal digits (0-9) in Arabic too**, everywhere, asked for by the owner. The ayah marker is drawn by the app for the same reason: the font's own marker only takes Arabic-Indic digits.
- **Compass**: own small native bridge (magnetic heading) plus declination worked out in Dart. The package tried first reported -1 on iOS without location permission.
- **Reminders** are rebuilt from scratch on every change: at most 59, prayers first, 30 days ahead, the last one asks to open the app.
- **Tasbih phrases** are cut from the cited hadith; Bukhari 843 replaced 6318, whose wording differs.
- **First activity points** go to the first lesson or review of a day. Reading earns none and no longer uses them up.
- **Content layout**: one JSON per surah (78-114) or per part, keyed by ayah, without manifests: the part bounds come from the bundled index. `tool/src/content_files.dart` refuses anything malformed.
- **Phase 4 checks passed on 22 Dec 2026** (features, data rebuild without differences, secrets, no references, both builds with the folder renamed). The folder waits for the owner's word because it also holds files the brief did not mention.
- **Android emulator** `bayan_test` was created for this project; `spotter_android` belongs to another one.

## Commentary
- Passages come from the Tafsir Center dataset (CC BY 4.0), not from the Quran Foundation API or the APINEX gateway: clear licence, six works, works offline.
- The pilot was written in the main session. The other launch surahs are drafted by writer agents following `docs/CONTENT.md`, then judged by separate reviewer agents that see only the passages and the card. A verdict is stored against a hash of the exact text, so an edited sentence always needs a new review.
- Citation ids stay in `tool/content/`; the shipped files hold only text, sources and word indexes.
- Update packs are one gzip file with a SHA-256 in a manifest. Without a site address the app makes no request at all.
