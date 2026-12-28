# Decisions

## Published sources instead of AI commentary (28 Dec 2026)
- **No AI-written religious text.** Every sentence that explains the Quran is copied unchanged from a named published source. This replaces phases 5 and 8 of the first plan.
- **The old version is on the branch `legacy-ai-content`**, commit 8c50dc9. The brief asked for `legacy`, but git cannot create that name while older branches such as `legacy/main` exist.
- **Two content manifests.** Installed copies only read `manifest.json` with schema 1, so pack 20 lists every old file with no card in it, which makes them drop the cards. The new app reads `texts.json` with schema 2, refuses schema 1 everywhere, and deletes the old download folder when it starts.
- **Suggested acts from old lessons** stay in the database and in backups, because they are the user's record, but they are no longer shown. Notes written in a lesson are shown as before.
- **One edition per text.** Al-Mukhtasar in both languages comes from the Tafsir Center database: it is the publisher's own, marks the words of the ayah, and is the only place with the English. Al-Muyassar comes from QuranEnc.com 1.0.1. Every difference is in `docs/source-differences.md`; nothing was merged.
- **Cut texts are left out**, not repaired: "revelation" for six surahs and al-Baghawi on four ayahs stop at the size limit of a spreadsheet cell.
- **Equal words** show the published count only when the app can also find every place (76,284 of 77,425 words). Roots always can.
- **Longer tafsirs** are one file each, packed per surah, so the app checks one checksum and opens one surah at a time.
- **Roots** now come from the Tafsir Center, so the GPL word data is gone.
- **Similar ayahs** ignore pause signs and how words join, and mark a changed vowel. A run of words in more than 25 ayahs is a stock phrase and not listed.
- **Tajweed** keeps rule names, counts and colours. The explanations were ours, so they are gone (`docs/ai-text-audit.md`).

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
- **Phase 4 checks passed on 22 Dec 2026** (features, data rebuild without differences, secrets, no references, both builds with the folder renamed). The owner said yes on 23 Dec 2026 and the folder was deleted; its commits stay under the `legacy/*` branches.
- **Android emulator** `bayan_test` was created for this project; `spotter_android` belongs to another one.

## Landing page and reports
- **Plain static pages** built by one Node script from the app's bundled files, so the site shows exactly what the app shows. Pictures are captured from the real app by `tool/landing_media.sh`, with sample progress in a database that lives only in memory.
- **The home page scrolls through the app.** Five pinned scenes: a day of the living sky with Home at each prayer time, one whole lesson, a tree that grows, the other screens, a working tasbih. `landing/src/grove.mjs` is a port of the app's sky and tree painters, so change those in the app first. Pictures of a lesson change at once, because verse text is never animated. With reduced motion or without JavaScript every scene is an ordinary section that says the same.
- **`landing/config.json`** holds every value that depends on an account: site address, download links, Firebase keys. Empty links read "Coming soon". The Android link is meant to point outside Firebase Hosting (for example a release page), because the free plan may refuse APK files and has a monthly transfer limit.
- **Reports** use a fixed id made from surah, ayah, part, field and text, so the same report from the app and the site is stored once. The rules allow creating a valid report and nothing else.
- **Reports are untrusted text.** `tool/reports.dart` prints them last, as data, after the app's own checks. Nothing changes without the owner's approval.
- **Media addresses carry the file's hash**, because the files are cached for 30 days.

## Release builds
- **Android signing** reads `android/key.properties` (gitignored). Without it the APK is signed with the debug key and must not be published.

## Reading ayah by ayah
- **The reader opens on one ayah with its meaning** (the owner's request). Pages and scroll stay as choices, and a layout someone already picked is kept.
- **An ayah counts as read** after about a third of a second per word, between 3 and 20 seconds (`ReadRules`). One ayah makes the day active for the streak. It is not a step of the daily goal by itself: a page counts there, and in the khatma, once all its ayahs have been read, also over several days.
- **The database is at version 4**: `day_rows.ayahs`. Older databases and backups open with 0.
- **Tajweed colours are on by default in the reader** (the owner's request), in all three layouts, with the switch still in the reading options. Ayah by ayah, a coloured letter opens its rule as in lessons, so the bar below the ayah opens bookmark, note and share.


## Understanding screens
- **The ayah sheet has four tabs** (meaning, words, more, my notes) above the verse, so they stay in reach on the longest ayah.
- **"Understand" is on from the start when reading ayah by ayah** and off in pages and scroll, until the reader chooses. In pages it changes the page into a list, because a meaning cannot stand under an ayah inside a mushaf page.
- **Covering the differences** in the similar-ayah comparison also stops drawing the covered word: a long tail can reach past the tile.
- **Longer tafsirs are one file per work** with an index at the front, so one surah is read without opening the rest.

## Lesson from published texts
- **"Understood" is earned only by the check**: fewer than 3 slips when matching, and the right meaning at the first choice. It gives 5 points once, makes the day active, and is not a step of the daily goal. It never changes a review date, and a review rating never changes it.
- **The Arabic word meanings often name the word first** ("word: meaning"). In the matching exercise that opening is covered, not cut, and shown once the pair is found.
- **Options are fair by rule**: no two that are nearly the same, no word that stands twice with the same meaning, and no meaning of an ayah with the same words. Every one of the 6236 ayahs has at least one question in both languages (`test/understand_test.dart`).
- **The similar-ayah challenge** asks for the words where two ayahs part. For ayahs repeated word for word it asks what follows, which is where memory takes the wrong turn. A wrong choice is told where those words belong.
- **Reviews ask for the meaning** of ayahs not yet understood, and of the others at every second stage. The question comes after the rating, so it cannot change it.
- **The surah introduction** comes before the first lesson of a surah, once (`introSeen`).
- **A white flower** marks an understood ayah on the path and the tree. Olives still mean memorized.
- **Old suggested actions** stay in the database and in backups, and are no longer shown.
- **The database is at version 5** (`understood_rows`), backups at version 6. Older ones open.

## Reports and the text pack
- **A report is compared before it is read** (`tool/src/triage.dart`): with the checksum of what the reader saw, our own copy, and the checksum taken at import. It then stands under our bug, for the publisher, or ours to fix. Reports have a checksum only when they come from the app; without one, only our copy is compared, and the tool says so.
- **`hide` takes a text out of sight** until its publisher answers, and `show` brings it back. The text is not touched. The version rises, so the next pack carries the change.
- **The list for publishers has no contacts.** Contacts stay in `tool/cache/reports/open.json`.
- **The site builds the text pack** (`texts.json`, schema 2) from `assets/published`. The old `manifest.json` stays for installed copies of the old app: it points to a pack without a single card.

## Credits
- **One list for the app and the site**: `assets/published/sources.json` for the explanations, `assets/credits.json` for everything else.
- **Al-Mukhtasar is credited to a group of tafsir scholars, supervised by the Tafsir Center**, as the book card of the third edition says. The database's own text names the King Fahd Complex, which neither the book nor QuranEnc.com supports.
- **Rights are open questions, not settled ones.** They are listed in `docs/SOURCES.md` under "Before public release", among them the claim of Dar al-Mukhtasar on mokhtasr.com.

## Device tests
- **One navigator when the language changes.** The cross-fade kept two copies of the app for a moment, which broke the page stack. Only the new language fades in now (`test/status_bar_test.dart`).
- **Android test device** `bayan_test` was gone and was made again from the installed Android 37.2 image. It is slow, so the end-to-end test may take 20 minutes.
