# Legacy web app: feature and rule inventory (parity spec)

Source: `_legacy_web/` at branch `legacy/backup/pre-mobile-worktree`. Screens: `docs/legacy/screens/`.
Status: `[ ]` open, `[x]` ported (where), `[-]` deliberately dropped (reason). Phase 4 requires no `[ ]` lines.

## A. Data
- [x] A1 Quran text: Tanzil Uthmani, copied byte for byte, 6,236 ayahs. Basmala cut from verse 1 of 2-114 except 9 by removing the exact text of 1:1; 95:1 and 97:1 differ from 1:1 in mark order only, so the first four words are cut after their letters are confirmed equal. 1:1 is the basmala and keeps it. **(lib/domain/quran/text.dart, test/quran_integrity_test.dart)**
- [x] A2 Words: split on single spaces; a token with no Arabic letter (waqf sign, sajdah sign) attaches to the PRECEDING word, separator kept, so `words.join(" ")` equals the source. **(lib/domain/quran/text.dart, test/quran_integrity_test.dart)**
- [x] A3 Clusters: base character plus combining marks U+064B-065F, 0670, 06D6-06ED, 200C, 200D, 0610-061A. Own implementation, not platform graphemes, so indexes are stable. **(lib/domain/quran/text.dart, test/quran_integrity_test.dart)**
- [x] A4 Rejoin proof for all ayahs: words, clusters, tiles, fading masks, tajweed runs, timings. **(lib/domain/quran/text.dart, test/quran_integrity_test.dart)**
- [x] A5 Tajweed spans `{k category, c source class, f:[word,cluster], t:[word,cluster]}` inclusive, may cross words, from alquran.cloud `quran-tajweed` aligned by letters (LCS). Nested tags flattened, inner wins. 166 ayahs differ by a letter, 32:3 has malformed markup and stays uncoloured. A span never shifts silently. **(lib/domain/tajweed/tajweed.dart, tool/build_data.dart)**
- [x] A6 Class to category: m madd6; o madd45; p maddPermitted; n maddNatural; g f c a w i ghunna; u d b s l h silent; q qalqalah. tafkheemRaa has no source tag, so no verse is coloured with it. **(lib/domain/tajweed/tajweed.dart, tool/build_data.dart)**
- [x] A7 Per-class rule text EN/AR (name, counts, mechanism, mistake), 18 classes including `r`. **(assets/tajweed/{rules,colors,examples}.json)**
- [x] A8 Eight colours: sampled base for legends, reading shades per theme with contrast >= 3:1 on the verse surface and hue within 8 degrees of base. **(assets/tajweed/{rules,colors,examples}.json)**
- [x] A9 Up to 10 example verses per class, spread over the Quran. **(assets/tajweed/{rules,colors,examples}.json)**
- [x] A10 Word info `[root, lemma, English gloss]`; missing for 2:181, 8:6, 13:37, 37:130 (segmentation differs). **(tool/build_data.dart, assets/, test/quran_integrity_test.dart)**
- [x] A11 Translation: Saheeh International, footnote markers stripped. **(tool/build_data.dart, assets/, test/quran_integrity_test.dart)**
- [x] A12 Units: surahs 1-77 by Rub' (Tanzil hizb quarters) clipped to the surah; fragments under 8 ayahs merge into the previous unit (the next for the first fragment); ids `rub_NN`. Surahs 78-114 are one unit, id = surah number. **(tool/build_data.dart, assets/, test/quran_integrity_test.dart)**
- [x] A13 Surah names: Arabic, transliteration (primary Latin name), English meaning (subtitle only), Meccan/Medinan, ayah count, juz of first ayah. **(tool/build_data.dart, assets/, test/quran_integrity_test.dart)**
- [x] A14 Word timings per reciter: flat `[from,to]` ms per word, kept only when count matches, positions run 1..n and times do not overlap (Husary 6,204, Alafasy 6,195, Minshawi 6,187 ayahs). Otherwise no highlight. **(tool/build_data.dart, assets/, test/quran_integrity_test.dart)**

## B. Course and map
- [x] B1 Course order: 1, 114, 113, ... 2, one constant. **(lib/domain/course.dart)**
- [x] B2 Surah status: done (all learned), active (some learned), available (previous in course done, or first), locked (soft). **(lib/domain/course.dart)**
- [ ] B3 Node kinds: mastered (gold), done, active (label "Ayah n"), in progress (ring), available, locked.
- [ ] B4 Juz' banner whenever the juz' changes; juz' 30 is named "Juz' 'Amma".
- [ ] B5 Winding position `sin(k*0.85)*amplitude`; solid connector between done nodes, dotted after.
- [ ] B6 Review node after the active node when reviews are due, with count.
- [ ] B7 Soft lock sheet: start anyway, take the test, not now.
- [ ] B8 Continue = first unfinished ayah in course order.
- [ ] B9 Course switcher list with status chips; jump to a surah.
- [ ] B10 Unit list for chunked surahs with more than one unit: state mastered / in progress / ready / later, progress x/y, due count, test link. A chunked surah with one unit skips it.
- [ ] B11 Ayah path inside one unit: one node per ayah, soft locks, continue, "I know this".
- [ ] B12 Tajweed focus: most frequent category of the next ayah; "silent" only wins when nothing else is tagged.
- [ ] B13 Last opened unit is remembered.
- [ ] B14 Windowed rendering (only visible nodes are built).
- [ ] B15 Friendly not-found page for a bad surah, unit or ayah.
- [ ] B16 Suggest a review first when more than 3 weak ayahs are due.

## C. Lesson (5 stages, step bar, play button in the header)
- [ ] C1 Stage 1: verse with tajweed toggle and underline toggle, legend of categories present, translation, commentary fields, vocabulary pager (word, lemma, root, meaning; card vocabulary overrides dataset).
- [ ] C2 No card: a generic reflection question picked by `(surah*31+ayah) % 4`.
- [ ] C3 Placeholders `{{ayah:S:A:from-to}}` (0-based, inclusive) resolved from the Quran text at render time.
- [ ] C4 Text falls back to the other language when one is missing.
- [ ] C5 Tajweed rule sheet: rule names, counts, colour, example word with only that rule coloured, previous/next occurrence in the ayah, mechanism, common mistake; tapped span stays highlighted.
- [ ] C6 Stage 2 scramble rounds: up to 8 words is one round; longer splits into ceil(n/8) near-equal parts, cut moved to a waqf sign within one word when both sides keep 4 or more.
- [x] C7 Tiles are identified by word index. Shuffle: mulberry32 seeded `surah*100003+ayah*131+round*7+17`, never equal to the answer. **(lib/domain/quran/, test/domain_legacy_parity_test.dart)**
- [ ] C8 A wrong tile is refused, counts a slip, soft message. Removing a placed tile takes back the tiles after it. Hint highlights the next tile. Clear. Drag and tap.
- [ ] C9 Records slips and seconds.
- [x] C10 Stage 3 fading 25/50/75/100%. Masks deterministic per ayah (seed `surah*7919+ayah*104729+12345`), nested, at least one word; hidden count = round(n*level/100). **(lib/domain/quran/, test/domain_legacy_parity_test.dart)**
- [ ] C11 25-75%: fill blanks from a word bank; identical words are interchangeable; tap a blank to choose it, else first empty. 100%: recite, reveal, self-rate.
- [ ] C12 Auto rating for a fill level: no mistakes = good, else hesitant. Repeat level, step back.
- [ ] C13 Stage 4: reciter, speed 0.75/1/1.25, repeats 1/3/5/10/infinite, pause between repeats = clip length / speed x factor (0-3, default 1).
- [ ] C14 Word follow-along: last word that has started; none before the first word; stays on the last word. Background highlight only, no motion.
- [ ] C15 Tap a word to play from it.
- [ ] C16 Loop a phrase: pick first and last word; the range is one repetition.
- [ ] C17 One shared player; starting something stops the rest. Retry on error.
- [ ] C18 Record yourself: real level meter, playback, no scoring, no upload, not stored.
- [ ] C19 Stage 5: choose one of five prayers (optional), tick actions (card actions, else 3 defaults), journal note.
- [ ] C20 Completion: bloom, Nur gained, streak, daily goal, first review date, level-up, next ayah.
- [ ] C21 Leave confirmation; the web app saved only on finish.
- [ ] C22 Repeating a learned ayah keeps its schedule and first learned date.

## D. Reviews
- [x] D1 Intervals 2, 7, 14, 30 days, then doubling to a cap of 180. **(lib/domain/srs.dart)**
- [x] D2 good: stage+1, next interval, weak cleared. hesitant: same stage, same interval again, weak kept. missed: stage-2 (min 0), due tomorrow, weak, lapse+1, "tested" status ends. **(lib/domain/srs.dart)**
- [x] D3 Late reviews schedule from the review day. **(lib/domain/srs.dart)**
- [x] D4 Mastered: not weak and (stage >= 4 or known by test). **(lib/domain/srs.dart)**
- [x] D5 Review level: weak 50%, stage 0 50%, stage 1 75%, stage 2+ 100%. **(lib/domain/srs.dart)**
- [x] D6 Due list: oldest due first, then numeric key. **(lib/domain/srs.dart)**
- [ ] D7 Session of up to 5, queue fixed at start, always ends in a self-rating, feedback with days until next.
- [ ] D8 History kept per ayah (last 40 entries).

## E. Placement test
- [x] E1 Up to 10 questions: all ayahs when 10 or fewer, else evenly spaced including first and last. **(lib/domain/placement.dart)**
- [x] E2 Types rotate next / rebuild / fill / order (order only for scopes of 4+); ayahs over 16 words only get "next". **(lib/domain/placement.dart)**
- [x] E3 Next: 3 distractors, never the stem, never text equal to the stem or answer, no duplicates; similar length and same first word preferred; last ayah asks for the previous one. **(lib/domain/placement.dart)**
- [x] E4 Rebuild: previous ayah as cue; bank has all words plus at least as many distractors from the nearest ayahs. **(lib/domain/placement.dart)**
- [x] E5 Fill: 50-75% hidden, as many distractors as blanks. **(lib/domain/placement.dart)**
- [x] E6 Order: 4 consecutive ayahs, never shown already in order; identical texts interchangeable. **(lib/domain/placement.dart)**
- [x] E7 Exact grading, first attempt only, hint counts as missed. **(lib/domain/placement.dart)**
- [x] E8 Pass when misses <= floor(10% of questions). **(lib/domain/placement.dart)**
- [ ] E9 Pass marks every ayah in scope as tested: stage 0, due in 3 days, mastered; next good review lands on 7 days. Ayahs already mastered through lessons are left alone. No Nur, not an active day.
- [ ] E10 Fail changes nothing except the stored attempt; lists missed ayahs; retake uses new questions.
- [ ] E11 Skip and mark as known, with confirmation.
- [ ] E12 Chunked surahs are tested unit by unit, with "test the next unit".
- [x] E13 Same seed gives the same questions. **(lib/domain/placement.dart)**

## F. Points, streak, badges
- [ ] F1 Nur: lesson 20 plus 3 per fading level; review 10 / 5 / 2; first activity of the day 5.
- [x] F2 Levels at 0, 100, 250, 450, 700, 1000, 1400, 1900, 2500, 3200, 4000, 5000, then every 1000. **(lib/domain/)**
- [ ] F3 Level-up shown once.
- [ ] F4 Badges: first ayah, first surah, 7-day streak, 30-day streak, 100 ayahs, Juz' 'Amma, first test-out; stamped with the day.
- [x] F5 Streak: a missed day is a rest day while fewer than 2 were used in the last 14 days; rest days keep but do not add; today never breaks it. **(lib/domain/)**
- [x] F6 Days are local `YYYY-MM-DD`, arithmetic in UTC so daylight saving cannot add or lose a day. **(lib/domain/)**
- [ ] F7 Daily goal counts lessons and reviews (1, 2, 3, 5 or 10); test-outs do not count.
- [ ] F8 Stats: streak, best, last 7 days (done / rest / open), rest days left, goal, level, mastered, surahs done, badges.

## G. Garden
- [x] G1 One olive tree per surah, deterministic layout (golden-angle spiral), stable as progress changes. **(lib/domain/orchard.dart)**
- [x] G2 One olive per ayah up to 40 ayahs; above that one per unit when there are at least 4 units, else ten even groups. **(lib/domain/orchard.dart)**
- [ ] G3 Olive states: empty, learned bud, partly mastered fill (groups), golden when all mastered.
- [x] G4 Foliage 4 to 10 clusters, scale 0.62 to 1.0 with mastery. **(lib/domain/orchard.dart)**
- [ ] G5 Bloom plays once per olive; seen ids are stored.
- [ ] G6 Tap an olive: ayah card (text, translation, listen, state, last review, journal) or the group's ayahs.
- [ ] G7 Orchard overview of all 114 in course order using the same tree.
- [ ] G8 Sway and shimmer, off under reduced motion.

## H. Tajweed academy
- [ ] H1 Legend of eight categories with a page each: rules, examples with audio, quiz of up to 5 questions with 4 options.
- [ ] H2 Qalqalah page: letters, three strengths, how to; yes/no letter quiz, negatives are qalqalah letters with a vowel, no shaddah, not tagged.
- [ ] H3 Tafkheem page says the source marks no verse with it.

## I. Sounds
- [ ] I1 PolySynth sine A .04 D .3 S .1 R .8 at -8 dB: correct E5 8n@0 G#5 8n@.1 B5 4n@.2; complete C5 8n@0 E5 8n@.15 G5 8n@.3 C6 2n@.45; stage C5 8n@0 G5 4n@.12; bloom E5 16n@0 G#5 16n@.08 B5 16n@.16 E6 4n@.24; streak C5 16n@0 G5 16n@.1 C6 4n@.2.
- [ ] I2 MembraneSynth pitchDecay .05, octaves 2, sine, A .001 D .2 S .01 R .2 at -12 dB: tap C3 16n; wrong G2 8n. (16n .125 s, 8n .25 s, 4n .5 s, 2n 1 s)
- [ ] I3 On/off, volume (default 70%), sound test. The web app only softened sounds during recitation; the new app keeps them silent.

## J. Settings and data
- [ ] J1 Language EN/AR with RTL; theme light (default) / dark / system.
- [ ] J2 Default reciter, speed, repeats, pause; tajweed on by default; underline on; reading size S/M/L/XL.
- [ ] J3 Export and import progress JSON; schema versions 1-4 migrate; newer versions are refused; damaged files are refused with a message and never overwrite.
- [ ] J4 Reset with confirmation. Damaged local data is backed up before starting clean.
- [ ] J5 About page: method and sources.

## K. Content tooling
- [ ] K1 Storage: `NNN.json` for 78-114; `NNN/manifest.json` plus `rub_NN.json` for 1-77; schema_version 1.
- [ ] K2 Validation errors: verse-text fields, 5+ consecutive Quran words outside a placeholder (letters only), word_index or ayah out of range, units that do not cover the surah, file or id mismatches, unsupported schema, malformed root. Warnings: root differs from corpus, empty ayahs, unit boundaries differ.
- [-] K3 Feed tool: paste an AI reply, extract JSON, match vocabulary, merge, undo; CLI and dev page. **(dropped: replaced by the cited content engine, phase 5)**
- [-] K4 Grounded-summary benchmark for the earlier model. **(dropped: that model is no longer used; phase 5 checks replace it)**
- [-] K5 Existing commentary cards for 69-114. **(dropped: the brief says all commentary is regenerated)**
