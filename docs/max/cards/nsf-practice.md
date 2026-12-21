# `nsf-practice`: Practice shows only what is covered

Branch `u/nsf-practice`. With no coverage, or everything covered, Practice is today's: the screenshots of the two are
identical below the clock (closed in light and dark, charts open in light), and no existing Practice app test was changed.

## What was built

| File | What |
|---|---|
| `SarfQuiz/Models/PlanDraft.swift` | `follow`: the first coverage only narrows the first-open choices; a topic added later is ticked whole; a row with one covered value can't be empty |
| `Practice/PracticePartialCoverage.swift` | which rows are drawn and which cards are short; nil when nothing is left out |
| `Practice/PracticeNotCoveredWording.swift` | the closed line's words |
| `Practice/PracticeShortCard.swift` | a card with nothing to choose: title, what it holds, the line; it does not open |
| `Practice/PracticeModel.swift` | `followCoverage()`, called when Practice appears and when the coverage changes; `partialCoverage(examples:)` |
| `Practice/PracticeScreen.swift` | the cards, the line, and the sheet it opens |
| the sections, `PracticeCardAnswers`, `PracticeWording`, `PracticeSetupAsksSheet` | read the coverage; every new parameter defaults to nil, which is today's |
| `Practice/Guide/` | the tour skips the opened-charts step on a short card, and words the short cards' steps |
| `DesignSystem/Components/DisclosureCard.swift` | `notCoveredYet:`, a line at the foot, open or closed |
| `DesignSystem/Components/ChartScope.swift` | an axis may be nil, and is then not drawn |

## Every sentence worded

| Where | Words |
|---|---|
| Closed line | Not covered yet |
| Which verbs, common verbs | more verbs, 8 forms |
| Which verbs, counted | 3 kinds of verb, 8 forms · 1 kind of verb, 4 forms |
| Which verbs, named (three or fewer) | hollow verbs, defective verbs, Form X (sound, hamzated, doubled, assimilated, lafīf verbs) |
| Which charts, counted | 6 tables |
| Which charts, named | the past · the present · manṣūb and majzūm · the command · the passive · the past passive · the present passive · derived nouns |
| Which verbs, the pill | Common verbs كَتَبَ نَصَرَ خَرَجَ |
| Closed card, fewer rows | Tick one or more verb types. · Tick one or more forms. · Choose which tenses and iʿrāb to include. (names the rows drawn) |
| Voice row while off | Tick māḍī to choose a voice. · Tick muḍāriʿ to choose a voice. |
| Tour, short verbs card | These are the verbs you've covered. When you've been taught more, add them here. |
| Tour, short charts card | This is the table you've covered. When you've been taught the next one, add it here. |

## Choices made

| Choice | Passed over | Where |
|---|---|---|
| A card with nothing to choose has no chevron and does not open, as the mock-up draws it. So there is no "beginner, verbs open" picture. | Opening onto a card with no controls | `PracticeShortCard` |
| The one covered table is a `TopicCard`, as the unit brief says. The mock-up draws a pill, which is shorter. | The pill | `PracticeScreen.shortCardContent` |
| An intermediate opens on māḍī, muḍāriʿ, marfūʿ and Sound: first open, narrowed. The mock-up has Doubled, manṣūb and majzūm ticked too; the addendum's rule wins. | Ticking all that is covered | `PlanDraft.follow` |
| Adding a table ticks its tense, voice and iʿrāb even where the student had unticked one, so it is asked. | Ticking only values new to an axis | `PlanDraft.tickWhatIsNew` |
| One table on its own is asked whole, whatever was ticked of it. | | `PlanDraft.follow` |
| A closed card does not name a row that isn't drawn: no "Form I", no "maʿrūf". | Naming them, as the plan holds them | `PracticeCardAnswers` |
| With derived nouns the only table covered, Derived nouns is the only kind of question. The brief says every kind; the others would have no words. | Offering kinds that can't start | `PracticeQuizTypeSection` |
| The third card keeps its line while it holds the derived nouns, so tables can always be added from Practice. | No line there | `PracticeNotCoveredWording` |
| The setup pop-up leaves out Iʿrāb or Voice when no value of it is covered. | "iʿrāb needs the muḍāriʿ …" for a beginner | `PracticeSetupAsksSheet` |
| See the whole list opens the list only after the sheet is down. | Opening it over a closing sheet | `PracticeScreen` |

## Needs the owner

1. A beginner's charts card: the table as a card inside the card (built), or the mock-up's one-line pill? With the card, the line "Not covered yet · 6 tables" sits just above Start, partly faded, on an iPhone 17 Pro. The pill would clear it.
2. An intermediate has manṣūb, majzūm and Doubled on the cards but not ticked at first. Is that what you want?

## Needs another unit

- `Coverage.coversEverything` still names `PlanDraft.follow` in its `Used by:`; it no longer calls it.
- `TopicCard`'s `Used by:` should gain "the Practice screen's Which charts card".
- `AppRoot.openLaunchQuiz` starts from Practice's draft, which now follows a saved coverage at launch. On a simulator with one saved, the debug quiz is narrowed.
- The kind of question's line ("name its form, tense, iʿrāb, voice and doer") names things a beginner has not covered. It is the glossary's.

## Tests run

| Command | Result |
|---|---|
| `swift test` SarfQuiz, `--filter PlanDraft` | 46 tests in 4 suites passed |
| `agent-app-test.sh`: every `Practice*`, `AppModelPractice*`, ChartScope, DisclosureCard, NotCoveredYetRow, CoverageStore | 225 tests in 31 suites passed |

Three tests of the old `follow` rule in `PlanDraftCoverageTests` were rewritten for the new one.

## Screenshots

In `nsf-practice-shots/`. Opened cards, the tour steps, the added table and the dark ones were driven by temporary
launch code that is not committed. The `dark` argument of the screenshot script gives a light picture, so Night was forced.
`beginner-question-open`, `beginner-added-present`, `beginner-largest-light` and the two `tour-beginner` pictures were
taken before the short card's line moved up 4pt.

- Beginner: `beginner-light`, `beginner-dark`, `beginner-question-open-light`, `beginner-setup-asks-light`, `beginner-added-present-light`, `beginner-largest-light`, `beginner-largest-end-light`
- Intermediate: `intermediate-light`, `intermediate-dark`, `intermediate-verbs-light`, `intermediate-charts-light`, `intermediate-charts-dark`
- Unchanged: `advanced-light`, `none-light`, `advanced-dark`, `none-dark`
- Tour: `tour-beginner-verbs-light`, `tour-beginner-charts-light`, `tour-intermediate-charts-light`, `tour-intermediate-opens-light`

## Not checked

- A finger on the closed line and on the sheet's Add: the sheet is a stub here. The sheet going up, a table added while Practice is on screen, and the list opening after the sheet closes were each driven from code.
- VoiceOver, and a phone smaller than the iPhone 17 Pro.
- The whole SarfQuiz and app suites.
