# why-stack · The full table, opened from the Why? card

*Branch `u/why-stack` · base `9dcbc08b`*

A missed Pronoun, Gender, Person or Number row's Why? card has a second button, *See the full table*. The table rises
from the bottom while the card shrinks to a strip over it. Where the two don't fit, the table takes the screen alone
and the card is there again on the way back.

![the stack](why-stack-shots/quiz-4-half-right-stack.png)

## What was built

| file | one line |
|---|---|
| `Features/Quiz/ParseAxis+Pronoun.swift` | `asksAboutThePronoun`: which rows get the button, each row written out. |
| `Features/Quiz/QuizPopUp.swift` | What is open over the question: `whyCard(axis)`, `tableOverWhyCard(axis, peek)`, `table(peek)`. One value on `QuizScreen`, where there were two. It is cleared when a question starts and when the quiz is left. |
| `Features/Quiz/QuizPopUpLayer.swift`, `QuizTablePeekSection.swift`, `QuizWhySection.swift` | Draw whichever is open. `QuizScreen.swift` is 367 lines. |
| `Features/Quiz/QuizModel+Why.swift`, `QuizModel+Types.swift` | `RowExplanation.fullTable`: the chart the sheet's own button opens, or nil for a row without the button. |
| `DesignSystem/Components/WhyCard.swift`, `WhyCardSize.swift` | The second button, and the card whole, as a strip, or hidden. |
| `DesignSystem/Components/WhyCardStrip.swift`, `WhyCardStripAnswer.swift`, `WhyCardContents+Strip.swift` | The strip, and its answers from either kind of card. |
| `DesignSystem/Components/WhyCardStackRoom.swift` | Whether the two fit, from the heights measured on the phone. No device is named. |
| `DesignSystem/Components/FullTablePeek.swift`, `FullTablePeekGround.swift`, `FullTablePeekSpacing.swift` | The table over a Why? card: it adds no second dimming, and it shrinks and grows the card in its own motion. |
| `DesignSystem/Components/WhyCardRightAnswer.swift` | `lead` is now `pronoun` and `particle`, because the strip needs the pronoun alone. |
| `DesignSystem/Gallery/WhyCardBench*.swift` | `why-card-table`, the card with the button. |

## Every sentence worded

| where | the words |
|---|---|
| The card's second button | See the full table |
| The table's button, when the card opened it | Back to the mistake |

The sheet's own Full table still says *Back to the question*.

## When the two fit

| screen | no note | one-line note (تُسَامِي) | two-line note (تُحَلَّيْنَ) |
|---|---|---|---|
| iPhone 17 Pro | both, the table's usual rows | both, rows closed up | both, rows closed up |
| iPhone 17 Pro, a strip of two lines | both, rows closed up | both, rows closed up | not drawn |
| iPhone SE size | table alone, whole | table alone, and it scrolls | table alone, and it scrolls |
| iPhone 17 Pro, text two steps up from the usual | table alone, whole | table alone, and it scrolls | table alone, and it scrolls |
| iPhone 17 Pro, the largest text | table alone, and it scrolls | table alone, and it scrolls | table alone, and it scrolls |

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| The rows close up for the strip. | Showing one at a time whenever the usual rows don't fit, which would be every table with a note on an iPhone 17 Pro. | `FullTablePeek.swift` |
| Under a strip the heading, note and grid also sit 24pt closer in all than the sheet's table does. | The sheet's spacing. With it, تُحَلَّيْنَ missed fitting on an iPhone 17 Pro by up to 23pt. | `FullTablePeekSpacing.swift` |
| A wrong pick's name is struck through on the strip as well as crossed. | The cross alone. Its chip behind is struck through. | `WhyCardStrip.swift` |
| A pick that is in the right column too gets only its ✓. | Naming it twice. | `WhyCardContents+Strip.swift` |
| The strip is not a button. A tap on it goes back, as a tap on the dimmed quiz does. | A strip that does nothing. | `FullTablePeek.swift` |

## Needs the owner

1. The two button labels are drafts.
2. Look at the closer spacing under a strip with a note (`mabni-note-stack.png`). The other way is one at a time for those words.

## Leaves for later

- `product-spec/screens/02-quiz.md` doesn't describe the button or the stack. I was asked not to touch that folder.

## Tests run

| command | result |
|---|---|
| `agent-app-test.sh` on `WhyCardStripTests`, `WhyCardStackRoomTests`, `QuizPopUpTests`, `ParseAxisAsksAboutThePronounTests`, `QuizCopyWhyCardTests`, `QuizModelWhyTests`, `WhyRightAnswersTests`, `FullTablePeekTests`, `FullTablePeekBenchTests`, `DesignSystemGalleryTests`, `QuizModelSplitDoerTests` | 45 tests in 11 suites passed |

By hand, in a real quiz on the agents' iPhone 17 Pro simulator, in light:

| what I did | what happened | picture |
|---|---|---|
| A wrong pick, then *See the full table* | The strip says ✕ you (m), ✓ I, and the table is whole under it. | `quiz-1-card`, `quiz-2-stack` |
| One of two right answers found | The strip says ✓ you (m), ＋ she, and both cells are outlined. | `quiz-3-…`, `quiz-4-…` |
| Two wrong picks | The strip takes two lines, the rows close up, and both still fit. | |
| Filmed the table rising | The card shrinks as the table rises. At first the card's text stayed behind while the card moved; fixed, and filmed again. | `quiz-5-table-rising` |
| *Back to the mistake*; a long drag down; a tap on the dimmed strip of screen at the top | Each brings the card back. A short drag springs back up. | `quiz-6-dragged-back`, `quiz-7-…` |
| *Got it*, the sheet's own Full table, *Back to the question*, *Continue* | As before, and question 2 opens with nothing over it. | `quiz-7-…` |
| The same with Reduce Motion on | The table and the card change at once, with no motion. | |

The notes, dark, SE size and largest text are drawn from the real quiz screen in a throwaway test, not driven by hand:
`mabni-note-*`, `other-moods-note-*`, `card-dark`.

## Not checked

- **VoiceOver was not turned on.** The code allows one modal at a time, sends VoiceOver to the table once it is up and back to
  the card after, and lets the escape gesture go back. Nobody has listened to it.
- A tap on the strip itself, and a drag while the table scrolls.
- The Gender, Person and Number cards were not seen on screen. A test checks that Gender's opens the sheet's table, and one
  checks that all three have the button.
- A two-line strip over the two-line mabnī note. Where that doesn't fit, the table shows alone.
- A phone in the hand.
- The whole app suite.
