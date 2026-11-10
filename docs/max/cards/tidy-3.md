# tidy-3 · the comments, Used by lines, skeleton lines and low findings the Wave 3 cards left for merge

*Branch `u/tidy-3` · base `13f740a` · kind: Fix (Tidy) · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

Nothing to decide. Seen while working, outside this brief, and left alone:

1. `DumpedPlan`'s `Used by:` still leaves out `DrillPresetPlanParityTests` (s4-9, *Needs the owner* 3) and
   `PlanDraftParityTests`.
2. s4-4's *Not checked* says which derivative's stop "can't fire: three noun types always leave two wrong ones".
   Since D33, مُشْتَقّ leaves one (the range is `1...2`).

## What it is

Doc lines, notes and a few test lines left for merge on the Wave 3 cards. No app behaviour changes, except one: the
app's `StatsService` now reads `Calendar.autoupdatingCurrent` (s4-12-4-13 choice 9).

- **D54, the skeleton lines:** `question-builders.md:291–293` (the mabnī reading, D30), `:391` and `:399`, with
  `:403` beside it (D33's one-pick rule, `1...2`, no `singleCorrect`). `HistoryContainer.practicePlan()`'s doc: a
  drawn card asks four rows.
- **Used by:** s4-10's fifteen symbols, s6-1's five lines, `singleCorrect`, `standardError`, `ParseRows`,
  `SavedJSON`, `QuestionSamples` (with the run's and the cover's suites). Each test helper's line was checked
  against a grep of its callers. `AppModel.load`'s doc wording (s7-2 finding 14).
- **Notes:** RelevanceSmokeTests' three notes and its FUTURE FIX; GradingSmokeTests' `FUTURE FIX, built questions`;
  the three builder smoke ports now draw through `QuestionStream.next(from:)`; DrillPreset's `CHOICE`; the four
  hand-written drill pools; s2-2-2-3's open question marked answered by D13.
- **Low findings:** skeleton-cover 12, s4-4 6, s5-4-5-5 14–15 (card lines, as their checkers offered); s4-2 11 (one
  expectation); s4-10 19–20 (the three lines); s7-2 13 ("set", not "tried", in the test and the card); parse-fixes
  11 (a smoke check that a blank row grades wrong); tip-fix 7–8 (two lines in each twin).

**Skipped, because the file no longer said what the card quoted:** skeleton-cover 12's test comment. s4-12-4-13
had already rewritten it (`2e5e0ce`), so only the card's *Not checked* line was corrected.

## Files

| file | what changed |
|---|---|
| SarfQuiz `Glossary/Terms.swift`, `Glossary/QuizTerms.swift`, `Tips/Tip.swift`, `Models/SingleCorrect.swift`, `Models/DrillPreset.swift` | `Used by:` lines; DrillPreset's `CHOICE` |
| `DesignSystem/Components/` `TypedAnswerField`, `AnswerState`, `AxisLevel`, `AnswerPicking`, `PromptCard`, `VerdictMark`, `Chip` | `Used by:` lines |
| `Services/History/Accuracy.swift`, `CategoryAccuracy.swift` | `Used by:` lines and file lines |
| SarfQuiz tests: `StandardError`, `ParseRows`, `SavedJSON`, `QuestionSamples` | `Used by:` lines |
| SarfQuiz tests: `RelevanceSmokeTests`, `GradingSmokeTests` | closed notes removed |
| SarfQuiz tests: `ProduceQuestionSmokeTests`, `FromMeaningQuestionSmokeTests`, `DerivedQuestionSmokeTests` | quiz from the stream |
| SarfQuiz tests: `RunPools`, `QuizRunStartTests`, `ParseQuestionSmokeTests`, `ParseAxisSmokeTests` | the drill pools |
| SarfQuiz tests: `ProduceQuestionParityTests`, `TipTests` | s4-2 11; tip-fix 7–8 |
| App tests: `HistoryContainer`, `QuizModelTests`, `HistoryRecorderTests` | D54; s4-10 19–20; s7-2 13 |
| `web-prototype/test/smoke.mjs` | parse-fixes 11; tip-fix 7–8 (3 checks) |
| `docs/max/cards/` s2-2-2-3, skeleton-cover, s4-2, s4-4, s4-10, s5-4-5-5, s7-2, tip-fix | the lines this unit settles |
| `used-by:` `QuestionStream+Next.swift`, `DrillPreset+Plan.swift` | this unit's test callers |
| `wiring:` `AppModel.swift`, `docs/max/skeletons/question-builders.md` | the calendar, `load`'s doc; D54 |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · s4-4 6 and s5-4-5-5 14–15 are closed on their cards, the first way each checker offered | the scratch test in `DerivedQuestionFromSomeVerbTests`; the `ForEach` probe and a second tap per control | no | those two cards' *Not checked* |
| 2 · The parse smoke files' three copies of smoke.mjs's drill checks are deleted. `DrillPresetPlanSmokeTests` asks the same three of each drill's own plan, through the run. `RunPools.drillPlan` reads `DrillPreset.salim.plan` under the shipped gate | point all four at `DrillPreset.plan(playableTypes:)` and keep the three | no | `ParseQuestionSmokeTests`, `ParseAxisSmokeTests`, `RunPools` |
| 3 · A line reworded since its card quoted it, but still missing the caller the card names, is fixed, not skipped: `PromptCardSize`, `VerdictMark`, `Tense.term`, `Voice.term` | skip each one and list it | no | those docs |
| 4 · A `Used by:` line being rewritten also gets the other callers a grep finds: Practice's chart scope on the tense, voice and mood terms; `AppModelMoreTests` on `practicePlan()`; Practice's chips on `ChipLabel` | only the callers each card names | no | those docs |
| 5 · Two stale notes beside the named ones go too: RelevanceSmokeTests' *from-meaning's three moods* (ported in `allThreeMudariStatesAreAsked`), and FromMeaningQuestionSmokeTests' `FUTURE FIX, the particle's containment` (ported in the parse and produce smoke tests) | leave them for another tidy-up | no | those two files |
| 6 · The closed lines on other units' cards are marked *(Closed by tidy-3 …)*, not rewritten | leave the cards as they were | no | the eight cards |
| 7 · One `wiring:` commit for both shared files | one commit each | no | `5ef6e2d` |
| 8 · `used-by:` names this unit's test callers on `QuestionStream` and `DrillPreset.plan`. It leaves SarfCore's `availableTypes` and `ContentGate` lines as they are, since they name none of their test callers | add `RunPools` there too | no | `c3df750` |

## Proof

- SarfQuiz: `swift test --filter` over the 11 suites changed (RelevanceSmoke, GradingSmoke, ProduceQuestionSmoke,
  FromMeaningQuestionSmoke, DerivedQuestionSmoke, ParseQuestionSmoke, ParseAxisSmoke, QuizRunStart,
  ProduceQuestionParity, Tip, DrillPresetPlanSmoke): **79 tests in 11 suites passed**, no warning.
- App: `agent-app-test.sh … -only-testing:AwzanTests/QuizModelTests -only-testing:AwzanTests/AppModelOpenQuizTests
  -only-testing:AwzanTests/HistoryRecorderTests`: **16 tests in 3 suites passed**, `** TEST SUCCEEDED **`. The one
  build warning is the base's (`ChartPickersSection.swift:43`).
- JS smoke: **556 passed, 0 failed** (553 on the base's archive: one blank-row check and two tip checks).

**Not checked:** the comment-only commits were not run (D55). Not run either: the whole of SarfQuiz, SarfCore
(unchanged), the rest of the app's suites, and the fixtures' `--check` (no dump script or generated file changed).
No screen changed and none was looked at. Nothing tests that `.autoupdatingCurrent` moves the local days when the
time zone changes while the app runs. This branch was not merged with the stage-2 units running now, which may
change the same `Used by:` lines (`QuizTerms`, `Terms`, `Tip`, `Accuracy`, `CategoryAccuracy`) or `AppModel.swift`.

## Wiring

```diff
-        let stats = StatsService(context: historyContainer.mainContext, calendar: .current)
+        let stats = StatsService(context: historyContainer.mainContext, calendar: .autoupdatingCurrent)
```

Also in `AppModel.swift`, `load`'s doc: a test hands in a store "in memory or in a file of its own", where it said
"in memory". In `question-builders.md`, the four lines D54 names, as listed under *What it is*.

## Leaves for later

- For the merge: smoke is now **556**; `CLAUDE.md` and `docs/max/BRIEF.md` give older counts.
- No `FUTURE FIX` added. Closed: RelevanceSmokeTests' five, GradingSmokeTests' *built questions*,
  ProduceQuestionSmokeTests' *the stream's count*, DerivedQuestionSmokeTests' *smoke's buildQuiz*,
  FromMeaningQuestionSmokeTests' *the particle's containment*.
