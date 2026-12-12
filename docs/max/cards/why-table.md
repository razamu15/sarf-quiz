# why-table · Full table shows one chart, and says what it leaves out

*Branch `u/why-table` · base `f0edc66c`*

A هُنَّ or أَنْتُنَّ present is one word in all three moods, so its Full table is always the marfūʿ chart, with a tinted
line saying so. A second line covers a word like تُسَامِي, whose other right pronouns are in a chart that isn't shown.
Both work wherever the peek opens: the quiz sheet, Results *See the table*, and a History question.

## What was built

| file | one line |
|---|---|
| `Features/Quiz/QuizModel+Sheet.swift` | `fullTableChart(of:)` picks the chart, by `PronounSlot.mudariEndingClass`. `WordSpec` is untouched. |
| `Features/Quiz/QuizModel+Types.swift` | `FullTableChart` gains `otherMoods`, a required argument. |
| `Features/Quiz/FullTableNote.swift` | The note as data: `mabniPresent(slot, word)`, `sameWordInOtherMoods(slots, word, moods)`. |
| `Features/Quiz/QuizPeekModel+Note.swift`, `QuizPeekModel.swift` | `QuizPeekModel.note`, nil when the chart says everything. Worked out with the conjugation service. |
| `Features/Quiz/QuizCopy+FullTableNote.swift` | The sentences. |
| `DesignSystem/Components/FullTablePeekNote.swift` | The line: the outlined cells' tint and an info icon. |
| `DesignSystem/Components/ParadigmGridRowRoom.swift`, `ParadigmGrid.swift` | `standard` or `tight` rows. Tight gives back 65pt over five rows; the text stays the same size. |
| `DesignSystem/Components/FullTablePeek.swift` | Takes `note`. Uses tight rows where standard ones don't fit, then scrolls, with the button always in view. |
| `DesignSystem/Gallery/FullTablePeekBench.swift` | `peek-mabni` and `peek-other-moods`, each also `-night` and `-largest`. |
| `QuizScreen`, `ResultsScreen`, `HistoryQuestionScreen` | Pass the note. |

## Every sentence worded

| when | the words |
|---|---|
| An outlined cell is a هُنَّ or أَنْتُنَّ present | أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm. |
| The marfūʿ chart, and أَنْتِ is right too | أَنْتِ is تُسَامِي too, in manṣūb and majzūm. |
| The manṣūb or majzūm chart, and هِيَ and أَنْتَ are right too | هِيَ and أَنْتَ are تُسَامِي too, in marfūʿ. |

The second and third name only the moods the question marks right.

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| No Iʿrāb row but a Pronoun row: every mood counts for the second note. | No note. But أَنْتِ would be marked right on the card and missing from the chart, unexplained. | `QuizModel+Sheet.swift` |
| No Iʿrāb row and Gender, Person and Number rows: only marfūʿ counts. | Every mood. From the marfūʿ chart, هِيَ and أَنْتَ already account for every chip أَنْتِ has, so nothing on the card shows she was a reading. | `QuizModel+Sheet.swift` |
| The mabnī line names all three moods, even in a quiz of marfūʿ only. | Naming only the quiz's moods. The line is about the word. | `QuizCopy+FullTableNote.swift` |
| The mabnī note comes first. | Two notes. The sweep below found no word that needs both. | `QuizPeekModel+Note.swift` |
| The rows close up to make room on an iPhone 17 Pro. | Smaller type, or a shorter sentence, which alone did not free enough. | `FullTablePeek.swift` |
| While the panel scrolls, only its grab bar drags it down. | Dragging from anywhere, which would fight the scrolling. | `FullTablePeek.swift` |

## Needs the owner

1. The three sentences are drafts.
2. The first two choices above, for a quiz that doesn't ask iʿrāb.

## Leaves for later

- `product-spec/screens/02-quiz.md` (*Full table*) doesn't describe the marfūʿ rule, the note or the scrolling yet.
- `FUTURE FIX, one English list` (`QuizCopy+FullTableNote.swift`): Stats joins names in a private copy of the same function.
- At the largest text the grid's cells and lines don't line up, and مُخَاطَب is cut short. It was so before this unit, and
  there is already a `FUTURE FIX` for it.

## Tests run

| command | result |
|---|---|
| `agent-app-test.sh` on 23 suites: the grid, the peek, its chart, note and wording, the quiz sheet, Results, History, the gallery | 156 passed |
| The same on three peek suites, after a last edit to comments only | 8 passed |

**Scratch sweep** (not committed): every present word of the reference set (38,346) and the imported lexicon (459,900).
Only the two تُسَامِي patterns in the table above need the second note. No word needs both notes, and the pronouns in one
note always share the same moods, which the code has a `precondition` for.

**By hand**: the agents' simulator at a large accessibility size, in a running quiz. The table opened, scrolled to its
last row, and went away on a drag of its grab bar. That chart had no note. This was driven with `simctl` and the simulator
tool under the agents' lock, not through the three `agent-*` scripts. The text size was put back afterwards.

## Screenshots (`why-table-shots/`)

Drawn in a window of each phone's size by a scratch test, not taken from a running quiz.

- iPhone 17 Pro: `mabni-pro`, `mabni-pro-dark`, `mabni-pro-twoline` (a heading on two lines), `moods-marfu`,
  `moods-mansub`, each of those two also `-dark`, and `none-pro`. All fit without scrolling.
- Largest text: `mabni-pro-ax5`, `mabni-pro-ax5-dark`, `moods-pro-ax5`, `mabni-se-ax5`. These scroll.
- iPhone SE size: `mabni-se`, `none-se`. These scroll. Before, the button and the grab bar were cut off.

`mabni-pro-twoline` pairs another verb's heading with تُحَلَّيْنَ's chart, to test the height only.

## Not checked

- A note in a running quiz, Results or History by hand. Their models are tested and the drawn peek is shot on its own.
- VoiceOver.
- The peek stacked under the Why card.
