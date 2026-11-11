# tidy-4 · D67, the two build warnings, the shared DumpedPlan, and one s4-4 line

*Branch `u/tidy-4` · base `ac2715d` · kind: Fix (Tidy) · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. `Midad.sign`'s doc in `MidadColor.swift` still says the sign "has one job", the letters that carry the grammar.
   D67 gives it a second, the Delete my history title. The file is generated from `design/midad/tokens.json`, so it
   was left alone. Say if the token's description should change there.

## What it is

- **D67:** Delete my history's title is drawn in `Midad.sign` while the row can delete, and in `inkFaint` when it
  can't. Its `CHOICE` comment says so, and that this is the one use of the sign outside the grammar's letters.
- **`HomeModelDrillTests.swift:97`:** `aChangedPlanIsWalkedAgain` keeps its playable types in a small `@MainActor`
  box, `PlayableTypes`, in place of a captured `var`. It still starts with nothing playable and then plays the
  shipped types.
- **`ChartPickersSection.swift:43`:** the picker binding's `write` is `@MainActor`, as the model's `select` methods
  it is handed already are. A main-actor function is Sendable, so Binding's Sendable setter takes it. The fix was
  plain, so there is no `FUTURE FIX`.
- **`DumpedPlan`:** `Used by:` names `DrillPresetPlanParityTests` and `PlanDraftParityTests`. `PlanDraftParityTests`
  now reads the shared plan. Its private copy differed in one field: `count` was a `QuizPlan.Length`, because the
  draft dump writes `"endless"`. The shared `count` is a `QuizPlan.Length` now too. The other dumps all write `10`,
  which decodes to the same `.fixed(10)`. The shared one is now the only plan decoder in the SarfQuiz tests.
- **s4-4:306:** marked *(Closed by tidy-4: …)*. Since D33, مُشْتَقّ leaves one wrong option and the range is `1...2`.

## Files

| file | what changed |
|---|---|
| `Features/More/MoreYourDataSection.swift` | the title's ink; the `CHOICE` comment |
| `AwzanTests/HomeModelDrillTests.swift` | `PlayableTypes`, and the one test that uses it |
| `Features/Tables/ChartPickersSection.swift` | `binding(_:_:)`'s `write` is `@MainActor` |
| SarfQuiz tests: `DumpedPlan.swift`, `PlanDraftParityTests.swift` | `Used by:`; `count` is a length; the private copy is gone |
| `docs/max/cards/s4-4.md` | the closed *Not checked* line |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · The changing playable types sit in a private `@MainActor` class, like the file's `OpenedQuizzes` | a `nonisolated(unsafe) var`; or two models, one per list, which no longer tests that one model walks again | no | `HomeModelDrillTests.PlayableTypes` |
| 2 · `write` is typed `@MainActor (Value) -> Void` | wrap it in a `@Sendable` closure that hops with `MainActor.assumeIsolated` | no | `ChartPickersSection.binding(_:_:)` |
| 3 · The shared `count` decodes as the app decodes a saved length, so a dump with a count of 0 now fails to decode instead of making `.fixed(0)` | keep `count: Int`, and keep `PlanDraftParityTests`' own copy | no | `DumpedPlan.count` |
| 4 · The comment keeps its `CHOICE:` tag and the no-chevron line | drop the tag, since D67 settles the colour | no | `MoreYourDataSection` |
| 5 · The `Used by:` line and the shared plan are two commits | one commit | no | `0b251c6`, `266301b` |

## Proof

- SarfQuiz: `swift test --filter` over the ten suites that read `DumpedPlan` (PlanDraftParity, DrillPresetPlanParity,
  PoolParity, ParseAxisLiveParity, RelevanceParity, SetupCounterCount, ProduceQuestionParity,
  FromMeaningQuestionParity, DerivedQuestionParity, ParseQuestionParity): **45 tests in 10 suites passed**, no
  warning. The type changed under all ten, so all ten were run, not only the two.
- App: `agent-app-test.sh … -only-testing:AwzanTests/MoreHistoryModelTests -only-testing:AwzanTests/HomeModelDrillTests
  -only-testing:AwzanTests/TablesSelectionTests`: **52 tests in 3 suites passed**, `** TEST SUCCEEDED **`. It was a
  cold build of this worktree (520 Swift files compiled). Neither warning is there any more. The only warnings are
  the App Intents tool's two "Metadata extraction skipped".

**Not checked:** the red title was not looked at (D55: a short check on the simulator follows the merge), and no
test sees a colour. The Tables pickers were not tapped: `TablesSelectionTests` drives the model's `select` methods,
not the binding. Not run: the rest of the app's suites, the rest of SarfQuiz, SarfCore (unchanged), JS smoke, and
the fixtures' `--check` (no dump script or fixture changed). The comment- and card-only commits were not run. This
branch was not merged with other units running now.

## Wiring

None. No shared file changed, and nothing outside this unit's files gained a caller.

## Leaves for later

- No `FUTURE FIX` added or closed.
- Also settled here, but left unmarked because those cards are not on this unit's list: s4-9's *Needs the owner* 3, on
  `DumpedPlan`'s `Used by:`, and tidy-3's *Needs the owner* 1 and 2. Several older
  cards name the warning at `ChartPickersSection.swift:43` as the known one. It is gone now.
