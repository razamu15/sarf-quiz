# ut3-welcome · One Start on the welcome, the side-by-side in its third step, new welcome words, Voice in the Mazīd fīhi drill, and a fourth walkthrough step

*Branch `u/ut3-welcome` · base `aab328b3` · kind: Screen + Wording + Model*

## Done

**The welcome** (`ios/Awzan/Features/Welcome/`, `Services/Guides/`, `App/`)

| file | one line |
|---|---|
| `WelcomeScreen.swift` | One primary button, Start, at the foot of the screen. No hint, no second button, no `onAppear`. |
| `WelcomeModel.swift` | Holds the example and `start()`, which takes the welcome down onto Home. |
| `AppModel+Welcome.swift` | `leaveWelcome()` saves `.started` and lands on Home at its root; `makeWelcomeModel()` no longer builds a Home model. |
| `WelcomeExample.swift` | Adds the Iʿrāb pick and the right chip, labelled by `QuizModel.chipLabel`, and the two words as a `WhyCardWordPair`. |
| `WelcomeStepsSection.swift` | Each step can have a muted `body` line under its heading. Step 3 draws `WhySideBySide` with the quiz's own heads, then the tip box. |
| `WelcomeWording.swift` | The new headings, the two sub-lines, and `start`. |
| `Services/Guides/WelcomeExit.swift` | A new stored case, `started`. The two earlier cases stay, so a student who left the welcome on an earlier build does not see it again. |
| `App/WelcomeVisit.swift`, `Services/Guides/GuidesSeen.swift` | Read the new case; docs. |
| `Features/Home/HomeModel.swift` | `findWords(of:)` removed (only the welcome called it); docs. |

**The side-by-side**

| file | one line |
|---|---|
| `DesignSystem/Components/WhySideBySide.swift` | New: the You picked and It is columns, their chip labels and words with the differing letters coloured, stacking when they don't fit. Moved out of `WhyCard` unchanged. |
| `DesignSystem/Components/WhyCard.swift` | Draws `WhySideBySide` where its columns were. Nothing else changed. |
| `Features/Shared/WhyCardWordPair+PickedWordPair.swift` | New: `WhyCardWordPair(_ pair: PickedWordPair)`, used by the Why? card's model and the welcome. |
| `Features/Quiz/QuizModel+Why.swift` | Uses that init. |
| SarfQuiz `Models/PickedWordPair+Picking.swift` | New: `PickedWordPair(picking:inPlaceOf:form:shape:slot:root:conjugation:)`, the word a pick makes in a chart cell. `cellPicked` and `oneSlot` moved here from `Answer+PickedWordPair` as they were. |
| SarfQuiz `Models/Answer+PickedWordPair.swift` | Calls the new init. Same results; its tests pass unchanged. |
| SarfQuiz `Glossary/IntroductionExample.swift` | `irabStatePicked: .nasb` declared; `word(root:conjugation:)` and `pickedWordPair(root:conjugation:)`. |

**The Mazīd fīhi drill**

| file | one line |
|---|---|
| SarfQuiz `Drills/DrillPreset+Plan.swift` | `voices`, a switch beside `forms`: Sound verbs and Weak verbs maʿrūf, Mazīd fīhi maʿrūf and majhūl. The plan reads it. |

**The walkthrough** (`ios/Awzan/Features/Quiz/Guide/`)

| file | one line |
|---|---|
| `QuizGuideWording.swift` | A fourth step for both quiz types, on the answer card; step 3's words say "the card". |
| `QuizGuideStep.swift` | `showsOnceChecked`, written out per case. |
| `QuizGuide.swift` | Continue on a checked question passes the step shown and the checked steps right after it. |
| `QuizGuideCard.swift`, `QuizGuideShownStep.swift` | Doc examples read `1 of 4`. |

## Removed

- `WelcomeModel`: its Home model (`drills`), `firstDrill`, `cannotStartFirstDrill`, `appear()`, `startFirstDrill()`, `lookAroundFirst()` (now `start()`), and the CHOICE and FUTURE FIX, a drill's start, comments.
- `WelcomeScreen`: the `actions` view, the Hint under Start, Look around first, `.onAppear`.
- `AppModel+Welcome`: the Home model built for the welcome and its `openQuiz` closure; the `WelcomeExit` argument of `leaveWelcome`.
- `WelcomeWording`: `seeAWord`, `sayWhatItIs`, `seeWhy`, `startFirstDrill`, `lookAroundFirst`.
- `HomeModel.findWords(of:)`.
- `WhyCard`: its `columns`, `column`, `answerLabel` and `marked` (moved to `WhySideBySide`).
- RootView needed no change: it only draws `WelcomeScreen(app:)`.

## Every sentence worded

| where | words |
|---|---|
| Welcome, step 1 heading | Read an Arabic verb |
| Welcome, step 2 heading | Break it down |
| Welcome, step 2 line | Pick its tense, iʿrāb and pronoun. |
| Welcome, step 3 heading | Learn from each miss |
| Welcome, step 3 line | Your pick sits beside the right answer. |
| Welcome, step 3 column heads | You picked · It is (the quiz's `QuizCopy.whyYouPicked` / `whyItIs`) |
| Welcome, button | Start |
| Break down, step 3, right | The card sums it up · Tap Full table to see the word in its chart. |
| Break down, step 3, missed, no Why? buttons | The card counts your mistakes · Each missed row has a tip inside. |
| Break down, step 3, missed, Why? buttons | unchanged: Tap Why? to see the mistake · It puts what you picked beside what it is. |
| Write the word, step 3, right | The card sums it up · Tap Full table to see the word in its chart. |
| Write the word, step 3, missed | See where it went wrong · The card marks the letters that differ. |
| Both, step 4, right | Swipe the card up · It shows the word's root and its facts. |
| Both, step 4, missed | Swipe the card up · It shows the word's root, its facts and a tip for what you missed. |
| Step count | 3 of 4 · 4 of 4 |

Unchanged: the wordmark, the tagline, More's How it works and its subtitle "What a drill asks, in three steps" (still true: three steps).

## Names chosen

- `WhySideBySide`: the two columns, named for what the owner calls them. Passed over `WhyColumns` (says nothing of the comparison).
- `IntroductionExample.irabStatePicked`, beside `irabState`.
- `PickedWordPair(picking:inPlaceOf:form:shape:slot:root:conjugation:)`: the shared owner of "the word a pick would have made" is the pair it makes, not `Answer`.
- `WelcomeExit.started`; `AppModel.leaveWelcome()`; `WelcomeModel.start()`.
- `DrillPreset.voices`, beside `forms`.
- `QuizGuideStep.showsOnceChecked`.

## Tests changed and added

- SarfQuiz `IntroductionExampleTests`: the word through `word(root:conjugation:)`; `irabStatePicked == .nasb`; the tip test picks `irabStatePicked`; **new** `itsWordPairIsTheOneTheWhyCardShows` (يَكْتُبُوا beside يَكْتُبُونَ, and equal to what a real graded card's `Answer.pickedWordPair` gives).
- SarfQuiz `DrillPresetPlanTests`: the Mazīd fīhi plan has both voices; its rows are form · tense · voice · doer; **new** `aMazidDrillDealsBothVoices` (five cards, each with a Voice row, both voices dealt over 20 seeds). Sound and Weak verbs still have no Voice row.
- SarfQuiz `DrillPresetPlanParityTests`: an ACCEPTED TRADE-OFF comment, *Mazīd fīhi's majhūl*. Plans compare in the drill's own voices (and check the JS's are maʿrūf only); pools compare in the JS's voices.
- SarfQuiz `ParseAxisLiveParityTests`: one doc comment made true (it checks the JS's drills).
- App `WelcomeModelTests`: **new** `theThirdStepSetsThePickBesideTheWord`, `startLandsOnHome`; the drill-start tests removed with the code.
- App `WelcomeWordingTests`, `WelcomeVisitTests`, `GuidesSeenTests`: the new words, `leaveWelcome()`, `.started`, and the three pinned stored values.
- App `QuizGuideWordingTests`: four steps per type; **new** `noCalloutQuotesTheCardsLineOrSaysSheet`; `3 of 4`, `4 of 4`.
- App `QuizGuideTests`: Next walks 1 to 4 (step 4 after step 3 on the same question); **new** `writeTheWordWalksItsFourSteps`, `continueOnStepThreePassesStepFourToo`, `continueOnStepFourFinishes`; Skip at each of the four steps.
- App **new** `WhySideBySideTests`: the marked letters take the ink, the rest none.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter "IntroductionExampleTests\|AnswerPickedWordPairTests\|PickedWordPairTests"` | Test run with 29 tests in 3 suites passed |
| `swift test --package-path ios/Packages/SarfQuiz --filter DrillPreset` | Test run with 17 tests in 4 suites passed |
| `swift test --package-path ios/Packages/SarfQuiz --filter ParseAxisLiveParityTests` | Test run with 4 tests in 1 suite passed |
| `ios/tools/agent-app-test.sh <worktree>` with `-only-testing:AwzanTests/` WelcomeModelTests, WelcomeWordingTests, WelcomeVisitTests, GuidesSeenTests, QuizGuideWordingTests, QuizGuideTests, WhySideBySideTests, QuizModelWhyTests, HomeModelDrillTests, AppRootLaunchGuidesTests | Test run with 50 tests in 10 suites passed; TEST SUCCEEDED |

Screenshots in `docs/max/cards/ut3-welcome-shots/`: `welcome-light.png`, `welcome-ax5-light.png` (largest accessibility size, top of the screen).

## Not done and why

- **The welcome in dark.** `agent-screen-shot.sh … dark` came back in Paper: the simulator ignores `simctl ui appearance`, as the earlier card found. Its Paper shots were made by writing the app's own setting, which this brief rules out (no `defaults write`). The shot was deleted. The Night preview and WhySideBySide's Night preview cover it in Xcode.
- **Step 4 on a missed Break down question** and **a Mazīd fīhi card with its Voice row.** Both need taps (chips, Check, Next; Home's switch and Start), which the scripts can't do. The tests cover both.
- The AX5 shot shows only the top of the welcome; the script can't scroll to step 3's stacked columns.

## Not checked

- The Why? card on screen after the move. Its code path is the same view; not shot.
- VoiceOver on the new third step (the step combines its columns and tip into one element, as before).
- How long the Mazīd fīhi walk now takes: its pool grows from 11,312 to 18,340 words (shipped gate), so a Start tapped right after Home opens can wait longer.
- No whole SarfQuiz or app suite run, as the brief asks.

## For the owner to decide

1. **Start reached from More.** How it works opens this same screen; its one button reads Start and lands on Home. From More that reads oddly (the student has already started). I left it, as asked. A label for that visit (for example "Done" or "Back to the app") would be a second wording read off `WelcomeVisit.fromMore`.
2. **Start is now below the fold** on an iPhone 17 Pro at the default text size (see `welcome-light.png`): the side-by-side made step 3 taller. The screen scrolls. Options: keep it; shrink the step 3 example (columns without the tip box); or pin Start to the bottom over the scroll.
3. **The tip under the columns** keeps the welcome's tinted tip box rather than the Why? card's plain lightbulb line. Say if it should match the card.
4. **Stored exit `started`.** The two old exits stay readable so testers who left the welcome on an earlier build don't see it again. The alternative was one case only; they would then see the new welcome once.
5. **"Pick its tense, iʿrāb and pronoun."** says pronoun even when the doer row is set to Subject. Should the line read the doer row's name?
6. **Mazīd fīhi now differs from the JS drill** (maʿrūf only there). Recorded as an ACCEPTED TRADE-OFF in `DrillPresetPlanParityTests`; `web-prototype/` was not touched.
7. **Outside my files, for the other agent or a later unit:** `QuizCopy.whyYouPicked` / `whyItIs` doc comments in `QuizWording.swift` say `Used by: QuizWhySection` and should add the welcome's steps. `QuizComponentsBench` and `QuizModel+Sheet` still say "Drag up to see why"; that line is the other agent's.

## After the owner's review (2026-12-11)

- Step 3 reads **Learn from every mistake**, with *Compare side by side to see what’s wrong.* under it (shortened at his
  second review, so it sits on one line).
- The tip under the columns is its rule alone; the Arabic example is gone from the welcome.
- Start is pinned to the foot of the screen (the side-by-side had pushed it below the fold).
- The step 3 callout for a miss with the Why? buttons off reads *The card counts your mistakes*, since the closed
  card now counts and does not name.
- Kept as built: Start's label when reopened from More, the tinted tip box, the step 4 words.

