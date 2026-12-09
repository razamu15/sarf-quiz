# ut-drill · Results has two buttons

*Branch `u/ut-drill` · kind: Fix*

Results (the screen after a quiz) offers **Same setup again** (primary) and **Done**. The owner asked for the
**Drill these N again** button to go. The SarfQuiz package's replay code is as it was.

## Done

| file | change |
|---|---|
| `ios/Awzan/Features/Results/ResultsModel+Types.swift` | `Exit` has `sameSetupAgain` and `done`; the doc and example table say so |
| `ios/Awzan/Features/Results/ResultsModel.swift` | `exits` is the stored constant `[.sameSetupAgain, .done]`; `exits(missing:)` is gone; the doc comment says the cover starts only Same setup again. `misses` still read the wrong answers |
| `ios/Awzan/Features/Results/ResultsWording.swift` | `Exit.label` has the two labels left |
| `ios/Awzan/Features/Results/ResultsScreen.swift` | no `drillAgain` parameter or property; `leave(_:)` has no drill branches; the previews do not pass it; the Arabic-keyboard comment names Same setup again |
| `ios/Awzan/Features/Results/ResultsButtonsSection.swift` | draws Same setup again (primary) and Done (outlined); header and doc comments say so |
| `ios/Awzan/Features/Quiz/QuizCoverScreen.swift` | does not pass `drillAgain` to `ResultsScreen` |
| `ios/Awzan/Features/Quiz/QuizType+ArabicKeyboard.swift`, `QuizArabicKeyboardSheet.swift` | `Used by` and CHOICE comments name Results' Same setup again only |
| `ios/Awzan/Features/More/MoreDebugSeedScript.swift` | comment only: `drillTheMisses` is "the misses of the session before, asked again as they were" |
| `ios/AwzanTests/QuizModelRuns.swift` | comment only |
| `ios/Packages/SarfQuiz/.../Cover/QuizCover.swift`, `Run/QuizRun+Start.swift` | `Used by:` lines only, made true (see below) |

## What still calls the replay path

No screen. `QuizCover.drillAgain(_:)` has no caller in the app target now.

- `QuizCover.drillAgain` is called by package tests only: `QuizCoverFlowTests` (`drillAgainAsksTheMissesAsTheyWere`),
  `QuizCoverStopTests` (two stop cases), `SplitDoerRunTests`, `CoverPublicAccessTests`.
- `QuizRunStarter.start(asking:from:doerQuestionStyle:)` is called by `QuizCover.drillAgain` and tested in
  `QuizRunStarterTests`, `QuizRunStarterStartTests`.
- `QuizRun.start(asking:from:doerQuestionStyle:recorder:now:)` (the given-questions start) is called by
  `QuizRunStarter.start(asking:...)`, the debug history seeder (below), and tests: app `HistoryRecorderTests`,
  `QuizModelRuns.asking`, `QuizModelSplitDoerTests`; package `QuizRunStartTests`, `QuizRunAnsweringTests`,
  `QuizRunStopTests`, `PronounCardCalls`.
- **Debug history seeder:** `MoreDebugSeedHistory.swift` (`case .drillTheMisses`) calls `QuizRun.start(asking:from:...)`
  directly, with the first five misses of the session before. It did not depend on anything removed and compiles
  unchanged; only the comment in `MoreDebugSeedScript.swift` changed.
- `SessionKind.drillTheMisses` stays for saved history and History's wording ("Your misses again").
- Package comments that describe the replay in prose (`QuestionSource`, `QuizRun`, `SessionKind`, `QuizRunStarter`)
  still say "Drill these again" as the name of that kind of run. They are not `Used by:` lines, so they were left.

## Tests changed and why

- `ResultsModelTests`: four `exits` assertions changed from `[.drillTheMisses(...), .sameSetupAgain, .done]` to
  `[.sameSetupAgain, .done]` (all five right, all five wrong, a parse session with misses, an endless run); the
  no-answers test already asserted it. Doc comments say "the same two ways out".
- `ResultsMissTests.onlyWrongAnswersAreMissesInTheOrderAsked`: its last line asserted the drill exit's questions; now
  asserts `exits == [.sameSetupAgain, .done]` with a miss present. The misses are still checked above it.
- `ResultsWordingTests.eachWayOutHasItsButton`: the three `drillTheMisses` label lines are gone; the two labels
  that remain are asserted. No test was deleted.

## Tests run

- `swift build --package-path ios/Packages/SarfQuiz`: Build complete (comment-only edits there).
- `ios/tools/agent-app-test.sh <worktree> -only-testing:AwzanTests/ResultsModelTests -only-testing:AwzanTests/ResultsWordingTests
  -only-testing:AwzanTests/ResultsMissTests -only-testing:AwzanTests/MoreDebugSeedHistoryTests
  -only-testing:AwzanTests/HistoryRecorderTests`: "Test run with 39 tests in 5 suites passed after 21.989 seconds."
  and `** TEST SUCCEEDED **`. The last two suites are there because they start drill-the-misses sessions through the
  given-questions start. The log also prints `SwiftData.DefaultStore save failed ... Code=513` lines during the run;
  the run still passed. I did not look into them.

## Not checked

- No screenshot of Results: the screenshot scripts open a tab and do not tap, so reaching Results after a quiz
  with a miss is not a few commands.
- The whole app suite, SarfCore and the whole SarfQuiz suite were not run, as the brief says.
