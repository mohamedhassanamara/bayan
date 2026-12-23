# How the commentary is made

Quran text never appears here except through `{S:A:from-to}` quotes, which the app fills from the Tanzil text by word index.

1. **Gather.** `python3 -I tool/build_passages.py` cuts six tafsirs into numbered sentences in `tool/cache/passages/` (never shipped): M al-Mukhtasar, E its English translation, N al-Muyassar, S al-Sa'di, B al-Baghawi, K Ibn Kathir, T al-Tabari.
2. **Write**, only from those sentences. `dart run tool/content.dart passages 114`, then `write 114 file`.
3. **Check with code.** `check` must be clean before anyone reviews.
4. **Check with a fresh reviewer** who sees only the packet: `packet 114`, reviewer answers into `tool/cache/review/114.json`, `record 114`.
5. **Fix** what was turned down, at most twice, or `drop` it. Never lower the bar for coverage.
6. **Finish.** `finish 114` ships accepted fields, writes `docs/content/114.md` and the ledger. Commit per surah.

`status` and `next` say where things stand. A verdict belongs to one exact text; changing a word needs a new verdict.

## Writing a card

Short form, one line per field: `head | English | Arabic`.

```
@4
theme M1,N1 | ... | ...            required; the meaning of the verse, one or two sentences
note B1,S2 | ... | ...             one insight about a word, order or meaning; leave out if the passages give none
similar K5 | ... | ...             only when a passage itself links this verse to another verse, reading or occasion
reflection <theme | ... | ...      an open question; "<theme" or "<note" names the claim it follows from
action <theme | ... | ...          one small thing to do today; leave out if none fits naturally
prayer <theme | ... | ...          something for the moment of reciting this in prayer; leave out if forced
vocab 2 M2 | gloss | gloss         word index as printed by `passages`; 1 to 4 useful words
drop note                          removes a field
```

Rules
- Every factual sentence must be fully supported by the cited sentences. If a detail is not there, it does not go in, even when you know it is true. Cite at least two different works per card.
- Where the passages give several opinions, say so ("one explanation", "also reported"); never present one as settled. Do not state weak or strange reports (animals, creatures, disputed stories) as fact; usually leave them out.
- Translate the sense, not the wording. No verse text of three words or more in Arabic outside a `{S:A:f-t}` quote. No scholar's name unless it is in the cited sentence and helps.
- Reflection, action and prayer are suggestions. They must follow from the claim, promise no reward or ruling, assume nothing bad about the reader, and never shame or frighten. Vary them: not every action is "say X"; include people, work, study, nature, generosity, patience. Do not start neighbouring questions the same way.
- Verses about punishment: say plainly what the verse says, keep suggestions about hope, repentance and care.
- Plain, warm, short English. Natural modern Arabic, not a word-for-word copy of the English, saying exactly the same thing. Digits 0-9. No long dashes. No "powerful", "profound", "journey".
- No hadith: the passages rarely give book and number, so do not quote or paraphrase what the Prophet, peace be upon him, said or used to do. What happened to him in the occasion of a verse may be told when the tafsirs tell it.
- Learned from the pilot: attribute disputed views in both languages ("one explanation", "مما قيل"). Do not add your own conclusion to a reported explanation. Use the same strength in both languages (fear is خوف, not awe). A vocabulary gloss gives the basic meaning of the printed word first, in both languages, then at most a short addition. If a word's sense is disputed, say "here". In the Arabic, avoid literal copies of English idioms. Do not put "today" in every action, and do not mention "every rak'ah" more than once in a surah.
- Do not rank views ("most", "the clearest") unless a cited sentence does. Do not soften or generalise what a sentence says about unbelief, worship or punishment: keep its scope. Reflections are open questions that never presume a failing ("Has anyone...", not "Whom did you..."). Actions and prayer lines never state a religious rule or merit. A gloss covers only the printed word, not its neighbours (the word after "not" is glossed without "not"), and is a complete phrase.
- Arabic is unvowelled, so avoid words that read two ways.
- Prophets and people keep their Arabic names in English too: Ibrahim, Musa, Isa, Maryam, Nuh, Lut, Yusuf, Dawud, Sulayman, Yunus. Places keep their usual English names (Madinah, Makkah, Egypt).
- A ruling is told with its conditions and who it is about, and is never advice on the reader's own case.
- Limits in English words: theme 48, note 55, similar 50, reflection 45, action 30, prayer 30, vocab 14.

## Reviewing

The reviewer sees the packet and nothing else, and answers with a JSON list, one object per field in the packet:
`{"ayah":4,"field":"theme","verdict":"supported","id":"M1","quote":"exact words copied from that sentence","why":""}`
- Facts (theme, note, similar, vocabN): `supported` only when every part is in the cited sentences; else `partly` or `unsupported` with the reason. Also `partly` when Arabic and English differ in meaning, when a disputed point is given as settled, or when the vocabulary gloss does not fit the printed word. `quote` is a short run of consecutive words copied from the passage `id`.
- Suggestions (reflection, action, prayer): `follows`, or `misleading` when it does not follow from the claim, the languages differ, it could mislead about belief or practice, or it shames. No quote needed.
