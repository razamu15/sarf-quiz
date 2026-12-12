# ut4-lists

Branch `u/ut4-lists`. Two fixes: Tables lists a few starter verbs then searches, and the Stats reset also clears the common mistakes.

## What was built

Tables (all under `ios/Awzan/Features/Tables`):
- `TablesStarterVerbs.swift`: the eight starter roots as data, in order.
- `TablesSearchListing.swift`: the one value the model hands the view: the rows, and a remainder (`starters`, `cut`, `complete`).
- `TablesModel+Search.swift`: `searchListing(matching:)`, the 50 limit; `results` stays the whole uncapped match.
- `VerbResultsSection.swift`: draws a listing; the instruction above the rows, the cut line under them. No conditions beyond the remainder.
- `TablesScreen.swift`, `Compare/TablesCompareEditorSection.swift`, `Compare/TablesModel+CompareEditor.swift`: both searches use the same listing (`rightVerbResults` became `rightVerbListing`, nil unless that search is open).
- `TablesWording.swift`: the two new lines.

Stats:
- `Services/History/Stats/StatsSnapshot.swift`: keeps the latest 500 questions with a mistake as dated readings (unreadable ones too), not as counted pairs. Decoding stays off the main actor.
- `Services/History/SavedAnswerReading.swift`: `answeredAt` on both cases, and `Sendable`.
- `Features/Stats/StatsModel+Figures.swift`: `Figures` tallies the readings from the reset date, at load and at confirm. `mistakeQuestionsRead` and the unreadable count come from the same counted set. `weakSpotsCountFrom` is now `countedFrom`, `countingWeakSpots` is `counting(from:in:)`.
- `Features/Stats/StatsWording+Mistakes.swift`: `offersReset` (a weak spot or a common mistake); the empty line after a reset.
- `Features/Stats/StatsWeakSpotsSection.swift`, `StatsSegment.swift`: the reset button no longer sits inside the Drill these now block. Drill these now still needs a weak spot.
- `Features/Stats/StatsWording.swift`, `StatsWording+WeakSpots.swift`, `Services/History/WeakSpotsReset.swift`, `StatsModel.swift`: wording and comments. The stored key `weakSpots.countFrom` is untouched.
- `App/AppModel.swift` (own commit, `wiring: ut4-lists`): Delete my history also pops Home's pushed Stats page.

## Every sentence worded

| Where | Words |
|---|---|
| Tables, above the starters | Search by root letters or meaning to find any of 2,544 verbs. (the number is the count of playable verbs, comma style from `NumberWording`) |
| Tables, under a cut list | Showing 50 of 2,343 matches. Type more to narrow it. |
| Tables, nothing matched | Nothing matches “zzzz”. (unchanged) |
| Stats, reset button | Reset mistakes and weak spots |
| Stats, reset question | Reset mistakes and weak spots? |
| Stats, reset explanation | No questions are deleted, and your totals stay. Common mistakes, weak spots and pronouns will count only the answers you give from now on. |
| Stats, mistakes empty line after a reset | No mistakes since the reset. (new; before a reset it still reads "No mistakes on record yet.") |
| Stats, "Counting answers since 3 Nov at 21:40." | unchanged; still right, it now covers the mistakes too |

## Choices made

- No starter verb was swapped: all eight are in both `lexicon.json` and `roots.json` and playable by default (pinned by `TablesStarterVerbsTests`).
- The "3,012" in the brief was an example. The line says the real count of playable roots, 2,544 in the shipped lexicon; it is a count of roots, as each row is a root.
- `results` and `results(matching:)` stay uncapped; the model's `searchListing` is what the screens draw. Many Tables tests read the whole match.
- The reset counts mistakes from the retained latest 500 questions with a mistake. Answers since a reset are always inside those 500, so counting from the date loses nothing; the "Counted over your latest 500 questions" line shows only when the counted set itself is 500.
- Drill these now for a Form weak spot looks at the mistakes to find the form mixed up with the spot's. It now reads the mistakes since the reset, so after a reset a Form spot may say it can't be drilled yet until such a mistake is made again. Left as is.
- The reset button shows for a common mistake with a readable pair. A student whose only mistakes are unreadable ones does not get it.
- The counting line is still drawn only under the map, not in the mistakes section.
- Delete my history: Stats pushed from More is a new page and new model each push, so it reads fresh and shows no card. Stats pushed from Home is kept alive under the other tabs and would have kept showing its old figures. Delete now pops Home's page (`tabStacks.popToRoot(.home)`), so the next open reads again.
- FUTURE FIX, reset names: `askToResetWeakSpots`, `confirmResetWeakSpots`, `isAskingToResetWeakSpots` still say weak spots (comment in `StatsModel.swift`). Not renamed, to keep this diff small.
- Instruction line is `.caption` muted like the other lines on the screen; the owner may want it larger.

## Needs the owner

- The wording above, all drafts.
- Whether the instruction line should be bolder.
- The Form-spot drill note in Choices.

## Tests run

- First run: `agent-app-test.sh` with `-only-testing` for StatsModelResetMistakesTests, StatsModelTests, StatsWordingTests, StatsSnapshotTests, TablesSearchListingTests, TablesStarterVerbsTests, TablesSearchTests, TablesCompareFlowTests, AppModelDeleteHistoryStatsTests, WeakSpotsResetTests: 96 tests in 10 suites, 1 failure (`StatsModelTests.resetStoresNowAndChangesNoOtherNumber`, which asserted the old behaviour that mistakes stay).
- That test was updated and renamed `resetStoresNowAndChangesNoTotal`; `-only-testing:AwzanTests/StatsModelTests` alone then: 16 tests in 1 suite passed. The ten suites were not all run again together after the fix.
- New tests: `TablesStarterVerbsTests`, `TablesSearchListingTests`, `StatsModelResetMistakesTests`, `AppModelDeleteHistoryStatsTests`; a wording test in `StatsWordingTests`. `StatsSnapshotTimingTests` was edited to compile and not run.

## Not checked

- The Stats segment on screen after a reset (no seeded history in the shots), in light or dark.
- The Home-pushed Stats page being popped on Delete, in the simulator; only the model is tested.
- Largest accessibility text size on the two new Tables lines.

Shots in `docs/max/cards/ut4-lists-shots/`: `tables-empty-light.png`, `tables-empty-dark.png`, `tables-one-letter-light.png` (scrolled to the cut line), `tables-one-letter-dark.png`. The dark ones were taken by choosing Night in More, because the shot script's dark switch does not change the app.
