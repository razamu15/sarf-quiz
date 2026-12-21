# Unit `parts`: the design-system pieces the new screens share

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-parts`, branch `u/nsf-parts`.
Read `docs/max/NSF_BRIEF.md` first, then look at every picture in `docs/max/nsf/mocks/` and at how the existing
components in `ios/Awzan/DesignSystem/Components/` and their gallery pages (`DesignSystem/Gallery/`) are written.

Four units build screens on these next, at the same time, so each piece must be finished: both appearances, the
largest text size, VoiceOver labels, a preview and a gallery page. Every piece takes plain values (strings, bools,
closures). None imports SarfQuiz or knows what coverage is.

## The pieces

| Piece | What it draws | Where it is used |
|---|---|---|
| `ExampleWordsRow` | up to three Arabic words in a row, each in its own light box (كَتَبَ كَتَبَا كَتَبُوا); a plain variant with no boxes | the lists, Home's card, Practice's cards, the sheet |
| `TopicCard` | a bordered card: a name (The past), its term in Latin and Arabic (māḍī مَاضٍ), an `ExampleWordsRow` under it, and one trailing accessory: a tick that toggles the card, an Add button, or none | the beginner's list (tick), the sheet (Add), Home and Practice (none) |
| `TickRow` | one row of a list: a tick or an empty circle, a name, an optional small second line (with iʿrāb), and trailing either an Arabic word or a muted word (Included). A fixed row shows its tick muted and does not toggle. A row can instead be a navigation row: name, value, chevron (Forms · Form I ›) | the intermediate and advanced lists |
| `TickSection` | a bordered card with a heading row (title; optionally an "All" tick that selects all; optionally a fold chevron or a text link such as Customize ›), an optional one-line summary under the heading (Past · Present · Command · Passive), and rows inside when unfolded. Also a two-column grid layout for short rows (I فَعَلَ … X اِسْتَفْعَلَ) | the intermediate and advanced lists |
| `LevelCard` | a selectable card: a name (Beginner), an Arabic word at the trailing edge (كَتَبَ), and a sentence under them; the picked one is outlined as the app's other single-selects are | the level question |
| `NotCoveredYetRow` | one muted closed line at the foot of a card: "Not covered yet · 6 tables ›", the whole row a button | Practice's cards |

Reuse what exists: the card border and radius Practice's `DisclosureCard` uses, the `Chip` and pill styles, the
type styles and `Midad` tokens. Look for an existing tick, checkbox or selected-row mark before drawing a new one.
If an existing component already does one of these jobs, extend or reuse it and say so on your card.

## Proof

A gallery page for each piece, registered the way the other pages are, and a screenshot of each in light and dark
(`agent-gallery-shot.sh`) plus one at the largest text size. Look at every screenshot before you report; an Arabic
word must never be clipped, and a long English name must wrap, not truncate.

## Done when

The six pieces are in `DesignSystem/Components/`, the app builds, the gallery shows each, and your final message
gives every initialiser exactly as written, so the screen units can be told what to call.
