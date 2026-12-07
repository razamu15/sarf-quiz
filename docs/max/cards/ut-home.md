# ut-home · Home as three doors

*Branch `u/ut-home` · base `e2166b41` · kind: Screen + Component + wiring*

Top to bottom, Home is now: the wordmark, one sentence, a Quick practice card (switch + Start), one-line rows to
Practice, Tables and (with history) Stats, and the quotation.

## What was built

| file | what changed |
|---|---|
| `SarfQuiz/Glossary/QuizTerms.swift` | `DrillPreset.shortLabel`: Sound / Weak / Mazīd. `term` stays the full name and is what a screen reader says. |
| `Features/Home/HomeModel+Types.swift` | `LastDrill`: `.played(DrillPreset)`, `.noDrillYet`, `.unread`, each with its `quickPracticeDrill`. `SavedAnswers`: `.atLeastOne`, `.noneYet`, `.unread`. |
| `Features/Home/HomeDestination.swift` (new) | `.practice`, `.tables`, `.stats`. |
| `Features/Home/HomeModel.swift` | `quickPracticeDrill` (the switch), `savedAnswers`, `destinations`. `refresh()` moves the switch only when the last drill changed, so a drill the student picked survives a tab switch. `start(_:)` is unchanged. |
| `Features/Home/HomeHistoryReads.swift` (renamed from `HomeStatsReads`) | Two reads: `lastDrillPreset`, `storedQuestionCount`. |
| `Features/Home/AppModel+Home.swift` | `go(to: HomeDestination)`: sets `selectedTab` to `.practice` or `.tables`, or `tabStacks.home = .statsAndHistory`. These are the paths a tab tap and More's row already use. |
| `Features/Home/HomeScreen.swift`, `HomeQuickPracticeSection.swift`, `HomeDestinationsSection.swift` (new) | The new order. A largest-text preview. |
| `Features/Home/HomeWording.swift` | New sentences (below). The strip, kicker, pill and weakest-row words are gone. |
| `DesignSystem/Components/DrillCard.swift` | Now generic: title, line, `SegmentedRow`, Start, and a `Hint` with the reason when Start is off. The switch stops growing at the first accessibility size. |
| `DesignSystem/Components/ListRow.swift` | Two kinds: described (`subtitle:`) and one-line (`systemImage:`, a 38pt tile). The icon tile stops growing at the largest standard size. The unused `arabic:` slot is gone. |
| Gallery | The stat-strip bench is gone; "drill-card" is now "Home · Quick practice"; the list bench shows both row kinds. |
| wiring | `StatsService` loses `weakestCategory` and `questionsThisWeek`; `StatsAndHistoryCopy` loses `stripHint`. Doc lines that named the strip or hero now name what Home has. `SegmentedRow`'s Used by names Home's switch. |

### Deleted (every user checked first)

`HomeHeroSection`, `HomeDrillListSection`, `HomeStatsSection`, `StatStrip`, `StatStripContent`, `StatFigure`,
`WeakestQuestion`, `StatsService.weakestCategory`, `StatsService.questionsThisWeek`, `StatsAndHistoryCopy.stripHint`,
`DrillPreset.summary`, `drillPill`, and the kicker/strip words. Their tests went with them: `HomeStatsSectionTests`,
`StatStripTests`, `WeakestCategoryTests`, `QuestionsThisWeekTests`.

### Kept

- `StatsService.overallAccuracy()`: 7 test call sites use it to cross-check the Stats snapshot. Its doc now says so.
- `HomeWording.count`, `wholePercent`, `percent`: the Stats wording uses them (`FUTURE FIX, shared number wording`).
- `CannotStartReason.explanation`, the quote kinds, `screenTitle`.

## Every sentence worded

| where | the words |
|---|---|
| Under the wordmark, always | `The easiest way to learn ṣarf` |
| Card title | `Quick practice` |
| Card line | `Pick a set of verbs, then press Start.` |
| Switch (drawn / spoken) | `Sound` / `Sound verbs` · `Weak` / `Weak verbs` · `Mazīd` / `Mazīd fīhi` |
| Button | `Start` |
| Rows | `Build your own quiz` · `Look up a verb` · `See my weak spots` |
| Start off, under it (unchanged) | `None of this drill's verbs can be drawn yet.` · `This drill could not make a question.` |

## Choices made

| the choice | instead it could | where |
|---|---|---|
| "See my weak spots" pushes Stats over Home (`tabStacks.home`), as the old strip did; Back returns to Home. | Switch to More and push Stats there. | `AppModel.go(to:)` (CHOICE) |
| History unread → no row. Example: the store throws on the count; Home shows two rows and the switch still follows the last drill. | Show the row and let Stats show its own error. | `HomeModel.isShown` (CHOICE) |
| Last drill unread → the switch on Sound, kept apart from "no drill yet" in `LastDrill`. | Show no selection. | `LastDrill.quickPracticeDrill` (CHOICE) |
| The switch moves only when a *new* drill was played; a student's pick survives leaving Home and coming back. | Reset to the last drill on every visit. | `HomeModel.refresh()` |
| The sentence uses the `reading` style (italic serif). The mock-up's 20/27 upright serif is in no style. | Add a type style. | `HomeScreen` (CHOICE) |
| One-line rows keep the 64pt minimum (mock-up: 56). | A second minimum for one-line rows. | `ListRow.minHeight` |
| Row icons are the outlines of their tabs' icons (`slider.horizontal.3`, `tablecells`, `chart.bar`). | Other symbols. | `HomeDestinationsSection` (CHOICE) |
| DrillCard was reshaped, not deleted; ListRow lost its `arabic:` slot (no caller). | New components beside the old. | design system |
| At accessibility sizes the switch stays at the first accessibility size and the row icon at the largest standard size, so words stay whole (shots 3). | Let them grow; labels then break mid-word (`Soun` / `d`). | `DrillCard`, `ListRow` (ACCEPTED TRADE-OFF / CHOICE) |

## Needs the owner

1. **The weak spots row never shows in a release build.** The Stats page sits behind the dev lever Detailed stats
   (`settings.showsStatsAndHistory`, off by default), and the row follows it. Shots 2 and 6 had it on. Say if the row
   should show without the lever.
2. **Stats opens on Home's stack, not More's** (first choice above).
3. **The italic sentence** (fifth choice): fine, or add an upright 20/27 style?
4. Outside this unit: every other `SegmentedRow` still breaks words at AX5 (More's Appearance reads `Syst` / `em`).

## Tests run

- `ios/tools/agent-app-test.sh` with `-only-testing`: HomeModelTests, HomeModelDrillTests, HomeWordingTests,
  AppModelHomeTests, DrillCardTests, ListRowTests, ListGroupTests, PracticeHomeBenchTests, DesignSystemGalleryTests,
  StatsAndHistoryTests, HistoryRoundTripTests, QuestionCountsTests, StoredQuestionCountTests, AppModelOpenQuizTests,
  OverallAccuracyTests, LastDrillPresetTests, TabStacksTests: **93 tests in 17 suites passed**.
- After the largest-text fix: the Home, DrillCard, ListRow, ListGroup, bench, gallery and SegmentedRow suites,
  **51 tests in 10 suites passed**.
- SarfQuiz `QuizTermsTests`: 20 passed (new `drillShortLabels`).
- Covered: the switch's drill in each `LastDrill` case, a pick surviving a refresh, a new drill moving it, the row
  with the first answer, no row when Stats is off or the count is unread, every sentence, and each `go(to:)` landing
  (Practice tab, Tables tab, Stats pushed on Home).

## Screenshots (`docs/max/cards/ut-home-shots/`)

| shot | what |
|---|---|
| `1-first-launch-light/dark` | Fresh install: switch on Sound, two rows |
| `2-with-history-light/dark` | Seeded history, Detailed stats on, Weak picked: three rows |
| `3-largest-text-top-light/dark`, `3-largest-text-rows-light/dark` | AX5: sentence wraps, switch whole, rows wrap by word |
| `4-build-your-own-quiz-lands-*` | Practice tab |
| `5-look-up-a-verb-lands-*` | Tables tab |
| `6-see-my-weak-spots-lands-*` | Stats, pushed over Home (Home tab still selected) |

## Leaves for later

- `FUTURE FIX, shared number wording` (`HomeWording`): Stats borrows Home's number words.
- `FUTURE FIX, CategoryAccuracy's home`: only Results uses it now.
- A stale comment in `Features/Stats/StatsWording.swift` ("as Home's strip has it") and the `QuizType.term` doc
  ("Home's drill card (its second pill)"): both files were off limits.
- Merge risk: `PracticeHomeBench` and `QuizTerms` are also touched by the "Parse" rename unit.

## Not checked

- **VoiceOver was not run.** The spoken drill names are tested as data, not heard.
- **Reduce Motion** was not switched on.
- **A drill that can't start** was seen only in the gallery bench and tests, not in the app.
- **Dark shots used the app's own Night setting.** The app defaults to Paper, so the simulator's dark appearance
  (and `agent-screen-shot.sh … dark`) leaves it light.
