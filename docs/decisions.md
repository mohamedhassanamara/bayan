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
