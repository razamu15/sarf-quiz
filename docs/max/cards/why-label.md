# why-label · The button says Explain, and the docs follow the review

*Branch `u/why-label` · base `629e001a`*

The missed row's button said Why? while the sheet's tab said See why. The button now says **Explain**. The docs hold the
owner's eight decisions from the review.

## What was built

| file | one line |
|---|---|
| `Features/Quiz/QuizCopy+WhyCard.swift` | `QuizCopy.why` is "Explain". |
| `Features/Quiz/Guide/QuizGuideWording.swift` | The callout on the first missed row. |
| `Services/Settings/SettingsTable.swift` | The More row's label. Its id, `whyButtons`, is as it was. |
| `DesignSystem/Components/AxisGroup.swift` | Where a row's name and the button don't fit side by side, the button goes under the name. |
| Ten other files | Comments that said "Why? button" say "Explain button". |

VoiceOver reads the button's own word, so it has no label of its own to change. The welcome screen doesn't name the button.

**Docs:** spec D-106 to D-113; ledger D146 to D153; Q-22 answered but for more than one wrong chip; new Q-28 (an unlisted
Form I) and Q-29 (what heads the right column over two right answers). Also `02-quiz.md`, `05-results.md`, `06-more.md`,
`07-welcome.md`, `00-overview.md`, `questions.md`, the spec's `README.md`, `ARCHITECTURE.md` and the work log.

## Every sentence worded

| where | the words |
|---|---|
| A missed row's button | Explain |
| The first quiz's callout on that row | Tap Explain to see the mistake |
| More, Study | Explain buttons |

The line under the More row is unchanged: "On a missed row, a button that explains the mistake."

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| At the largest text the button goes under the name when the two don't fit. | Leaving it. Pronoun, Subject, Gender, Person and Number broke inside the word ("Prono" / "un") on an iPhone 17 Pro, and every name but Form did at 375pt. | `AxisGroup.head` |
| Comments still say "Why? card". It matches the type `WhyCard`, which keeps its name. | Renaming it in every file, most of them open in other units. | — |

## Needs the owner

1. The answer sheet names one iʿrāb for a word with three. For تُسَامِي drawn marfūʿ its grid says marfūʿ and its pronoun lines
   are هِيَ and أَنْتَ, though the card marks three iʿrābs and أَنْتِ right. D-99 says only the pronouns of the chart the grid names
   are listed; it was decided before D-106.

## Leaves for later

- `WhyCardBench.swift` draws its rows with a typed-in "Why?" and its page titles say it, and comments in `WhyCard.swift`,
  `QuizModel+Why.swift` and `QuizScreen.swift` say "Why? button". Other units had those files open.
- At the largest text the sheet's See why tab covers "Not quite". Seen while taking the screenshots; not from this unit.
- Docs that disagreed before this review, left alone: `06-more.md` gives the quiz length as 5, 10, 20 and ∞ with 10 to start,
  and `02-quiz.md` says the same, while the app has 5, 15 and ∞ with 15. `02-quiz.md` (*Entering and leaving*) still starts a
  drill from the welcome screen, and `06-more.md` still says the welcome has two buttons, against D-93.

## Tests run

| command | result |
|---|---|
| `agent-app-test.sh` on `AxisGroupTests`, `QuizCopyWhyCardTests`, `QuizGuideWordingTests`, `QuizGuideTests`, `SettingsTests`, `MoreModelTests`, `MoreWordingTests`, `QuizModelWhyTests` | 84 passed |

New in `AxisGroupTests`: the button beside every row's name at 288pt, and under Pronoun at the largest text at three widths.

## Screenshots (`why-label-shots/`)

- `missed`, `missed-night`: تَنْصُرُ with Voice and Pronoun missed. Drawn in a window by a scratch test, not taken from a running quiz.
- `more`: the More row, cut off at the tab bar as the page opens.
- `rows-narrow` (288pt, the room on a 320pt phone), `rows-largest` (the largest text on an iPhone 17 Pro).

## Not checked

- The callout on the live screen; its words are tested.
- VoiceOver.
