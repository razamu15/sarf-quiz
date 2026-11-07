# skeleton-run · the quiz run skeleton

*Branch `u/skeleton-run` · base `7266046` · kind: Skeleton · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

- **Read the page's decisions** before S4.6–4.7 starts: [`docs/max/skeletons/quiz-run.md`](../skeletons/quiz-run.md),
  section f. Decisions 1, 3, 6 and 7 shape the most code after them.
- **Decision 1 needs a shared file.** `QuizRun` is `@MainActor @Observable` in SarfQuiz, as `IOS_PORT_PLAN` S4.7 and
  `TECHNICAL_PLAN` A.6 have it. Observation needs macOS 14 on the Mac, so the `wiring:` commit adds `.macOS(.v14)` to
  SarfQuiz's `Package.swift`. Without it `swift test` can't build the run. The app is iOS only and is not affected.
- **Decision 6: what makes a question a repeat.** Built: the kind and the cell (`category`, `wordSpec`). Measured,
  the JS key ends an endless *Write the word* session after **14 questions**, on any pool; a set length of 20 gets 14.
  The cost of the default: تَنْصُرُ as she and later as you (m) is the same card twice, in about 0.7% of endless
  parse cards (730 of 100,000), and in about 0.2% of Sound and Weak verbs drills and 0.04% of Mazīd drills (40,000
  each), where the JS drill never repeats a word. Alternative (c) keys a card
  that shows a word on that word, and keeps the drills' rule. Say which.
- **Decision 3: a Home drill is a plan, drawn by the same stream as Practice.** So Same setup again is one call
  whatever came before; a second round saves `replay` (ledger D6), which doesn't say which drill. The drill gives up
  its own "no spelling twice" loop (`drills.js:95–108`), which decision 6's numbers price.
- **Decision 7 replaces a default you approved.** The pool skeleton's decision 9 left *when* to drop a row to this
  skeleton, with a default: at the first failed draw. Ledger D6 approved it, and `PARSE_CARD_PLAN_v1.md:293` says the
  same ("when the draw fails"). That is the page's (a). Built instead: (c), where the JS gives up, 250 failures in a
  row, all of them "no word fits every live row". The reason: in a pool where one verb in 31 takes an object, (a)
  drops Voice in about half of all ten-card sessions (1 − 0.927¹⁰ ≈ 53%), though the next draw would almost always
  find a word. *Which* row is dropped is the approved default, unchanged. Say if (a) stands: it changes the page and
  one doc comment, since nothing draws yet.
- **Not this unit's file:** `QuestionSamples`' `Used by:` lines leave out the run's tests that use it
  (`QuizRunTests`, `QuizRunSamples`, `QuestionSourceTests`, `QuestionStreamTests`, `RecentQuestionTests`,
  `QuizRunObservationTests`, `RunPublicAccessTests`).
- **A JS finding, not fixed:** the stream's key has no word for a *Write the word* prompt (`quiz-run.js:41`,
  `question.js:77`), so the prototype's endless *Write the word* ends after 14. Not this unit's file; listed under
  *Leaves for later*.

## What it is

The shape of one quiz session, as Swift types with doc comments and no logic: the run, where its questions come from,
what makes a repeat, the score, and what it tells history. **The page to read is
[`docs/max/skeletons/quiz-run.md`](../skeletons/quiz-run.md)**: what asks these types, the picture, every field traced
to a question, the signatures S4.6–4.7, S4.9, S4.10, S6.1 and S7.2 fill, with the files each one owns, and twenty
decisions.

## Picture

```
 QuizRun  @MainActor @Observable, SarfQuiz/Run
   sessionKind · pool (→ plan) · source · questions · currentIndex · submission · answers · endedAt · recorder · now
   source: QuestionSource   .drawnAtStart(droppedForSession) · .drawnOneAtATime(QuestionStream) · .given
            QuestionStream  droppedForSession · recentQuestions: [RecentQuestion] · random: any RandomSource
   read off them: plan · currentQuestion · currentAnswer? · isEndless · total? · hasNext · score: QuizScore · droppedForSession

 start(drawingFrom: pool, as: kind, …)  Practice · a drill · Same setup again
 start(asking: misses, from: pool, …)   Drill these again
 next: QuestionStream.next ─▶ Relevance(of:droppedForSession:) ─▶ QuestionDispatch ─▶ a builder
 SessionRecorder  open · record · close ─▶ (app) HistoryRecorder ─▶ HistoryService      NoHistoryRecorder for tests
```

## Builds on

`QuizPlan`, `WordSpec` (S2.1). `Question`, `Answer`, `Submission`, `OptionKey`, `ParseAxis`, `QuestionCategory`,
`RandomSource`, and `grade()` on the page (the Question and Answer skeleton). `WordPool`, `ChartCellSummary`,
`Relevance`, `RetirementReason.noWordFitsEveryRow`, and on the page `Relevance(of:droppedForSession:)` (the pool
skeleton). `SessionKind`, `DrillPreset`, and on the page `HistoryService` (the saved-records skeleton).

## Files

| file | owns | used by |
|---|---|---|
| `docs/max/skeletons/quiz-run.md` | the reading page | you, S4.6–4.7, S4.9, S4.10, S6.1, S7.2 |
| `SarfQuiz/Run/QuizRun.swift` | one session: its fields, and what the screens read off them | Practice, Home, Results (start one), the Quiz and Results models |
| `SarfQuiz/Run/QuestionSource.swift` | drawn at the start, drawn one at a time, or given | QuizRun |
| `SarfQuiz/Run/QuestionStream.swift` | what drawing remembers; its two numbers, 30 and 250 | QuizRun |
| `SarfQuiz/Run/RecentQuestion.swift` | what makes two questions the same | QuestionStream |
| `SarfQuiz/Run/QuizScore.swift` | words right out of words answered | the quiz bar, Results |
| `SarfQuiz/Run/SessionRecorder.swift` | open, record, close | QuizRun, the app's recorder |
| `SarfQuiz/Run/NoHistoryRecorder.swift` | a recorder that keeps nothing | tests, previews |
| `Tests/…/QuizRunTests`, `QuestionSourceTests`, `QuestionStreamTests`, `RecentQuestionTests`, `QuizScoreTests`, `SessionRecorderTests` | every stored field by name; the setters another file of SarfQuiz needs; what is read off them; the two numbers | |
| `Tests/…/RunConcurrencyTests` | the run is `Observable`; the run and a recorder are on the main actor; the rest is `Sendable` | |
| `Tests/…/QuizRunObservationTests` | a view that read a field an intent changes is told when it changes: the five public fields, and the source through `droppedForSession` | |
| `Tests/…/RunPublicAccessTests` | with a plain `import SarfQuiz`, as the app has: every read of a run, a score's three numbers, the recorder that keeps nothing | |
| `Tests/…/QuizRunSamples` | the plans, pool, hand-made run, clock and answers they share | |
| `Tests/…/SteppingRandomSource` | the same numbers every run | the stream tests |
| `Tests/…/RecorderKeepingALog` | a recorder that keeps a line for each call | the run and recorder tests |
| `ios/Packages/SarfQuiz/Package.swift` | *wiring:* `.macOS(.v14)` | `swift test` |

## Read these first

1. **The page, section f**: ten decisions, then ten shorter ones, each with the JS, the spec and an example.
2. **`QuizRun`**: the ten fields and the eight things read off them. The doc comment's example is one moment of a
   first-open session. Who can see and set each field is the table in the page's section c.
3. **`QuestionSource`**: why the case, not the plan, says a run is endless (Drill these again after an endless run).
4. **`RecentQuestion`**: the repeat key, its `ACCEPTED TRADE-OFF`, and decision 6.
5. **`SessionRecorder`**: the three calls S7.2 hooks into, and why none throws.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `QuizRun` is `@MainActor @Observable` in SarfQuiz; SarfQuiz's package names macOS 14 | in the app; a plain struct observed through the Quiz model; `@available` on the class | yes — S4.6–4.7, S4.10, S6.1 | `QuizRun`, decision 1, the wiring |
| The app reads a run and never sets it. The fields an intent changes are `public internal(set)`, and `source` is internal, so the starts and intents can live in their own files | `private(set)`, with the starts and intents in `QuizRun.swift` | yes — S4.7 | `QuizRun`, page §c |
| `QuizRun`'s init is internal: a run comes from the two starts; tests make one by hand | a public init the app could call | yes — S4.7, S4.10 | `QuizRun.init` |
| Dispatch is `QuestionDispatch.question(from:asking:using:)`, relevance handed in, a `switch` over the category | work out relevance itself, as the JS; a table of builders | yes — S4.6 | page §e, decision 2 |
| Two starts, a pool handed in: drawing (with a kind) and asking (always `drillTheMisses`); a Home drill is a plan drawn by the stream | each starter draws, as the JS; the run walks the pool | yes — S4.7, S4.9, S5.3, S6.1 | page §e, decision 3 |
| The source is one of three cases, and its case says whether the run is endless | stream fields on the run; endless read off the plan | yes — S4.7, S4.10 | `QuestionSource`, decision 4 |
| A set length is drawn at the start; endless draws the next in `check()`; `hasNext` only reads | draw each when reached; draw at `advance()` | yes — S4.7, S4.10 | decision 5 |
| A repeat is the same kind about the same cell | the JS key (ends *Write the word* at 14); the word a card shows | yes — S4.7 | `RecentQuestion`, decision 6 |
| A row is dropped where the JS gives up, the first in card order whose requirement left out lets a word through; a set length draws again without it, from an empty window. **This replaces the pool skeleton's approved default, the first failed draw** | at the first failed draw (the approved default, ledger D6); after 3 | yes — S4.7, S4.10 | `QuestionStream`, decision 7 |
| `SessionRecorder`: three `@MainActor` calls that don't throw | closures; throwing calls; the run holds the history service | yes — S4.7, S7.2 | `SessionRecorder`, decision 8 |
| The stream keeps the random source as `any RandomSource`; a given run has none | a generic `QuizRun<Random>`; `inout` on each intent | yes — S4.7 | `QuestionStream.random`, decision 9 |
| The walk is off the main thread before a run; the run draws on the main actor | draw ahead on a background task; an actor | yes — S4.7, S5.3 | decision 10 |
| What the app can see is pinned by one test file with a plain `import SarfQuiz`. The hand-made run moved into `QuizRunSamples`, and its source is given unless a test says otherwise, so that file never names an internal type | a clause under *Not checked*; a second sample that wraps the call | no | `RunPublicAccessTests`, `QuizRunSamples.handMadeRun` |
| Observation is checked with `withObservationTracking` inside Swift Testing's `confirmation`, one line per field, each failing at its own line | a flag behind a lock; one test per field; `source` read directly, which the app never does | no | `QuizRunObservationTests` |
| The run's actor and `Sendable` checks sit in one test file, `RunConcurrencyTests`, with its own private `requireSendable`, as `SendableTests` does for the pool | each check in its type's own test file, which needs a copy of `requireSendable` in four files; the `let _: any Sendable.Type` line the first pass used | no | `RunConcurrencyTests` |
| Decisions 11–20 on the page: picks as one `Submission` on the run, a clock handed once, the pool kept and the plan read off it, the score in words, `end()` once, every miss in order, 30 and 250 as data, `nil` from an empty start, no `startedAt`, a public `NoHistoryRecorder` | as each row says | yes — S4.7, S4.10, S6.1 | page §f |

## Proof

**Fix round 3**, the last (ledger D4), at the card's commit. The one finding of recheck 2, and how it was closed:

| # | finding | closed by |
|---|---|---|
| 15 | an endless run's `hasNext` is pinned by no test | `5952aa7`: `anEndlessRunHasANextOnlyOnceItIsDrawn`. A hand-made endless run with one question, answered, has no next: its check drew nothing, so the pool ran dry. With a second question drawn, it has one. `0783a3f`: the page's decision 5 gives the dry case, with `quiz-run.js:124`, and names the test; section c's list names it too. |

No source file changed this round: `git diff c697e45..HEAD -- ios/Packages/SarfQuiz/Sources` is empty. *Files* and
*Choices to veto* are unchanged: the test goes in `QuizRunTests`, and the round makes no new choice.

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **210 tests in 39 suites pass** (176 in 30 at the
  base; 34 new). The one known issue is the base's `FixtureTests`. HEAD's `ios/Packages`, exported to scratch and
  built clean with `--build-tests`, gives no `warning:` lines.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **362 tests in 75 suites pass**, with the base's one
  known issue. SarfCore is untouched.
- App tests, `ios/tools/agent-app-test.sh` on the agents' simulator, on the worktree at `0783a3f`, with no break made
  while it ran: **437 tests in 63 suites pass**, `TEST SUCCEEDED`. Its build shows no warning that is not the App
  Intents tool's. This round changes a package test file and the page, which the app does not build.
- `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**. `git diff 7266046..HEAD --
  web-prototype ios/Packages/SarfCore ios/Awzan` is empty.
- `ios/tools/unit-files.sh <worktree> 7266046`: the same 21 files as round 2, every one new: 7 in `Run/`, 12 in the
  package's test folder, the page and this card. `Package.swift` alone in the `wiring:` commit.
- This round's breaks, one at a time, each put back with `git checkout`:

  | break | caught by |
  |---|---|
  | R2-1: `hasNext` is `isEndless \|\| currentIndex + 1 < questions.count`, so a dry endless run shows *Next* | `anEndlessRunHasANextOnlyOnceItIsDrawn`, `QuizRunTests.swift:136` |
  | the other way: `!isEndless && currentIndex + 1 < questions.count`, so an endless run never has a next | the same test, `:137` |

**Fix round 2**, at `c697e45`. Each finding of recheck 1, and how it was closed:

| # | finding | closed by |
|---|---|---|
| 12 | `isEndless` read off the plan passes every test | `bcbe254`: `theMissesOfAnEndlessSessionHaveASetLength`. A given run made from the endless plan is not endless, and its total is its two questions. Decision 4's (b) now names the test. |
| 13 | a field that observation ignores passes every test | `270bb02`: `QuizRunObservationTests`. For each field an intent changes, a `withObservationTracking` read, then the change, inside a `confirmation` that expects the reader to be told once. The source is read through `droppedForSession`, as the app reads it. |
| 14 | a public read or init made internal passes every test | `d1f89fb`: `RunPublicAccessTests`, with a plain `import SarfQuiz`. It reads the app's column of section c's table and makes a `NoHistoryRecorder`. Before it, `fc42b4c` moved the hand-made run into `QuizRunSamples` so that file can get a run. Its source is given unless a test says otherwise, so the file never names `QuestionSource`. |

`e7ef5b4`: the page's section c names the three new tests and what a plain import pins. No source file changed
this round: `git diff 4255d10..HEAD -- ios/Packages/SarfQuiz/Sources` is empty.

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **209 tests in 39 suites pass** (176 in 30 at the
  base; 33 new, in 9 new suites). The one known issue is the base's `FixtureTests`. HEAD's `ios/Packages`, exported
  to scratch and built clean with `--build-tests`, gives no `warning:` lines.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **362 tests in 75 suites pass**, with the base's one
  known issue. SarfCore is untouched.
- App tests, `ios/tools/agent-app-test.sh` on the agents' simulator, run on a `git archive` of `e7ef5b4` in scratch
  so no break could land in the build: **437 tests in 63 suites pass**, `TEST SUCCEEDED`. `c50e81d` changes only
  comments in a package test file, which the app does not build. The one warning that is not the App Intents
  tool's is the known one in `ChartPickersSection.swift:43`, not this unit's.
- Each of this round's commits alone, its `ios/Packages` exported to scratch: `fc42b4c` 204 · `bcbe254` 205 ·
  `270bb02` 206 · `d1f89fb` 209 · `c50e81d`, the samples' `Used by:` lines only, 209. `e7ef5b4` is the page only.
- `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**. `git diff 7266046..HEAD --
  web-prototype ios/Packages/SarfCore ios/Awzan` is empty.
- `ios/tools/unit-files.sh <worktree> 7266046`: 21 files in the unit's own commits, every one new: 7 in `Run/`, 12
  in the package's test folder, the page and this card. `Package.swift` alone in the `wiring:` commit.
- This round's breaks, one at a time, each put back with `git checkout`:

  | break | caught by |
  |---|---|
  | N1: `isEndless` is `pool.plan.length == .endless` | `theMissesOfAnEndlessSessionHaveASetLength`, `QuizRunTests.swift:103` |
  | `total` is nil when the plan is endless | the same test, `:104` |
  | N2: `@ObservationIgnored` on `submission` | `everyFieldAnIntentChangesIsObserved`: "Confirmation was confirmed 0 times", at `QuizRunObservationTests.swift:33` |
  | the same on `source`, `questions`, `answers`, `currentIndex`, `endedAt`, one at a time | the same test, each at its own line: `:28`, `:30`, `:31`, `:32`, `:34` |
  | N3: `currentIndex`'s read internal | build: `RunPublicAccessTests.swift:18`, "'currentIndex' is inaccessible due to 'internal' protection level" |
  | 19: `NoHistoryRecorder.init` internal | build: `RunPublicAccessTests.swift:42`, "'NoHistoryRecorder' initializer is inaccessible" |
  | every other public read of `QuizRun` internal, one at a time: `sessionKind`, `pool`, `questions`, `submission`, `answers`, `endedAt`, `plan`, `currentQuestion`, `currentAnswer`, `isEndless`, `total`, `hasNext`, `score`, `droppedForSession` | build: `RunPublicAccessTests.swift`, each at the line that reads it (`:15`–`:28`, `:35`) |
  | `QuizScore`'s `correct`, `answered`, `wrong` internal, one at a time | build: `RunPublicAccessTests.swift:35`, `:36`, `:37` |
  | `SessionRecorder` internal | build: `RunPublicAccessTests.swift:42`, "cannot find type 'SessionRecorder' in scope" |
  | `QuizRun` internal | build: `RunPublicAccessTests.swift:15` |

**Fix round 1**, at `4255d10`. Each finding of the first check, and how it was closed:

| # | finding | closed by |
|---|---|---|
| 1 | S4.7's files can't set the run's fields | `13d6fd4`: `public internal(set)` on the five, an internal `var source`, a `CHOICE:`, and `anotherFileOfTheModuleCanSetWhatAnIntentChanges`, which sets each from another file. The page's section c has a table of who sees and sets what (`1f9c882`). Two card rows for the setters and the internal init. |
| 2 | three breaks no test catches | `d256d5b`: `RunConcurrencyTests` with `requireObservable(QuizRun.self)`, `requireSendable(QuizRun.self)`, `requireSendable(RecorderKeepingALog.self)` |
| 3 | decision 7 replaces an approved default | `1f9c882`: decision 7 says so and quotes the default; *Needs the owner* asks |
| 4 | the drill's length | `1f9c882`: S4.9 names it as a change from `planOf` |
| 5 | decision 16's citation | `1f9c882`: `05-results.md:72` and `:84` |
| 6 | D6 and the drills | `1f9c882`: one bullet in decision 3 |
| 7 | the doc example's "10 words" | `ddf7bc1` |
| 8 | the repeat rates are noisy | `a20ca16`: runs ten times larger, given as ranges |
| 9 | test helpers | `bb08ea4`: one type per file, `Used by:` on every sample, the copy named in a `FUTURE FIX`. `d256d5b`: the Sendable checks use `requireSendable`. `QuestionSamples` is not this unit's: under *Needs the owner*. |
| 10 | the redraw's window | `1f9c882`: the redraw starts from an empty window |
| 11 | commit order | answered under *Checker found* |

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **204 tests in 37 suites pass** (176 in 30 at the
  base; 28 new). The one known issue is the base's `FixtureTests`. The code at `d256d5b`, where it stays, exported to scratch and
  built clean with `--build-tests`, gives no `warning:` lines.
- This round's breaks, one at a time, each put back:

  | break | caught by |
  |---|---|
  | `questions` back to `private(set)` | build: `QuizRunTests.swift:53`, "'questions' setter is inaccessible" |
  | `currentIndex` back to `private(set)` | build: `QuizRunTests.swift:55` |
  | `submission` back to `private(set)` | build: `QuizRunTests.swift:56` |
  | `answers` back to `private(set)` | build: `QuizRunTests.swift:54` |
  | `endedAt` back to `private(set)` | build: `QuizRunTests.swift:57` |
  | `source` back to `private(set)` | build: `QuizRunTests.swift:52` |
  | `QuizRun` without `@Observable` | build: `RunConcurrencyTests.swift:26`, "requires that 'QuizRun' conform to 'Observable'" |
  | `QuizRun` without `@MainActor` | build: `RunConcurrencyTests.swift:32`, "'QuizRun' does not conform to the 'Sendable' protocol" |
  | `SessionRecorder` without `@MainActor` | build: `RunConcurrencyTests.swift:38`, "'RecorderKeepingALog' does not conform to the 'Sendable' protocol" |

**First pass**, for the record:

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: 203 tests in 36 suites passed (27 new). No
  warnings.
- Each commit's tree alone, exported to scratch: `7fafe23` 178 · `d0039a3` 193 · `27a6627` **does not build** on the
  Mac ("'Observable()' is only available in macOS 14.0 or newer"): the run needs the `wiring:` commit after it, as
  the brief orders them · `eafc6d2` 203. `7f5a418` and `fa11c34` are the page only.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **362 tests in 75 suites pass**, with the base's one
  known issue, in both rounds. SarfCore is untouched.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **437 tests in 63 suites pass**,
  `TEST SUCCEEDED`, at `fa11c34`, and again in this round with the code at `d256d5b`, where it stays. So the app
  builds with SarfQuiz's new platform line, and the observed run compiles for iOS. The first pass's one warning that
  was not the App Intents tool's was the known one in `ChartPickersSection.swift:43`, not this unit's; this round's
  build shows only the App Intents tool's.
- JS untouched (`git diff 7266046..HEAD -- web-prototype ios/Packages/SarfCore ios/Awzan` is empty). Run anyway, in
  both rounds: `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**.
- `ios/tools/unit-files.sh <worktree> 7266046`: 19 files in the unit's own commits, every one new: 7 in `Run/`, 10
  in the package's test folder, the page and this card. `Package.swift` alone in the `wiring:` commit.
- The page's numbers, from scratch runs of the JS in `$TMPDIR/sprint-skeleton-run/`: `stream.mjs` (an endless
  *Write the word* session ends after 14; parse, meaning and derived go past 500), `repeats.mjs` (a spelling twice
  in a drill: 0.23% · 0.33% · 0.10% of 4,000 each through the stream, 0% through `buildDrill`; 128 of 20,000 endless
  first-open cards repeat a word from the 29 before; the checker's run of it gave 0.13% · 0.13% · 0.05% and 148), and
  in this round, ten times larger, the figures the page now gives: `repeats-wide.mjs` (40,000 drills each: Sound
  verbs 0.21%, Weak verbs 0.19%, `buildDrill` 0% for both; stopped in Mazīd, where each `buildDrill` walks the
  pool), `drills-stream-wide.mjs` (Mazīd through the stream only: 15 of 40,000, 0.04%) and `endless-wide.mjs` (five
  sessions of 20,000: 0.68–0.80%, 730 of 100,000); and `timing.mjs` (widest pool: 142–164 ms a walk; a parse card
  145 µs, a meaning one 33 µs, a derived one 36 µs; *Write the word* 14 cards, then dry). A scratch package checked
  that `@Observable` fails on iOS-only platforms and builds with `.macOS(.v14)`, and that a stored
  `any RandomSource` opens for an `inout some RandomSource`.
- My own breaks, one at a time, each put back (the checker's gate 2 is separate):

  | break | caught by |
  |---|---|
  | `isEndless` false for a stream | `anEndlessRunHasNoTotal` |
  | a set length has no total | `aRunOfASetLengthHasATotal` |
  | `hasNext` true on the last question | `anotherQuestionFollowsUntilTheLast` |
  | the score counts every answer right | `theScoreCountsWords` |
  | a given run drops Voice | `theRowsDroppedAreTheSourcesOwn` |
  | an endless run drops nothing | `theRowsDroppedAreTheSourcesOwn` |
  | the answer on screen is the last one | `aQuestionHasAnAnswerOnlyOnceChecked` |
  | the question on screen is the first | `theQuestionOnScreenIsTheOneAtItsIndex` |
  | `wrong` is the right ones | `theWrongAreTheRest` |
  | the window is 31 | `aQuestionMustDifferFromTheLastThirty` |
  | the budget is 25 | `twoHundredAndFiftyFailuresInARowMeanTheEnd` |
  | every recent question is a parse card | `anotherKindOnTheSameNounIsAnotherQuestion` |
  | the run drops the submission it was given | `aRunKeepsWhatItWasMadeWith` |

**Not checked:** no logic exists, so nothing draws, grades, records, drops or ends. Dispatch, the stream's `next`, the
starts and the intents are signatures on the page and are not compiled. The cost of a card and of a drop in Swift is
not measured (S4.7 measures). The 7%, the half of all sessions and the 0.04% in decision 7 are arithmetic, not runs.
The repeat rates were measured with the JS key, which is the cell for a plan of one voice and one mood (the drills,
the first-open plan); for plans with more, the cell key lets more same-spelling cards through, and that is not
measured. Dispatch's calls into the builders follow the question-builder skeleton, written at the same time, which I
did not read. The JS numbers are Node on this Mac. An access level wider than the page's table (a public setter, a
public init) is seen by no test, so nothing pins it until the app's first caller. A narrower one stops the tests
building: a read or an init in `RunPublicAccessTests`, a setter in `QuizRunTests`. Observation is checked field by
field with `withObservationTracking`. No SwiftUI view is drawn, so a redraw itself is not seen; the Quiz screen is
the first that can show one.

## Checker found

*By the checker: first pass at `d58e216`, recheck 1 at `4255d10`, recheck 2 at `c697e45`, recheck 3 at `b7a51a2`,
the last (ledger D4). The checker changed no code. Everything below is reported, not fixed.*

`git status --short` was empty before the first break and is empty after the last, in all four passes. Each break
was put back with `git checkout -- <file>`, and the status was checked empty after each one.

### Findings

| # | finding | severity | state |
|---|---|---|---|
| 1 | S4.7's planned files can't set the run's fields | **high** | fixed |
| 2 | three breaks no test catches, and each one can be pinned | medium | fixed |
| 3 | decision 7's *when* changes an approved default, and the page doesn't say so | medium | fixed |
| 4 | the drill's plan length isn't the JS's, but the page calls it a literal port | low | fixed |
| 5 | decision 16 cites the wrong spec line | low | fixed |
| 6 | D6's "the Home drills port the JS as it is" is not addressed | low | fixed |
| 7 | `QuizRun`'s doc example calls the pool "10 words" | low | fixed |
| 8 | the measured repeat rates are noisy, and the page gives them as exact | low | fixed |
| 9 | test helpers: three types in one file, a copied source, a third Sendable idiom, missing `Used by:` | low | fixed |
| 10 | a set length's redraw after a drop doesn't say what the window holds | low | fixed |
| 11 | the page's second commit comes after the `wiring:` commit | low | answered |
| 12 | `isEndless` read off the plan passes every test, though decision 4 rejects exactly that | medium | fixed |
| 13 | a field that observation ignores passes every test | low | fixed |
| 14 | a public read or init made internal passes every test, and *Not checked* names only the wider case | low | fixed |
| 15 | an endless run's `hasNext` is pinned by no test: "always a next" passes every test | low | fixed |
| 16 | the question on screen and the score are read only when the last question is on screen and every question is answered | low | open: named under *Not checked* |
| 17 | no test reads `hasNext` on a run drawn at the start | low | open: named under *Not checked* |

### Recheck 3, at `b7a51a2`, the last

**Recheck 2's finding, checked again.**

15. **Fixed.** `anEndlessRunHasANextOnlyOnceItIsDrawn` makes two hand-made endless runs. One has one question,
    answered, and has no next. The other has a second question drawn, and has one. Break R2-1, made again, fails it
    at `QuizRunTests.swift:136`. Its reverse, where an endless run never has a next, fails it at `:137`. Decision 5
    now gives the dry case, and I checked its citation: `quiz-run.js:124` returns false when "the pool ran dry".
    Section c names the test.

**Breaks made again.** These are every break an earlier pass found uncaught, one at a time, each put back. No source
file changed since recheck 2 (`git diff c697e45..HEAD -- ios/Packages/SarfQuiz/Sources` is empty). Each break fails
where it failed before, except 21, which never failed.

| # | break | caught by |
|---|---|---|
| R2-1 | `hasNext` is `isEndless \|\| currentIndex + 1 < questions.count` | `anEndlessRunHasANextOnlyOnceItIsDrawn`, `QuizRunTests.swift:136` |
| R2-1b | the reverse: `!isEndless && currentIndex + 1 < questions.count` | the same test, `:137` |
| N1 | `isEndless` is `pool.plan.length == .endless` | `theMissesOfAnEndlessSessionHaveASetLength`, `QuizRunTests.swift:103` |
| N2 | `@ObservationIgnored` on `submission` | `everyFieldAnIntentChangesIsObserved`, `QuizRunObservationTests.swift:33` |
| N3 | `currentIndex`'s read internal | build: `RunPublicAccessTests.swift:18` |
| 19 | `NoHistoryRecorder.init` internal | build: `RunPublicAccessTests.swift:42` |
| 13 | `QuizRun` without `@Observable` | build: `RunConcurrencyTests.swift:27` |
| 14 | `QuizRun` without `@MainActor` | build: `RunConcurrencyTests.swift:33` |
| 17 | `SessionRecorder` without `@MainActor` | build: `RunConcurrencyTests.swift:39` |
| 21 | `questions` gets a public setter | nothing: 210 pass. The writer's *Not checked* names it: a wider access level is seen by no test |

**New breaks, one part over from the fix.** The fix builds a run no test had before: an endless run whose check
drew the next question, so `questions` runs one ahead of the index and of `answers`. Two breaks read the wrong one of
those. The third moves R2-1 from endless runs to runs drawn at the start.

| # | break | one over from | caught by |
|---|---|---|---|
| R3-1 | the question on screen is the newest drawn: `currentQuestion` is `questions.last!` | 15: the fix's run, where `questions` is ahead of the index | **nothing**: 210 pass (finding 16) |
| R3-2 | the score counts questions: `answered: questions.count` | 15: the same run, where `questions` is ahead of `answers` | **nothing**: 210 pass (finding 16) |
| R3-3 | a run drawn at the start reads `hasNext` off the plan's `.fixed` count | R2-1 (`hasNext` by source) and R2-2 (the plan's length for the run's) | **nothing**: 210 pass (finding 17) |

**16. Low, new: the question on screen and the score are read only when the last question is on screen and every
question is answered.** Every test that reads `currentQuestion` (`QuizRunTests.swift:45`, `:72`,
`RunPublicAccessTests.swift:23`) has its index on the last question, so `questions.last!` gives the same answer.
Every test that reads `score` (`QuizRunTests.swift:146`, `RunPublicAccessTests.swift:35`–`:37`) has one answer for
each question, so `questions.count` gives the same answer. Every session reaches the states where they differ: an
endless run after each check, and a run of a set length before its last question. With R3-1, an endless card's answer
sheet shows the next card, and a run of 10 shows its tenth question first. With R3-2, the endless bar's ✕ counts the
question just drawn, and a run of 10 quit after 3 scores out of 10. One line in each test would pin it:
`theQuestionOnScreenIsTheOneAtItsIndex` reading index 0 of two, and `theScoreCountsWords` scoring a run with two
questions and one answer, as the fix's `drewOne`.

**17. Low, new: no test reads `hasNext` on a run drawn at the start.** The two tests that read it for a set length
use given runs, and the fix's test uses endless ones. With R3-3, a Practice run whose pool gave 7 of the 10 asked
shows *Next* on its seventh question, and `advance()` then hits its "no next" stop. One line would pin it: a run drawn
at the start, with two questions and the ten-question plan, has no next once the second is on screen.

**Not checked, recheck 3.** Ledger D4 gives the unit no fourth round, so R3-1, R3-2 and R3-3 are named here, not
fixed. Until a test reads them, a run's question on screen is checked only when the last question is on screen, its
score only when every question is answered, and `hasNext` only on given and endless runs. Each is a one-line read,
and S4.7, which writes `check()` and `advance()`, is the first unit to put a run into the states where they differ.
Its tests should pin all three. Beyond that, the same as the first pass.

**Gates, re-run at `b7a51a2`.**

- SarfQuiz: **210 tests in 39 suites pass**, with the base's one known issue in `FixtureTests`. That matches the card.
  HEAD's `ios/Packages`, exported to scratch and built clean with `--build-tests`, gives no `warning:` lines.
- SarfCore: **362 tests in 75 suites pass**, with the base's one known issue.
- App tests with `agent-app-test.sh` on the agents' simulator: **437 tests in 63 suites, `TEST SUCCEEDED`**. I ran them
  on a `git archive` of `b7a51a2` in my scratch folder, so no break could land in the build. The one warning that
  isn't the App Intents tool's is the known one in `ChartPickersSection.swift:43`.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**. `web-prototype`, `SarfCore` and
  `ios/Awzan` have no diff from the base.
- `unit-files.sh <worktree> 7266046`: the same 21 files as recheck 2, with `Package.swift` alone in the `wiring:`
  commit. That matches the brief and the card. The round changed one test file, the page and the card.
- The card's round-3 *Proof* matches all of this, and its two breaks fail where it says.

**Checklist items checked on the fix round's diff:** 16, 19, 20, 21, 24, 25, 27, 28.
- On 24: the new test sits in `QuizRunTests`, beside the other `hasNext` test.
- On 20: the test's doc comment says what it checks. The page, not the code, cites `quiz-run.js:124`.
- On 25: finding 15's break is caught. Three new ones are not (findings 16 and 17).

**Verdict, recheck 3, the last.** Ready to merge. Finding 15 is fixed: R2-1 and its reverse each fail the new test.
Every break an earlier pass found uncaught is still caught, except 21, which the writer's *Not checked* names.
Findings 1–14 stay fixed, with 11 answered. **Still open, both low: 16 and 17**, three new breaks that pass all 210
tests. With no fourth round, they are named under *Not checked* above, each with the one-line test that would pin it.
Nothing high or medium is open.

### Recheck 2, at `c697e45`

**Recheck 1's findings, each checked again.**

12. **Fixed.** `theMissesOfAnEndlessSessionHaveASetLength` makes a given run from the endless plan, and expects it
    not endless, with a total of 2. Break N1, made again, fails it at `QuizRunTests.swift:103`. `total` read off the
    plan the same way fails it at `:104`. Decision 4's (b) now names the test.
13. **Fixed.** `QuizRunObservationTests` reads each field an intent changes inside `withObservationTracking`, changes
    it, and expects the reader to be told once. Break N2, made again, fails at `QuizRunObservationTests.swift:33`:
    "Confirmation was confirmed 0 times". `@ObservationIgnored` on `source` fails at `:28`, through
    `droppedForSession`. `aRunIsObserved`'s doc comment now says only what it checks.
14. **Fixed.** `RunPublicAccessTests` has a plain `import SarfQuiz`. Break N3, made again, stops the tests building
    at `RunPublicAccessTests.swift:18`: "'currentIndex' is inaccessible due to 'internal' protection level". Break 19
    stops it at `:42`: "'NoHistoryRecorder' initializer is inaccessible". As a spot check of the writer's list,
    `QuizScore.wrong` made internal stops it at `:37`. The hand-made run moved into `QuizRunSamples`, and no copy is
    left in `QuizRunTests`. I checked each sample's `Used by:` against its callers.

**15. Low, new: an endless run's `hasNext` is pinned by no test.** I set `hasNext` to
`isEndless || currentIndex + 1 < questions.count` (break R2-1), and all 209 tests pass. The two tests that read
`hasNext`, `anotherQuestionFollowsUntilTheLast` and `theAppReadsARun`, both use given runs. Section d says `hasNext` is read off
the index. Decision 5 says an endless run draws its next question in `check()`, so `hasNext` only reads. So when an
endless pool runs dry, `check()` adds nothing, and `hasNext` must be false. The JS returns false there too
(`quiz-run.js:124`, "the pool ran dry"). With the break, a dry endless session shows *Next* instead of *See
results*, and `advance()` then hits its "no next" stop. This needs no logic that isn't built yet. Fix: one test,
where a hand-made endless run with one question, answered, has no next, and with two questions it has one. Or one
clause under *Not checked*.

**Breaks made again.** These are the five that recheck 1 found uncaught, two variants from the writer's list, and
one spot check. One at a time, each put back.

| # | break | caught by |
|---|---|---|
| N1 | `isEndless` is `pool.plan.length == .endless` | `theMissesOfAnEndlessSessionHaveASetLength`, `QuizRunTests.swift:103` |
| N1b | `total` is nil when the plan is endless | the same test, `:104` |
| N2 | `@ObservationIgnored` on `submission` | `everyFieldAnIntentChangesIsObserved`, `QuizRunObservationTests.swift:33` |
| N2b | `@ObservationIgnored` on `source` | the same test, `:28` |
| N3 | `currentIndex`'s read internal: `var currentIndex` | build: `RunPublicAccessTests.swift:18` |
| 19 | `NoHistoryRecorder.init` internal | build: `RunPublicAccessTests.swift:42` |
| 21 | `questions` gets a public setter | nothing: 209 pass. *Not checked* names it, with the reason: a wider access level is seen by no test |
| — | `QuizScore.wrong` internal (spot check) | build: `RunPublicAccessTests.swift:37` |

**New breaks, one part over from the fixes:**

| # | break | one over from | caught by |
|---|---|---|---|
| R2-1 | `hasNext` true for every endless run: `isEndless \|\| currentIndex + 1 < questions.count` | 12: where endlessness is read | **nothing**: 209 pass (finding 15) |
| R2-2 | a set length's `total` is the plan's `.fixed` count, not the questions it holds | 12: the plan's length read in place of the run's | `aRunOfASetLengthHasATotal`, `QuizRunTests.swift:93`, for both sources; `theAppReadsARun`, `RunPublicAccessTests.swift:26` |
| R2-3 | `@Observable` swapped for a bare `: Observable` conformance, so `requireObservable` still builds but nothing is tracked | 13, and first-pass break 13 | `everyFieldAnIntentChangesIsObserved`, at each of its six lines (`:28`, `:30`–`:34`) |
| R2-4 | `QuizRun.init` made public | 14, the other way | the compiler: `QuizRun.swift:74`, "initializer cannot be declared public because its parameter uses an internal type" |

On R2-4: while `QuestionSource` is internal, a public init can't be written at all. So *Not checked*'s "a public init"
is pinned after all, by the compiler. That needs no change: the sentence is cautious, not wrong in a way that hides a
gap.

**Gates, re-run at `c697e45`.**

- SarfQuiz: **209 tests in 39 suites pass**, with the base's one known issue in `FixtureTests`. That matches the card.
  HEAD's tree, exported to scratch and built clean with `--build-tests`, gives no `warning:` lines.
- SarfCore: **362 tests in 75 suites pass**, with the base's one known issue.
- App tests with `agent-app-test.sh` on the agents' simulator: **437 tests in 63 suites, `TEST SUCCEEDED`**. I ran them
  on a `git archive` of `c697e45` in my scratch folder, so no break could land in the build. The one warning that
  isn't the App Intents tool's is the known one in `ChartPickersSection.swift:43`.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**. `web-prototype`, `SarfCore` and
  `ios/Awzan` have no diff.
- `unit-files.sh <worktree> 7266046`: 21 files in the unit's own commits: 7 in `Run/`, 12 in the package's test
  folder, the page and the card. `Package.swift` is the only file in the `wiring:` commit. That matches the brief and
  the card. `git diff 4255d10..HEAD -- ios/Packages/SarfQuiz/Sources` is empty, as the card says.
- Each fix-round commit's `ios/Packages`, exported to scratch: `fc42b4c` 204 in 37 · `bcbe254` 205 in 37 · `270bb02`
  206 in 38 · `d1f89fb` 209 in 39, each with the one known issue. That matches the card. `c50e81d` changes only doc
  comments in `QuizRunSamples`.

**Checklist items checked on the fix round's diff:** 2, 4, 8, 11, 16, 18, 19, 20, 21, 22, 24, 25, 27, 28, 31.
- On 2: `handMadeRun`'s `source: .given` default belongs to a test sample, not to domain data, and the card names it.
- On 11 and 24: `QuizRunObservationTests` and `RunPublicAccessTests` are named for what they check, as
  `RunConcurrencyTests` is. Each has a row in the card's *Files*.
- On 22: the three test-shape choices have card rows. Their files explain them in the first line and the doc
  comments, not in a `CHOICE:`. I didn't count that, as recheck 1 didn't for `RunConcurrencyTests`.
- On 19: *Needs the owner* now lists the two new files among `QuestionSamples`' missing `Used by:` callers.

**Not checked:** the same as the first pass.

**Verdict, recheck 2.** Not ready to merge, by one low finding. Findings 12, 13 and 14 are fixed: each break that
went uncaught in recheck 1 is now caught, except 21, which *Not checked* names with its reason. Three of the four new
breaks are caught. R2-1 is neither caught nor named (finding 15). One test, or one clause under *Not checked*, closes
it. Under ledger D4 the unit has one fix round left.

### Recheck 1, at `4255d10`

**The first pass's findings, each checked again.**

1. **Fixed.** The five fields are `public internal(set)` and `source` is an internal `var`, under a `CHOICE:`.
   `anotherFileOfTheModuleCanSetWhatAnIntentChanges` sets each one. With `currentIndex` or `source` put back to
   `private(set)`, that test stops building (breaks f1a and f1b below). I also added an untracked file to
   `Sources/SarfQuiz/Run/` with an extension that sets all six, as `QuizRun+Answering.swift` will. SarfQuiz built,
   and I deleted the file. Section c of the page now has a table of who sees and sets what. The card has rows for the
   setters and for the internal init.
2. **Fixed.** `RunConcurrencyTests` pins all three marks. Breaks 13, 14 and 17, made again below, each stop the tests
   building.
3. **Fixed.** Decision 7 quotes the pool skeleton's default. It says ledger D6 approved it, calls it (a), and says (c)
   replaces it. *How to read it* and *Needs the owner* say the same. The *Spec* bullet now quotes "when the draw
   fails". I checked it against `PARSE_CARD_PLAN_v1.md:293`.
4. **Fixed.** S4.9 calls it "a port of `planOf` … with one change", the length, and cites `quiz-plan.js:37` and
   `drills.js:79`, `:95`.
5. **Fixed.** Decision 16 cites `05-results.md:72` and `:84`. Both lines say what the page says they do.
6. **Fixed.** A bullet in decision 3 says D6 is about the drills' charts, which stay, and not about `buildDrill`'s
   loop.
7. **Fixed.** The example now reads "1,400 cells · 10 asked".
8. **Fixed.** The page gives "about" figures, each with how much was drawn and the spread. I re-ran the writer's three
   larger scripts unchanged. Endless first-open: 692 of 100,000 (0.69%), with sessions from 0.63% to 0.78%. Drills
   through the stream, 40,000 each: Sound verbs 88 (0.22%), Weak verbs 81 (0.20%), Mazīd 12 (0.03%). The page has
   730 (0.68–0.80%), 0.21%, 0.19% and 15. Every "about" holds.
9. **Fixed.** Each helper has its own file (`SteppingRandomSource`, `RecorderKeepingALog`). Every sample has a
   `Used by:`, and I checked each against its callers. A `FUTURE FIX` names the copied source, with no sprint context.
   The Sendable checks use `requireSendable`. That makes a third private copy of it, which `FUTURE FIX, one
   requireSendable` and *Leaves for later* both name. `SendableTests`' own `FUTURE FIX` still says "both files", but
   that file isn't this unit's. `QuestionSamples` is under *Needs the owner*.
10. **Fixed.** The redraw starts from an empty window. The page gives the stream the redraw builds, and why.
11. **Answered.** A fix round doesn't rewrite history. This round's commits keep the brief's order: tests and code
    (`bb08ea4`–`d256d5b`), then the page (`1f9c882`–`cb7cfd5`), then the card.

**12. Medium: `isEndless` read off the plan passes all 204 tests.** I set `isEndless` to `pool.plan.length ==
.endless` (break N1), and every test still passes. Decision 4 rejects that exact reading as its alternative (b).
`QuestionSource`'s `CHOICE:` gives the reason: *Drill these again* after an endless session is a run of a set length
whose plan says endless. *Read these first* item 3 points the owner at it. But no test makes a `.given` run from the
endless plan. One test would pin it: `handMadeRun(source: .given, plan: QuizRunSamples.endlessPlan, questions: …)` is
not endless, and its `total` is its number of questions. `total` uses the same switch, so the same test pins it too.

**13. Low: a field that observation ignores passes every test.** I put `@ObservationIgnored` on `submission` (break
N2), and everything passes. `aRunIsObserved` says "a view that reads the run redraws when what it read changes", but it
only checks that the class conforms to `Observable`. In a scratch package, a `withObservationTracking` test fails for
an `@ObservationIgnored` field and passes for an observed one. Fix: one such test over the five fields an intent
changes, or a line under *Not checked*.

**14. Low: a public read or init made internal passes every test.** Two breaks show it, and both pass: break 19 from
the first pass (`NoHistoryRecorder.init` internal) and break N3 (`currentIndex` readable only inside SarfQuiz). *Not
checked* names only the wider case ("a public setter, a public init"), which no test can see. The narrower case can
be tested. Every test file in this package uses `@testable import`. But in a scratch package, a test file in the same
target with a plain `import` fails to build when it calls an internal init or reads an internal property: *"'R'
initializer is inaccessible due to 'internal' protection level"*. Fix: one plain-import test file that reads what the
app reads (section c's table) and makes a `NoHistoryRecorder`, or one clause under *Not checked* for the narrower
case.

**Breaks made again:** the five the first pass found uncaught, and two of the fix's own. One at a time, each put back.

| # | break | caught by |
|---|---|---|
| 13 | `QuizRun` without `@Observable` | build: `RunConcurrencyTests.swift:26`, "requires that 'QuizRun' conform to 'Observable'" |
| 14 | `QuizRun` without `@MainActor` | build: `RunConcurrencyTests.swift:32`, "type 'QuizRun' does not conform to the 'Sendable' protocol" |
| 17 | `SessionRecorder` without `@MainActor` | build: `RunConcurrencyTests.swift:38`, "type 'RecorderKeepingALog' does not conform to the 'Sendable' protocol" |
| 19 | `NoHistoryRecorder.init` internal | **nothing**: 204 pass, and *Not checked* doesn't name it (finding 14) |
| 21 | `questions` gets a public setter | nothing: 204 pass. *Not checked* names it: a wider access level, which no test can see |
| f1a | `currentIndex` back to `public private(set)` | build: `QuizRunTests.swift:55`, "'currentIndex' setter is inaccessible" |
| f1b | `source` back to `private(set)` | build: `QuizRunTests.swift:52`, "'source' setter is inaccessible" |

**New breaks, one part over from the fixes:**

| # | break | one over from | caught by |
|---|---|---|---|
| N1 | `isEndless` is `pool.plan.length == .endless` | the source's case, and first-pass break 8 | **nothing**: 204 pass (finding 12) |
| N2 | `@ObservationIgnored` on `submission` | `@Observable` (finding 2) | **nothing**: 204 pass (finding 13) |
| N3 | `currentIndex`'s read made internal: `var currentIndex` | the internal setters (finding 1) | **nothing**: 204 pass (finding 14) |

**Gates, re-run at `4255d10`.**

- SarfQuiz: **204 tests in 37 suites pass**, with the base's one known issue in `FixtureTests`. That matches the card.
  The tree, exported to scratch and built clean with `--build-tests`, gives no `warning:` lines.
- SarfCore: **362 tests in 75 suites pass**, with the base's one known issue.
- App tests with `agent-app-test.sh` on the agents' simulator: **437 tests in 63 suites, `TEST SUCCEEDED`**. I ran them on
  a `git archive` of `4255d10` in my scratch folder, so no break could land in the build. With the status empty,
  that tree is the worktree's. The one warning that isn't the App Intents tool's is the known one in
  `ChartPickersSection.swift:43`.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**. `web-prototype`, `SarfCore` and
  `ios/Awzan` have no diff.
- `unit-files.sh <worktree> 7266046`: 19 files in the unit's own commits, all new: 7 in `Run/`, 10 in the package's
  test folder, the page and the card. `Package.swift` is the only file in the `wiring:` commit. That matches the brief
  and the card.
- The JS figures: finding 8.

**Checklist items checked on the fix round's diff:** 1, 2, 3, 4, 11, 12, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27,
28, 31.
- On 11 and 24: `RunConcurrencyTests` is named for what it checks, not for a type, and the card has a row for it. I
  didn't count it as a finding.
- On 8: three private copies of `requireSendable`. A named `FUTURE FIX` covers them.

**Not checked:** the same as the first pass.

**Verdict, recheck 1.** Not ready to merge. Findings 1–10 are fixed and 11 is answered. I checked each one against the
code, the page or a run. The first pass's three uncaught marks are now caught. There is one new medium finding: 12,
which needs one test. Findings 13 and 14 are low, and each needs one test or a line under *Not checked*. Gate 2 needs
every break caught or named, and N1, N2, N3 and break 19 are neither.

### First pass, at `d58e216`

**1. High: S4.7 can't write its intents in the files section e gives it.** `QuizRun`'s `questions`,
`currentIndex`, `submission`, `answers` and `endedAt` are `public private(set)`, and `source` is `private(set)`. A
`private` setter can be used only in `QuizRun.swift`. Section e has S4.7 write `pick`, `enterText`, `check`,
`advance` and `end` in `Run/QuizRun+Answering.swift`, and says "none edits a file of this skeleton". In a scratch
package, an extension in a second file that does `currentIndex += 1` on a `public private(set)` property fails to
build: *"'currentIndex' setter is inaccessible"*. `check()` also has to write the stream back into `source`. As
written, S4.7 must edit `QuizRun.swift`, and a skeleton is fixed, so S4.7 would have to stop. The fix is one word per
field: `public internal(set)`, and a plain internal `var source`. The access levels, like the internal init's
`CHOICE:`, appear nowhere on the page or the card (rule 22). Section c or decision 4 should state them.

**2. Medium: gate 2. Three breaks pass all 203 tests, and each one can be pinned.** Breaks 13, 14 and 17 below: with
`@Observable` gone from `QuizRun`, `@MainActor` gone from `QuizRun`, or `@MainActor` gone from `SessionRecorder`,
everything passes. Decision 1, the page's first decision, has no test. In a scratch package, each break makes a
one-line check fail to build:
- `requireObservable(QuizRun.self)`, with `func requireObservable<T: Observable>(_: T.Type) {}`, fails without
  `@Observable`.
- `requireSendable(QuizRun.self)` fails without `@MainActor`. A main-actor class is `Sendable`, and a plain class
  with `var`s is not.
- `requireSendable(RecorderKeepingALog.self)` fails when the protocol loses `@MainActor`, because the class then
  loses the actor it inferred.

**3. Medium: decision 7's *when* is not the default you approved.** The pool skeleton's decision 9 gives this default:
"after a draw fails, draw again leaving out one requirement at a time … and drop the first row whose absence lets a
word through". Ledger D6 says every default in that skeleton stands. `PARSE_CARD_PLAN_v1.md:293` says the same: "when
the draw fails, retire the axis for the session". Both are this page's alternative (a). The page builds (c), a drop
only after 250 failures in a row. Its *Spec* bullet quotes `:293` without "when the draw fails". The reason for (c)
holds: I re-derived (a)'s cost, 1 − 0.927¹⁰ ≈ 53% of ten-card sessions in the one-in-31 pool, and (b)'s 0.073³ ≈
0.04%. But the page and *Needs the owner* should say plainly that (c) replaces an approved default, and that (a) is
that default.

**4. Low: the drill's length is a departure, not a literal port.** Section e calls S4.9's plan "a literal port of
`planOf` (`drills.js:63–73`)" with "the length `.fixed(5)`". The JS `planOf` leaves the length at `quizPlan`'s default
of 10 (`quiz-plan.js:37`), and `buildDrill` takes `WORDS_PER_DRILL` = 5 itself (`drills.js:79`, `:95`). So the plan a
drill session saves says 5 in Swift and 10 in the JS. That follows from decision 3, which is fine, but the page should
name it as a change.

**5. Low: decision 16's citation.** "List all of them" (`05-results.md:86`) is about the heading over the misses, not
about *Drill these again*. Asking every miss is supported by `:72` ("replays the missed questions") and by Q-07(a)'s
copy, "Drill these N again (N = the number of misses)", on `:84`.

**6. Low: D6 says "the Home drills port the JS as it is".** That line comes from the pool skeleton's note that the
drills' charts are maʿrūf only, so they never ask Voice (`pool-axes-and-rules.md:761–764`). This page keeps those
charts. Decision 3 replaces `buildDrill`'s own loop, and with it the rule against spelling a word twice. A reader of D6
could take decision 3 as overriding it. One line in decision 3 would settle it: D6 was about the charts, not the loop.

**7. Low: `QuizRun`'s doc example.** It says `pool … · 10 words`. The pool holds 1,400 cells and the plan asks 10.
Section b of the page has it right: "1,400 cells · length 10".

**8. Low: the repeat rates are noisy.** I re-ran the writer's `repeats.mjs` unchanged. The drills through the stream
gave **0.13% · 0.13% · 0.05%** (the card has 0.23% · 0.33% · 0.10%), and the endless first-open session gave **148 of
20,000, 0.74%** (the card has 128, 0.64%). Each drill figure is 2 to 13 drills out of 4,000. The order of size is the
same, so decision 6 doesn't change, but "about 0.1–0.3%" says what is known and the exact figures don't.

**9. Low: test helpers.**
- `QuizRunSamples.swift` holds three types: `QuizRunSamples`, `SteppingRandomSource` and `RecorderKeepingALog`
  (rule 11).
- `SteppingRandomSource` is a copy of `RandomSourceTests`' private `SteppingSource` (rule 8). The `FUTURE FIX`
  names `SeededRandomSource` but not that copy, and it says "once the pool's unit adds it", which leans on sprint
  context (rule 20).
- The Sendable checks (`let _: any Sendable.Type = …`) are a third way of writing a check that `SendableTests` and
  `RandomSourceTests` already make with `requireSendable`.
- `QuizRunSamples.pool(_:)`, `doerMissed()` and `typedRight()` have no `Used by:` (rule 19). Each sample in
  `QuestionSamples` has one.
- *For the owner, not this unit's file:* `QuestionSamples`' `Used by:` lines now leave out the five run test files
  that use it.

**10. Low: the redraw after a drop.** Section e says a set length that drops a row "draws all `N` again with that row
dropped". It doesn't say whether the stream's last-30 window is emptied first. If the window still holds the first
try's cards, a small pool can give fewer than `N` on the redraw. S4.7 should be told which.

**11. Low: commit order.** `fa11c34`, a page change, comes after `eafc6d2 wiring:`. `BRIEF.md` orders code and tests,
then the wiring, then the card. As the card says, `27a6627` doesn't build alone. I confirmed this in scratch: on the
Mac it fails with *"'Observable()' is only available in macOS 14.0 or newer"*.

Writer: not fixed, because a fix round adds commits and never rewrites history. This round's commits keep the
brief's order (tests and code, then the page, then the card), and `27a6627` can't build alone because the brief puts
the `wiring:` commit after the code it serves.

#### Gate 2: 22 breaks, one at a time, each put back

There are no raw values or `Codable` keys here, because nothing is saved. So the breaks rename stored names and
signatures, drop a case, and change what is read off the fields. Seventeen fail a test. Three pass every test, though
a test could pin each one (13, 14 and 17: finding 2). Two change an access level, which a `@testable` test can't see
(19 and 21).

| # | break | caught by |
|---|---|---|
| 1 | `QuizRun.sessionKind` → `kind` | build: `QuizRunTests.swift:32` |
| 2 | `QuizRun.currentIndex` → `index` | build: `QuizRunTests.swift:35` |
| 3 | `QuestionStream.recentQuestions` → `recent` | build: `QuestionSourceTests`, `QuestionStreamTests`, `QuizRunTests` |
| 4 | `recentQuestionLimit` 30 → 20 | `aQuestionMustDifferFromTheLastThirty` |
| 5 | `failuresBeforeGivingUp` 250 → 100 | `twoHundredAndFiftyFailuresInARowMeanTheEnd` |
| 6 | drop `QuestionSource.given`, with the run's switches changed to match | build: `QuizRunTests.swift:49`, `:57`, `:105`, … |
| 7 | `total` is nil for a given run | `aRunOfASetLengthHasATotal` |
| 8 | `isEndless` is true for `drawnAtStart` | `aRunOfASetLengthHasATotal` |
| 9 | `QuizScore.correct` → `right` | build: `QuizScoreTests`, `QuizRunTests.swift:115` |
| 10 | a repeat is keyed on its category alone | `aWordSpeltAlikeInAnotherCellIsAnotherQuestion` |
| 11 | a repeat is keyed on its `wordSpec` alone | `anotherKindOnTheSameNounIsAnotherQuestion` |
| 12 | `SessionRecorder.close(endedAt:)` → `close(at:)` | build: `QuizRunSamples.swift:83`, `SessionRecorderTests` |
| 13 | `QuizRun` without `@Observable` | **nothing**: 203 pass (finding 2) |
| 14 | `QuizRun` without `@MainActor` | **nothing**: 203 pass (finding 2) |
| 15 | an endless run reads no dropped rows | `theRowsDroppedAreTheSourcesOwn` |
| 16 | `currentAnswer` is the last answer | `aQuestionHasAnAnswerOnlyOnceChecked` |
| 17 | `SessionRecorder` without `@MainActor` | **nothing**: 203 pass (finding 2) |
| 18 | `QuestionStream.random` a `let` | build: `QuestionStreamTests.swift:17` |
| 19 | `NoHistoryRecorder.init` internal | nothing. An access level, which a `@testable` test can't see. The first caller in the app pins it. |
| 20 | `hasNext` true on the last question | `anotherQuestionFollowsUntilTheLast` |
| 21 | `questions` gets a public setter | nothing. An access level, as 19. See finding 1 for the access levels the next unit needs. |
| 22 | `QuizScore.wrong` returns the right ones | `theWrongAreTheRest` |

#### Gates, re-run at `d58e216`

- SarfQuiz: **203 tests in 36 suites pass**, with the base's one known issue in `FixtureTests`. The tree at
  `d58e216`, exported to scratch and built clean with `--build-tests`, gives no `warning:` lines.
- SarfCore: **362 tests in 75 suites pass**, with the base's one known issue.
- App tests with `agent-app-test.sh` on the agents' simulator: **437 tests in 63 suites, `TEST SUCCEEDED`**.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**. `web-prototype`, `SarfCore` and
  `ios/Awzan` have no diff.
- `unit-files.sh <worktree> 7266046`: 16 files in the unit's own commits, all new. They are the 7 in `Run/`, the 7
  test files, the page and the card. `Package.swift` is the only file in the `wiring:` commit. That matches the
  brief: `SarfQuiz/Run/`, tests, `docs/max/skeletons/`, the card, and a shared file changed only through `wiring:`.
- The card's numbers match mine: 203 in 36, 27 new tests in 6 new suites, and 437 in 63.
- The JS finding holds. An endless *Write the word* stream on the first-open verbs served **14** questions, with 14
  keys, each `undefined|<slot>`.
- Every JS and spec line I followed is right: `quiz-run.js:18, 35, 41–44, 58–83, 88, 103, 110–118, 121–128, 140, 145`,
  `relevance.js:122–126`, `drills.js:63–73, 76–77, 95–108`, `question.js:77`, `practice.js:29–55`, `home.js:84–94`,
  `results.js:33–37, 99–102`, `quiz.js:58–59, 150–169`, `02-quiz.md:32–38, 51–55, 283–290`, `05-results.md:14,
  71–72, 79–81, 108`, `03-practice.md:147, 170`, `01-home.md:103`, `questions.md:80–81, 185, 194`,
  `history-and-stats.md:47–50`, `IOS_PORT_PLAN.md:246, 248, 263`, `TECHNICAL_PLAN.md:114, 160–161`. The exceptions are
  findings 3 and 5.
- Decision 7's arithmetic checks out: (30/31)⁸⁰ ≈ 7.3%.

**Checklist items checked:** 1, 2, 3, 4, 5, 11, 12, 13, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 31.
- On 16: `source`, `recorder` and `random` don't follow their types' names. The approved skeletons do the same
  (`WordPool.conjugation`, `Question.category`), so I didn't count it as a finding.
- On 4: `currentAnswer` reads "answered" off `currentIndex < answers.count`, as the JS does (`quiz-run.js:103`). The
  run's one-answer-per-question order makes that exact.
- Items 6–10, 14, 26, 30 and 32 don't apply: there are no tables, no authored data, no port and no engine.

**Not checked:** the question-builder skeleton, which dispatch's calls depend on, is not in this worktree, and my
brief names no other docs. Nothing draws, so no behaviour exists to compare with the JS.

**Verdict, first pass.** The page covers every consumer and decision the brief names. Every field traces to a
question, and the Swift compiles and pins its stored names. Finding 1 must be fixed before S4.6–4.7 starts, or that
unit stops on its first intent. Findings 2 and 3 are cheap: three one-line tests, and one sentence in decision 7 and
in *Needs the owner*. The rest are low.

## Wiring

From `eafc6d2`, `wiring: skeleton-run`:

```diff
--- a/ios/Packages/SarfQuiz/Package.swift
+++ b/ios/Packages/SarfQuiz/Package.swift
@@ -9,7 +9,8 @@ import PackageDescription
 
 let package = Package(
     name: "SarfQuiz",
-    platforms: [.iOS(.v18)],
+    // macOS 14 only so `swift test` can build the quiz run on the Mac: Observation needs it.
+    platforms: [.iOS(.v18), .macOS(.v14)],
     products: [
         .library(name: "SarfQuiz", targets: ["SarfQuiz"]),
     ],
```

## Leaves for later

- **S4.6–4.7** fill section e: dispatch, the stream's `next`, the two starts, the six intents and
  `Submission(blankFor:)`, with the property tests the page lists. Each stop a `preconditionFailure` with an exit
  test. S4.7 measures a card's cost in Swift on the agents' simulator.
- **S4.9** writes `DrillPreset.plan(playableTypes:)` and the startup test that every drill gives five questions.
- **S4.10** owns each option's look, whether Check is enabled, and the bar's sentence for a dropped row.
- **S7.2** decides what a failed save does, and puts it on its card.
- **The live recount skeleton** decides whether a change of length alone walks the pool again: the run reads its
  length off `pool.plan`.
- **The quiz cover skeleton** decides who holds the run while the cover is up, and how Results swaps in a new one.
- **The JS's Write the word stream** ends after 14 questions (`quiz-run.js:41`). The prototype is not this unit's;
  someone fixes it there, or it stays as a known difference from the Swift.
- **FUTURE FIX, one test source** (`SteppingRandomSource.swift`): `RandomSourceTests` keeps a private copy of it.
  Once SarfQuiz has `SeededRandomSource` (S3.1), both files use it and both copies go.
- **FUTURE FIX, one requireSendable** (`RunConcurrencyTests.swift`): the same fix `SendableTests` already names, now
  over three private copies. Make one internal and drop the other two, in one change to the three files. An internal
  one can't be added beside the private ones: Swift calls it an invalid redeclaration (checked in a scratch
  package).
