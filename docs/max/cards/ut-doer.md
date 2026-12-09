# ut-doer · the doer row is called "Pronoun", with a developer lever for "Subject"

*Branch `u/ut-doer` · base `64b2d72c` · kind: Wording · merged at `<commit>` (I fill this in at merge)*

## Done

| file | what |
|---|---|
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/DoerRowName.swift` | new `DoerRowName` (`pronoun`, `subject`), beside `DoerQuestionStyle` |
| `.../Glossary/QuizTerms.swift` | `DoerRowName.word`; `ParseAxis.label(doerRowName:)`, `JudgementCategory.label(doerRowName:)`, `shortLabel(doerRowName:)`; only the doer case reads it |
| `.../Builders/ParseQuestion.swift` | the "several readings" note keeps "who the doer can be" (see Choices) |
| `ios/Awzan/Services/Settings/{Setting,Settings,SettingsTable,SettingValues}.swift` | the lever: `SettingID.doerRowName`, `Setting<DoerRowName>.doerRowName` (`.dev`, `.developer`, starts on Pronoun), its choice labels |
| `ios/Awzan/App/{RootView,TabLayoutSettings}.swift` | RootView hands the setting to the quiz cover and Practice; the word is one of the settings that drop the tab pager's stills |
| `ios/Awzan/Features/Quiz/*` | `QuizModel` holds the word; card rows, answer sheet, Why? card, dropped row line, and the Write the word card's fact name take it |
| `ios/Awzan/Features/Results/*`, `Shared/WhatWasSaid+Answer.swift` | Results model holds the word; By question rows and miss sentences take it |
| `ios/Awzan/Features/History/*` | session model and question model hold the word; rows, verdict line, tips, sentences take it |
| `ios/Awzan/Features/Practice/*` | "This setup asks" chips take it |
| `ios/Awzan/Features/Stats/*` | weak-spot names, map rows, mistake cards, drill line and the pronoun chart heading ("By pronoun" / "By subject") take it |
| `ios/Awzan/DesignSystem/**` | previews, gallery samples and doc examples say Pronoun |
| tests | see Tests changed and added |

## Every contact point of the lever

To delete the lever later: remove these, and the glossary says "Pronoun".

- **The type and the word:** `DoerRowName` (`Models/DoerRowName.swift`); `DoerRowName.word`, and the `doerRowName` parameter of `ParseAxis.label`, `JudgementCategory.label`, `JudgementCategory.shortLabel` (`QuizTerms.swift`); `readingsNoteName(of:)` in `ParseQuestion.swift` (passes `.pronoun` for the rows that do not read it).
- **The setting:** `SettingID.doerRowName`; `Setting<DoerRowName>.doerRowName` and its FUTURE FIX comment (`SettingsTable.swift`); `Settings.entries`; `extension DoerRowName: SettingChoice` (`SettingValues.swift`); the `.doerRowName` case in `MoreRowWording.note`'s switch (`MoreWording.swift`).
- **Where the screens read it:** `RootView` (quiz cover, Practice, tab layout settings), `TabLayoutSettings.doerRowName`, `AppModel+HistoryBrowser.makeHistorySessionModel`, `AppModel+Stats.makeStatsModel`.
- **Quiz:** `QuizCoverScreen.doerRowName`, `QuizScreen.init`, `QuizModel.doerRowName` (and its uses in `QuizModel+AnswerArea`, `+Why`, `+Bar`, `+Sheet`), `QuizModel.DroppedRow.doerRowName`, `QuizModel.rowsMissed(in:doerRowName:)`, `QuizModel.answerSheetTips(for:doerRowName:)`, `QuizPromptSection.doerRowName`, `QuizSpecPrompt.doerRowName` / `content(...)` / `facts(...)`, `QuizCopy.specDoerLabel(_:)`.
- **Results:** `ResultsScreen.init`, `ResultsModel.doerRowName` (both inits), `ResultsModel.Miss.init(_:doerRowName:)` and `Miss.saidSentences`, `ResultsModel.rowName(of:)`, `ResultsByQuestionSection.rowName`, `WhatWasSaid.sentences(doerRowName:)`.
- **History:** `HistorySessionModel.init(... doerRowName:)`, `ReadableQuestionRow.saidSentences`, `HistoryQuestionModel.doerRowName` / `init`, `HistoryQuestionContent` (passes it to the prompt card).
- **Practice:** `PracticeScreen.doerRowName`, `PracticeSetupAsksSection.doerRowName`, `.block(_:doerRowName:)`, `.rows(_:doerRowName:)`.
- **Stats:** `StatsModel.doerRowName` (closure, init), `StatsModel.drillLine`, `StatsSegment.sections`, `StatsPronounSection.heading`, `StatsWording.pronounHeading(_:)`, `weakSpotLabel`, `drillsTheWeakest`, `mapCellSpoken`, `ofKind`, `mistakeSpoken`, `Figures.mapRows(doerRowName:)`, `Figures.mistakeCards(doerRowName:)`, `WorstSpotDrill.explanation(drilling:doerRowName:)`.
- **Tests:** `DoerRowNameTests`, and every test that passes `.pronoun` or `.subject`.

## Names chosen

`DoerRowName` with cases `pronoun`, `subject`, and `.word` for the word it stands for; the parameter is `doerRowName` everywhere. The setting is `doerRowName`, its row on the debug page reads "Doer row name" with the choices Pronoun · Subject. Wording functions that were constants became functions of the word: `QuizCopy.specDoerLabel(_:)`, `StatsWording.pronounHeading(_:)`.

## Choices made

- **The "several readings" note stays as the engine writes it.** `ParseQuestion` writes "One written form, several readings: who the doer can be." into the question's notes, and the question is saved. It is a sentence, so it keeps "doer" and does not follow the lever (decision 2). It now sits beside a row called Pronoun or Subject; the owner may want it reworded.
- **A miss's and a History row's sentences are worded when the model is made** (`Miss.saidSentences`, `ReadableQuestionRow.saidSentences`), so the views are unchanged and the sentences are testable. They show the word the setting had when Results or the session opened.
- **Stats and Practice read the setting as a function** (`StatsModel.doerRowName`, `PracticeScreen.doerRowName`), as `playableTypes` and `showsWhatASetupAsks` already are, because their screens live across a visit to the debug page.
- **The word is a tab-layout setting.** Without it, the pager's still of Practice or Stats could show the old word after the lever changes. This is the one addition past "pass one more value down".
- **The Write the word card's fact name is its own switch** (`QuizCopy.specDoerLabel`), not the glossary's label, so the card can be named apart later. Today the two say the same word.
- A quiz on screen keeps the word it was drawn with; a change shows from the next quiz, Results, History session or screen.

## Sentences worded (drafts for the owner)

| where | words |
|---|---|
| Stats pronoun chart heading | "By pronoun" / "By subject" (subtitle "% right, by pronoun" unchanged) |
| Write the word card, last fact | "Pronoun" / "Subject" |
| Stats weak-spot names, map row, mistake card | "Pronoun" / "Subject", and "of 6 pronoun mistakes" / "of 6 subject mistakes" |
| Debug page lever | "Doer row name": Pronoun · Subject |

## Tests changed and added

Changed: every test that asserted "Who the doer can be" or "Doer" now asserts Pronoun, and the tests that build a `QuizModel`, `ResultsModel`, `ResultsModel.Miss`, `HistoryQuestionModel`, `HistorySessionModel` (through `HistoryRig`), `StatsModel` (through `StatsRig`), the Practice block or the Write the word card pass `.pronoun`. `QuizTermsTests` pins both words for the axis, the category and the short name. `SettingsTests`, `FullTableSettingsTests`, `MoreDebugModelTests` list the new lever.

Added: `DoerRowNameTests` (the setting starts on Pronoun, is a developer one, is saved; Subject reaches the quiz card's row, the answer sheet's verdict line and tips, the Why? card, the dropped row line, Results' By question row and a miss sentence), plus Subject tests in `HistoryQuestionModelTests`, `HistorySessionModelTests`, `PracticeSetupAsksSectionTests`, `QuizSpecPromptTests`, `QuizPromptSectionTests`, `StatsWordingTests`, `TabPagerControllerTests`.

## Tests run

- `swift test --package-path ios/Packages/SarfQuiz --filter QuizTermsTests`: "Test run with 21 tests in 1 suite passed after 0.108 seconds."
- `swift test --package-path ios/Packages/SarfQuiz --filter ParseQuestion`: "Test run with 38 tests in 4 suites passed after 5.038 seconds."
- `ios/tools/agent-app-test.sh <worktree>` with one `-only-testing:AwzanTests/<Suite>` per touched suite (the 40 suites that build or read a model, setting, label or sheet the lever touches, including the new `DoerRowNameTests`): "Test run with 367 tests in 40 suites passed after 29.105 seconds." An earlier run of the same suites failed on one wrong assertion in my new `resultsByQuestionTakesTheWord` (it expected a Form row the run never asks); fixed and rerun.
- Not run: the whole app suite, SarfCore, the whole SarfQuiz suite.

## Not done and why

Nothing is left on `.pronoun` as a stand-in in the app: every screen reads the setting. The doer-row word in other surfaces that were never drawn from the glossary (the design mock-ups, `product-spec/`, `docs/`) is the orchestrator's.

## Not checked

- One screenshot, taken by the orchestrator with the `AWZAN_QUIZ=identify` launch switch: `ut-doer-shots/quiz-card-pronoun.png` shows the card's row named Pronoun. No other screen was looked at; the rest is asserted in tests.
- The debug page's lever was not tapped on a simulator; the control is the existing segmented one and `MoreDebugModelTests` lists the row.
- Whether a quiz, Results or History screen already open when the lever changes redraws is not checked; it takes the word at its next open.
- Whole-app and SarfCore suites were not run, as asked.

## After the agent (orchestrator)

- `QuizCopy.specDoerLabel` returns `DoerRowName.word`, so the two words are written once, in the glossary.
- Whole suites on the branch: SarfQuiz "1019 tests in 157 suites passed … with 1 known issue"; app "1399 tests in
  190 suites passed", `** TEST SUCCEEDED **`.
- Spec D-92, ledger D132, the spec's examples and the work log.
