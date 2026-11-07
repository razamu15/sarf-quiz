# skeleton-recount · the live recount skeleton

*Branch `u/skeleton-recount` · base `d7e102e` · kind: Skeleton · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

- **Read the page's fifteen decisions** before S5.2–5.3 starts. Decisions 2 (a count keeps its pool, and Start plays
  it), 5 (a replaced walk runs to its end) and 6 (a count is stale when its plan is not the draft's) shape the most
  code after them.
- **Decision 7: the first count runs on the main thread**, once, when the model is made at launch. It takes about
  3 ms (7 ms in a debug build) on the Mac for the first-open plan. Say if you would rather it ran off the main actor
  too. The bar would then need a "no count yet" state the design doesn't have.
- **Voice with no tense ticked.** The JS disables the Voice chips (`practice-classic.js:68`). The spec names only the
  amr-only case (`03-practice.md:116`). The page tells S5.4–5.5 to port the JS until you decide.
- **The timings on the page ran S3.1's walk**, from S3.1's branch, in a scratch copy. S3.1 is not in this unit's base.

## What it is

The shape of the live recount, as two Swift types with doc comments and no logic: `CountedSetup`, one count of a
Practice setup, and `SetupCounter`, what makes one. **The page to read is
[`docs/max/skeletons/live-recount.md`](../skeletons/live-recount.md)**: what asks these types, the picture, every
field traced to a question, the signatures S5.2–5.3 and S5.4–5.5 fill and which files each owns, which Swift
concurrency feature each part uses, and the decisions.

## Picture

```
 PracticeModel (@MainActor, S5.2–5.3)
   a change ─▶ cancel the running Task ─▶ Task { await counter.recount(plan) }   @concurrent, off the main actor
                                             └▶ CountedSetup ─▶ shown only if its plan is still the draft's
   counted: CountedSetup   pool · relevance · questionCount        (plan, isEmpty read off them)
              ├─▶ the setup bar: the count, the ticks, the retired lines, Start enabled
              └─▶ Start: plays its pool
 SetupCounter   lexicon · conjugation      count(_:) at once · recount(_:) off the main actor
```

## Builds on

`PlanDraft` (S5.1); `QuizPlan` (S2.1). From the pool skeleton: `WordPool`, `PoolContents`, `ChartCellSummary`,
`DerivedNounSummary`, `Relevance`, `RetiredRule`, `ParseAxisRule`, `QuestionRule`, `QuestionCount`. From SarfCore:
`LexiconService`, `ConjugationService`. In signatures only: S3.1's `WordPool(plan:lexicon:conjugation:)`, S3.3's
`Relevance(of:droppedForSession:)` and `QuestionCount(of:)`.

## Files

| file | owns | used by |
|---|---|---|
| `SarfQuiz/Sources/SarfQuiz/Recount/CountedSetup.swift` | one count: its pool, what it asks, how many; its plan and `isEmpty`, read off them | the Practice model, the setup bar, Start |
| `SarfQuiz/Sources/SarfQuiz/Recount/SetupCounter.swift` | what counts a setup: the lexicon and the service | the Practice model |
| `SarfQuiz/Tests/SarfQuizTests/CountedSetupTests.swift` | 6 tests: every field by name; the plan read off the pool; empty or not, in both units; crossing to another task | gates 1, 2 |
| `SarfQuiz/Tests/SarfQuizTests/SetupCounterTests.swift` | 3 tests: the lexicon and the service kept; crossing to another task | gates 1, 2 |
| `docs/max/skeletons/live-recount.md` | the reading page | you, S5.2–5.3, S5.4–5.5, S5.6 |

## Read these first

1. **The page, section f**: twelve decisions, then three shorter ones, each with the JS, the spec and an example.
2. **The page's section e, its last table**: which Swift concurrency feature each part uses, in plain words.
3. **`CountedSetup.plan`**: the one fact that tells a count of the draft from a count of an older draft.
4. **`CountedSetup.isEmpty`**: read off the count, so Write the word with no word to write disables Start.
5. **The `ACCEPTED TRADE-OFF` on `SetupCounter`**: a replaced walk runs to its end, with the numbers behind it.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A recount takes the plan, `draft.plan(playableTypes:)`, the call Start makes | the draft and the playable types; a key with no length | yes — S5.2–5.3 | page decision 1 |
| A count keeps its pool, and Start plays it with no second walk | the plan, relevance and count only, and Start walks again, as the JS; only the pool | yes — S5.2–5.3, S5.6 | `CountedSetup.pool`, decision 2 |
| Which chips can't apply is the draft's, read in the frame of the tap: `voiceApplies`, `moodApplies`, `chartAxesApply` | in the count; disabling chips the pool has no words for | yes — S5.4–5.5 | page decision 3, section e |
| The counter lives in SarfQuiz, in its own file, tied to no actor; `recount` is `@concurrent`; the model is `@MainActor` and holds the task | in the app; an actor; `Task.detached` in the model | yes — S5.2–5.3 | `SetupCounter`, decision 4 |
| A newer change cancels the older recount; the count looks at cancellation once, before its walk; a started walk runs to its end | a walk that stops part way; a 100 ms wait before each walk | yes — S5.2–5.3 | `SetupCounter`'s `ACCEPTED TRADE-OFF`, decision 5 |
| A count is stale when its plan is not the draft's, checked on the main actor when it lands | `Task.isCancelled` after the await; a change number | yes — S5.2–5.3 | `CountedSetup.plan`, decision 6 |
| The bar shows the last count that landed, with no spinner or dimming; the first count is made at once, so there is always one | dim it; a spinner; an optional count and a "no count yet" bar | yes — S5.2–5.3, S5.4–5.5 | page decision 7 |
| Start looks as the count shown says; a tap waits for the draft's count and plays its pool if it isn't empty | disable Start while a recount runs; play a stale count | yes — S5.6 | page decision 8, `currentCount()` |
| The model takes its recount as a function; tests hand it a `HeldRecount` actor that holds each plan's count until the test lets it through | real recounts only; a protocol; sleeps | yes — S5.2–5.3 | page decision 9 |
| Every change recounts, the length too, so the counted pool's plan has the length Start runs | skip the walk on a length tap | yes — S5.2–5.3 | page decision 10 |
| `isEmpty` is read off the count, not the live kinds | empty when nothing is live; the JS's tick over a zero count | yes — S5.4–5.5, S5.6 | `CountedSetup.isEmpty`, decision 11 |
| A setting that changes what is playable is caught on the screen's appearing, by `recountIfOutOfDate()` | `AppModel` recounts Practice; recount on every appearing | yes — S5.2–5.3, S5.6 | page decision 12 |
| The names `CountedSetup`, `SetupCounter`, `count`, `recount`, `counted`, `runningRecount` | `RecountResult`; one `count` with an `async` twin | yes | page decision 13 |
| `CountedSetup`'s memberwise init is internal | public | yes — the app's tests use the real counter | `CountedSetup.init`, decision 14 |

## Proof

- **SarfQuiz:** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **206 tests in 34 suites passed** (197
  in 32 at the base; 9 new in 2), with the base's one known issue (`FixtureTests`). No warnings.
- **Each commit alone**, its tree exported to scratch: `9321bd5` 203 tests in 33 suites; `d79c32a` 206 in 34.
  `16c7282` is the page only.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue. Untouched.
- **App:** `ios/tools/agent-app-test.sh`: **437 tests in 63 suites passed**, `** TEST SUCCEEDED **`. Unchanged,
  because the app doesn't use these types yet. The only warnings are the App Intents tool's and the one already in
  `ChartPickersSection.swift:43`. Log: `$TMPDIR/sprint-skeleton-recount/app-test.log`.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date. No engine or
  JS change, so no parity snapshot.
- **Files:** `unit-files.sh <worktree> d7e102e` lists the page, the two types and their two test files, then this card.
  No `wiring:` commit.
- **The concurrency, scratch-tested** in `$TMPDIR/sprint-skeleton-recount/probe/`: a package with the same Swift 6
  settings, holding a counter and a `@MainActor @Observable` model of the page's shape. Three tests pass: the
  `@concurrent` recount runs off the main thread and the first count on it; a recount cancelled before it starts
  throws `CancellationError`; with a held recount, the newer count, let through first, is shown, and the older,
  landing after it, is dropped.
- **The timings**, from S3.1's walk in a scratch copy of its branch (`$TMPDIR/sprint-skeleton-recount/s3-1-copy/`, the
  test `RecountTimingProbe`), five walks each on the Mac: first open 2.8–2.9 ms release, 6.9–7.2 ms debug; sound
  verbs in every chart 10.6–10.8 ms and 25.3–25.7 ms; the widest pool, 54,566 cells, 82.3–83.4 ms and 268.5–282.4 ms.
- **Five breaks of my own**, each in a scratch copy (`$TMPDIR/sprint-skeleton-recount/breaks/`), put back and checked
  with `cmp`. The checker's gate 2 is separate.

  | break | caught by |
  |---|---|
  | `isEmpty` is `count < 0` | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive`, `aCountOfNoWordsIsEmpty` |
  | `isEmpty` is never true for `.questions` | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
  | `isEmpty` is read off the live kinds | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
  | `plan` loses its length | `itsPlanIsItsPools`, `aCountComesBackFromAnotherTask` |
  | the init stores `.words(0)` | `aCountKeepsWhatItWasMadeWith`, `aCountWithWordsIsNotEmpty`, `aCountComesBackFromAnotherTask` |

**Not checked:** The probe ran on the Mac only, not the iOS simulator. The section e signatures were compiled only as
the probe's stand-ins of the same shape, not against the real types, because S3.1 and S3.3 are not in the base. No
count was timed on the simulator or a phone; the simulator numbers on the page are S3.1's.

## Checker found

*Written by the checker, not the writer.*

## Wiring

None.

## Leaves for later

- **S5.2–5.3** fills `SetupCounter.count(_:)` and `recount(_:)` in SarfQuiz, and writes the Practice model, its tests
  and the `HeldRecount` actor in the app, with a `wiring:` commit for `AppModel.swift`. Section e names every file.
- **S5.4–5.5** writes `PlanDraft+Applies.swift` and the sections. Its setup bar section reads `isEmpty` for the
  "Nothing — widen the selection" line, and says what it does with a `noWordFitsEveryRow` reason, which Practice
  never makes.
- **S5.6** calls `recountIfOutOfDate()` when the screen appears, and `currentCount()` on Start.
- **The first Practice build should time a tap on the widest pool on a phone.** If the count lags, a fix unit adds a
  walk that stops part way (the page's decision 5 a).
- **No `FUTURE FIX` was added.** One `ACCEPTED TRADE-OFF`, on `SetupCounter`: a replaced walk runs to its end.
