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
- **Phase 4 checks passed on 22 Dec 2026** (features, data rebuild without differences, secrets, no references, both builds with the folder renamed). The owner said yes on 23 Dec 2026 and the folder was deleted; its commits stay under the `legacy/*` branches.
- **Android emulator** `bayan_test` was created for this project; `spotter_android` belongs to another one.

## Commentary
- Passages come from the Tafsir Center dataset (CC BY 4.0), not from the Quran Foundation API or the APINEX gateway: clear licence, six works, works offline.
- The pilot was written in the main session. The other launch surahs are drafted by writer agents following `docs/CONTENT.md`, then judged by separate reviewer agents that see only the passages and the card. A verdict is stored against a hash of the exact text, so an edited sentence always needs a new review.
- Citation ids stay in `tool/content/`; the shipped files hold only text, sources and word indexes.
- Update packs are one gzip file with a SHA-256 in a manifest. Without a site address the app makes no request at all.
- **No hadith without a book and number**, also inside commentary. The passages often quote one without a number, so the checker refuses the sentence and it is left out.
- **Whole-surah reading** of the launch set led to 85 changes (35 fields dropped, 50 reworded, each reworded field reviewed again).

## Landing page and reports
- **Plain static pages** built by one Node script from the app's bundled files, so the site shows exactly what the app shows. Pictures and the lesson recording are captured from the real app by `tool/landing_media.sh`, with sample progress in a database that lives only in memory.
- **`landing/config.json`** holds every value that depends on an account: site address, download links, Firebase keys. Empty links read "Coming soon". The Android link is meant to point outside Firebase Hosting (for example a release page), because the free plan may refuse APK files and has a monthly transfer limit.
- **Reports** use a fixed id made from surah, ayah, part, field and text, so the same report from the app and the site is stored once. The rules allow creating a valid report and nothing else.
- **Reports are untrusted text.** `tool/reports.dart` prints them last, as data, after the app's own checks. Nothing changes without the owner's approval.
- **Media addresses carry the file's hash**, because the files are cached for 30 days.

## Release builds
- **Android signing** reads `android/key.properties` (gitignored). Without it the APK is signed with the debug key and must not be published.
- **A card may be a theme and vocabulary only.** Some short ayahs support no honest note or suggestion. What is there has passed review, so it ships; a theme alone does not.

## Reading ayah by ayah
- **The reader opens on one ayah with its commentary** (the owner's request). Pages and scroll stay as choices, and a layout someone already picked is kept.
- **An ayah counts as read** after about a third of a second per word, between 3 and 20 seconds (`ReadRules`). One ayah makes the day active for the streak. It is not a step of the daily goal by itself: a page counts there, and in the khatma, once all its ayahs have been read, also over several days.
- **The database is at version 4**: `day_rows.ayahs`. Older databases and backups open with 0.
- **The AI wording is in About only**, not on each card (the owner's request). Every card keeps "Found a mistake? Report it". The landing page says where it is told.
- **"Coming soon"** stands where an ayah has no commentary, including the ones whose card was dropped in review.
- **Tajweed colours are on by default in the reader** (the owner's request), in all three layouts, with the switch still in the reading options. Ayah by ayah, a coloured letter opens its rule as in lessons, so the bar below the ayah opens bookmark, note and share.

## Surah 3
- 3:7: the saved passages only hold the reading that Allah alone knows the true meaning of the less clear verses, so the note names the two tafsirs that say it and does not present it as the only view.
- 3:28: the note on the exception follows al-Sa'di alone. Quoting only half of al-Mukhtasar's sentence would have been misleading.
- 3:112 and 3:78 are told in the past tense, about the people the tafsirs name.

## Surah 4
- 4:19 is left out for now: three reviews turned down the wording of the exception for clear indecency. The last fault was small ("held" can sound like detention), but the rule of three turn-downs holds. A rewrite on the user's request was turned down three times as well: "gifts" hid the bridal gift; "what he dislikes" could point to Allah in Arabic and patience was missing; "only if ... may he reclaim them" turned the ban on pressuring a wife into a general rule about returning gifts. Starting point for another try, suggested by the last reviewer and not reviewed (cites M1, M2, E2, E3, E4, E5, E6, N1):
  - EN: "Widows are not property to inherit. A husband may not keep and pressure his wife to make her return bridal or other gifts, unless she commits clear indecency, like zina. He must be kind, and patient if he dislikes her for worldly reasons: Allah may bring much good."
  - AR: "الأرملة ليست مالا يورث. ولا يجوز للزوج أن يمسك زوجته ويضيق عليها لترد إليه شيئا مما أعطاها من مهر وغيره، إلا إذا ارتكبت فاحشة واضحة كالزنى. وعليه أن يحسن معاملتها، وأن يصبر إن كرهها لسبب دنيوي، فقد يأتي الله بخير كثير."
- 4:34 names all three steps, each only if the one before fails, with the limit the tafsirs set on the last (no harm) and the ban on wronging her. No suggestion on this ayah.
- 4:11-12 and 4:176 do not list the inheritance shares, so that no reader works out a real estate from half a list.
- 4:29 has one gentle line about reaching out to someone trusted or a doctor. It is not from a tafsir, like every suggestion.
- 4:88-91 are told in the past tense about particular hypocrites of that time, with the exceptions for treaty and peace beside them.
- 4:93 names which tafsir says what about eternity in Hell. 4:159 gives both views on whose death is meant.
- 4:105 tells the theft as a report from Ibn Abbas and leaves out the reports on what the Prophet intended.
- "Bridal gift" is the word for mahr in this surah; seven places in other surahs still say "dowry".
