# Sound map

All UI sounds come from two Tone.js synths copied from the prototype (`docs/spec/quranic_hifz_tadabbur_experience.html`, `initAudio()` and `playChime()`), implemented in `src/lib/sfx.ts` with the `tone` package.

| Synth | Settings (from the prototype) |
| --- | --- |
| PolySynth(Synth) | sine, envelope attack .04 / decay .3 / sustain .1 / release .8, volume -8 dB |
| MembraneSynth | pitchDecay .05, octaves 2, sine, envelope attack .001 / decay .2 / sustain .01 / release .2, volume -12 dB |

| Sound | Notes (tempo 120: 16n = .125 s, 8n = .25 s, 4n = .5 s, 2n = 1 s) | From the prototype? |
| --- | --- | --- |
| `tap` | MembraneSynth C3 16n | yes (`playChime('tap')`) |
| `correct` | PolySynth E5 8n @0, G#5 8n @.1, B5 4n @.2 | yes (`playChime('correct')`) |
| `complete` | PolySynth C5 8n @0, E5 8n @.15, G5 8n @.3, C6 2n @.45 | yes (`playChime('complete')`) |
| `wrong` | MembraneSynth G2 8n (one soft, low note; no buzzer) | no, built from the same synth |
| `stage` | PolySynth C5 8n @0, G5 4n @.12 (start of `complete`) | no, same synth and notes family |
| `bloom` | PolySynth E5 16n, G#5 16n @.08, B5 16n @.16, E6 4n @.24 (`correct` arpeggio, opened up) | no |
| `streak` | PolySynth C5 16n, G5 16n @.1, C6 4n @.2 | no |

| Event (`SfxEvent`) | Sound | Where it is triggered |
| --- | --- | --- |
| `tap` | tap | global click listener on buttons/links (`installGlobalSfx`, opt out with `data-no-sfx`) |
| `tilePlace` | tap | scramble tile placed (`stage-scramble.tsx`), fading word chosen (`fading.tsx`), test rebuild/fill/order selection (`placement-test.tsx`) |
| `tileRemove` | tap | placed tile removed (scramble, test) |
| `correct` | correct | scramble round solved, fading blank filled right, review rated "Got it" |
| `wrong` | wrong | wrong scramble tile / fading word, review rated "Needs more" |
| `stageComplete` | stage | lesson moves to the next stage, review rated "Partly" |
| `lessonComplete` | complete | completion screen (`complete.tsx`) |
| `testCorrect` | correct | placement test: right answer |
| `testWrong` | wrong | placement test: wrong answer (or hint used) |
| `testPassed` | complete | placement test passed / marked as known |
| `oliveBloom` | bloom | garden tree: an olive blooms for the first time |
| `streakUp` | streak | stats bar: today's first completion |

Behaviour: audio is created and `Tone.start()` is called on the first user gesture; the Tone module and synths are preloaded after the page loads, so the first tap has no delay. Settings has the on/off switch, a volume slider (master volume) and a "Sound test" with one button per sound. `tap`, `tilePlace` and `tileRemove` are skipped while a recitation plays; all other sounds are played at half level.
