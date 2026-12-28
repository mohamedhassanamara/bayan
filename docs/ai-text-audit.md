# Religious text written by AI: what was found and what happened to it

Checked on 28 Dec 2026: interface strings in both languages, all bundled data, notification and widget copy, the landing page. The old wording is on the branch `legacy-ai-content`.

## Removed
| Where | What it was | Now |
|---|---|---|
| `assets/commentary/`, content packs, landing sample card | AI commentary: meaning, notes on words, reflections, suggested acts | Published texts, or nothing |
| `assets/tajweed/rules.json`: "how to say it" and "common slip" for 18 rules, both languages | Explanations of recitation without a source | Dropped. Rule names, counts and colours stay |
| Tajweed academy: the five echo letters, "three strengths" and "how to do it" of qalqalah | Same | Dropped |
| Lesson, last step: three default acts and one per card | Suggested acts | Four neutral questions, no suggestion |
| Lesson: "Which word stays with you, and why?" and three others | Reflection questions, unused | Removed, replaced by the neutral questions |
| Khatma finished: "May it be accepted." / «تقبّل الله منك» | A duaa without a reference | "Khatma complete." |
| Adhkar finished: "May Allah accept it from you." / «تقبل الله منك.» | A duaa without a reference | "You have gone through all of them." |
| Morning and evening adhkar reminders: "Begin the day with remembrance" | An encouragement written by us | "Your morning adhkar are here when you want them" |
| About, landing page: "Commentary is written with AI" | A statement that is no longer true | "Bayan does not write its own explanations of the Quran" |

## Kept, with its source
| Text | Source |
|---|---|
| Duaa and adhkar, their occasions, translations and numbers | `tool/build_duas.py` cuts them out of published datasets and compares each with the hadith it cites |
| Tasbih phrases | Cut from the cited hadith, with book and number |
| Tajweed colour of each letter | alquran.cloud tajweed edition, mapped by index |
| English surah names, place of revelation | `tool/sources/surah-names.json`, Tanzil metadata |
| Translation and English word glosses | Saheeh International and the word data of the Quran Foundation |

## Kept: interface words that explain nothing
- Tajweed rule names, counts and colour names.
- The greeting «السلام عليكم» on the first screen.
- Prayer names, "Prostration ayah", "Last third of the night" (a calculated time).
- The reminder "Al-Kahf on Friday". It names a surah and a day, gives no reason and promises no reward. It has no reference in the app, so the owner may prefer to remove it.
- "Ask a qualified teacher to hear your recitation."
