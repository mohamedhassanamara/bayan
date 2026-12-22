# Bayan design

## Concept: a grove under a living sky
Three materials, each with one meaning.

- **Sky is time.** One painted sky follows the real prayer times. It appears only on Home (header) and Garden. It is the only place where colours blend into each other.
- **Grove is memory.** Every ayah learned is an olive. The Learn path is an olive branch, its nodes are olives, and the same tree is what grows in the Garden.
- **Paper is the text.** Quran text sits on plain cream with generous space. No borders around verses, no ornaments, nothing moving.

## Colour
| Token | Light | Dark | Use |
|---|---|---|---|
| page | #FDFCF8 | #0F1B14 | background |
| card | #F6F2E8 | #172A1F | grouped content |
| raised | #FFFFFF | #1D3426 | tiles, sheets |
| line | #E6DFCF | #2F4A39 | hairlines |
| ink | #193326 | #F5EFDC | text |
| inkSoft | #56685D | #BDB7A0 | secondary text, at least 4.5:1 |
| primary | #193326 | #8FCBA5 | the one main action |
| onPrimary | #FDFCF8 | #0F1B14 | |
| progress | #277C57 | #5DB585 | progress, done, correct |
| gold | #D49B24 | #E5B54A | mastered olives, streak, celebration only |
| goldInk | #845606 | #F0CC78 | gold text |
| clay | #A84A32 | #E58B72 | wrong tile, delete |

Gold appears only when something was earned.

## Type
Plus Jakarta Sans (Latin), IBM Plex Sans Arabic (Arabic UI), Amiri Quran (verses only).
Display 32/38 bold, Title 22/28 bold, Heading 17/24 bold, Body 16/24, Label 14/20 medium, Small 13/18. Nothing under 13. Arabic UI lines are 1.55 high. Verse sizes 26, 30, 36, 42 with a line height of 2.1.

## Shape and space
4-point grid, screen margin 20. Radii: tile 14, card 20, sheet 28, buttons are pills. No shadows except on a lifted tile and a floating player.

## Layout rules
1. One focal point and one filled button per screen.
2. A list of the same thing is one surface with hairlines, never a stack of separate cards.
3. Numbers that matter are large and alone.
4. An empty state says what will be here and offers the action that fills it.

## Components
BayanButton (filled, soft, text), Pressable, Panel, RowItem, Pill, OliveNode, ProgressBar and Ring, WordTile, VerseText, Sheet, CountUp, Segmented, SkyView, TreeView, Toast, Stepper.

## Motion
- Press: scale to 0.97 in 90 ms, spring back.
- State change: 280 ms, ease-out-cubic. Small change: 160 ms. Large (route, tree growth): 520 ms.
- Springs for tiles: stiffness 420, damping 30, mass 1.
- Entrances stagger by 40 ms, at most six items, and only on first view.
- Everything can be interrupted. No moment holds the learner longer than 1.6 s.
- Verse text never moves, fades in pieces or scales. Highlight is a colour behind the word.
- Reduced motion: movement becomes a 120 ms cross-fade; particles, sway and drift stop.

| Moment | What happens |
|---|---|
| Stage complete | a leaf unrolls along the step bar |
| Lesson complete | the branch grows and one olive swells into place |
| Streak extended | the sun disc rises one notch |
| Olive blooming | bud, fill, a single glint |
| Tasbih target | the ring of beads closes and lets out one ripple |
| Prayer marked | the prayer's light travels along the day arc |

## Words
Short, warm, exact. Never guilt: "2 reviews are ready", not "You are behind".
