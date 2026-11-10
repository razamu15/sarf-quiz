# skeleton-cover · the quiz cover skeleton

*Branch `u/skeleton-cover` · base `5e54cc3` · kind: Logic, new shape (a skeleton) · merged at `<commit>` (I fill this in
at merge)*

## Needs the owner

You answered the page's section f on 2026-11-09 (ledger D21–D27). Decisions 1, 2, 4, 5, 6, 7 and 9 stand as built.
Fix round 1 made decision 8's move (D23): the three types are now in `SarfQuiz/Cover/`. These still need you:

1. **Four new decisions on the page, 16 to 19.** The move and the checker's first pass raised them. Each has its
   alternatives, with an example on each side.
   - **16 · how the cover comes down.** Built: `openQuiz` hands each cover a closure, `closeCover`, which the cover
     keeps private. Instead: an `isClosed` flag that the app model watches. The other two ways don't work. SarfQuiz
     can't see `AppModel`, and SwiftUI's `dismiss` would leave the run going.
   - **17 · what is public.** Built: only what the app makes, reads or calls. Instead: everything public, as all of it
     was to the app while it was one module.
   - **18 · how a test opens a cover on Results.** Built: an internal `init(page:starter:closeCover:)`. Instead:
     `page` as `public internal(set)`, as `QuizRun`'s fields are.
   - **19 · exit tests before the bodies.** Built: section e names each stop's message, and `QuizCoverStopTests`
     already has the seven exit tests. Each checks the stop now. Its message check is a known issue while the body is
     a stub, so **SarfQuiz's known issues go from 1 to 8** until S4.12–4.13 writes the bodies. Instead: leave the tests
     to S4.12–4.13, as the run and pool pages did. Or write them now, switched off with `.disabled`.
2. **Decision 3 and the shorter ones, 10 to 15, have no ruling yet.** They are under *Choices to veto*.
3. **Not this unit's files.** `QuestionSamples`' `Used by:` lines leave out `QuizCoverSamples` and
   `QuizCoverStopTests`, which use its parse card. `standardError(_:)`'s line leaves out `QuizCoverStopTests`. I left
   both alone, because s4-6-4-7 is writing tests beside them now.

## What it is

The shape of the quiz cover, as three SarfQuiz types in `SarfQuiz/Cover/` and one `AppModel` intent in the app, each
with doc comments and no logic. Every body that needs one stops with "written in S4.12–4.13". `QuizCover` is one
showing of the full-screen cover, from Start to Done. `QuizCoverPage` is what it shows: the quiz or Results, each with
its run. `QuizRunStarter` is what every run the app starts is handed. **The page to read is
[`docs/max/skeletons/quiz-cover.md`](../skeletons/quiz-cover.md)**: what asks these types, the picture, every field
traced to a question, what each later unit writes, and the decisions.

## Picture

```
 the app
 Practice's Start, a Home drill ─▶ AppModel.openQuiz(drawingFrom: pool, as: kind) ─▶ Bool
                                     starter.start(…) ─▶ QuizRun?  ─▶ quizCover = QuizCover(run:, starter:, closeCover:)
 RootView ─▶ .fullScreenCover(item: $model.quizCover)

 SarfQuiz/Cover
 QuizCover   page: .quiz(run) ─ finish() ─▶ .results(run) ─ sameSetupAgain() / drillAgain(_:) ─▶ .quiz(new run)
                        └─ quit() ─▶ down              └─ close() ─▶ down          the cover stays up between rounds
             starter: QuizRunStarter (makeRecorder · random · now)      closeCover: private
             each intent on the wrong page stops the app: seven stops, seven exit tests on the Mac
```

## Builds on

From the run skeleton: `QuizRun` (its internal init, in the samples), `SessionRecorder`, `NoHistoryRecorder`, and in
signatures only S4.7's two starts. From the saved-records skeleton: `SessionKind`. From the pool skeleton: `WordPool`
and its walk. From the Question and Answer skeleton: `Question`, `Answer`, `AxisJudgement`, `RandomSource`,
`SeededRandomSource`. From the app: `AppModel`. In SarfQuiz's tests: `QuestionSamples.parseCard()` (the تَنْصُرُ
card) and `standardError(_:)`.

## Files

| file | owns | used by |
|---|---|---|
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Cover/QuizCover.swift` | one showing of the cover: its page, its starter, its private close; a public init on the quiz and an internal one on any page; `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain`, stubbed | `AppModel`, `RootView`, the cover's screen, the Quiz and Results screens |
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Cover/QuizCoverPage.swift` | `.quiz(QuizRun)`, `.results(QuizRun)`, and the run read off either | `QuizCover`, the cover's screen |
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Cover/QuizRunStarter.swift` | `makeRecorder`, `random`, `now`, a public init; the two starts, stubbed | `AppModel`, `QuizCover` |
| `ios/Awzan/Features/Quiz/AppModel+Quiz.swift` | `openQuiz(drawingFrom:as:)`, stubbed; its stop's `ACCEPTED TRADE-OFF` | Practice's Start, Home's drills, the debug launch |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/QuizCoverSamples.swift` | two runs made by hand on a walked first-open pool, going on and ended; a starter whose runs keep nothing; a cover on each page | the five suites below |
| `…/SarfQuizTests/QuizCoverTests.swift` | 6 tests: the new cover's page and run; one made on Results; its starter; making one closes nothing; told apart by itself; observed, on the main actor | gates 1, 2 |
| `…/SarfQuizTests/QuizCoverPageTests.swift` | 2 tests: each page keeps its run; the two cases by name | gates 1, 2 |
| `…/SarfQuizTests/QuizRunStarterTests.swift` | 2 tests: the three fields by name, the recorder made only when asked; the asking start by name and type | gates 1, 2 |
| `…/SarfQuizTests/CoverPublicAccessTests.swift` | 2 tests, through a plain import: the app makes a starter and a cover and reads them, the cover's run and the page's each into a plain `QuizRun`; the five intents and the drawing start by name and type, the start's answer bound with a `guard let` so it must be optional | gates 1, 2 |
| `…/SarfQuizTests/QuizCoverStopTests.swift` | 7 exit tests, Mac only, one for each stop; the message check a known issue, with a `FUTURE FIX` | gates 1, 2 |
| `ios/AwzanTests/AppModelQuizTests.swift` | 4 tests: no cover is up at launch, and `quizCover`'s type; `quizCover` is set from another file, so its setter can't be private; a change to `quizCover` is seen by whoever read it; `openQuiz` by name and type | gates 1, 2 |
| `docs/max/skeletons/quiz-cover.md` | the reading page | you, S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5, S4.10, S6.1 |
| `ios/Awzan/App/AppModel.swift` *(wiring)* | `var quizCover: QuizCover?`, and `import SarfQuiz` | `RootView`'s binding, `openQuiz`, each cover's close |

The first attempt's files in `ios/Awzan/Features/Quiz/` and `ios/AwzanTests/` (the three types, their three suites and
their samples) moved to SarfQuiz in `aaa1309`. `unit-files.sh` still lists them, as files the unit's commits touched.

## Read these first

1. **The page, section f, decisions 16 to 19.** They are new, and the only ones you haven't seen.
2. **The page, decision 8**: what the move changed, and the one stop left without an exit test.
3. **The page, section e, the table of stops**: each stop's message and its exit test, for S4.12–4.13 to match.
4. **`QuizCoverStopTests.expectStopped(saying:in:)`**: the one known-issue wrapper that S4.12–4.13 takes off.
5. **`QuizCover`'s doc comment**: the cover as the one caller of `end()`, and why Done lands on the right tab.

## Choices to veto

You ruled on decisions 1, 2, 4, 5, 6, 7 and 9 as built (D21, D22, D24–D27), and on 8 as changed (D23). They are not
listed here. Fix rounds 2 and 3 add no choice: their pins and the `Used by:` line follow what the page already says.

| the choice | instead it could | built on? | where |
|---|---|---|---|
| Results is a page of the same cover: `QuizCoverPage.results(run)` | a push inside the cover; a second cover; the page without its run | yes — S4.13, S6.3 | `QuizCoverPage`, decision 3 |
| `drillAgain(_:)` takes the misses Results lists | the cover works them out | yes — S6.3 | decision 10 |
| The starter keeps one random source for every run | a function that makes one per run | yes — S4.13 | `QuizRunStarter.random`, decision 11 |
| The starter's two starts wrap `QuizRun`'s two | callers pass the three tools themselves | yes — S4.13 | decision 12 |
| `page`'s setter is private; the intents sit in `QuizCover.swift` with bodies S4.13 writes | intents in their own file, `page` settable in SarfQuiz | yes — S4.13 | decision 13 |
| `openQuiz` stops if a cover is already up | put the new one up over it | yes — S4.13 | decision 14 |
| The names `QuizCover`, `QuizCoverPage` (`.quiz`, `.results`), `QuizRunStarter`, `quizCover`, `openQuiz`, `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain` | `QuizSession`, `QuizRouter`; `.answering`; `endQuiz`, `done` | yes | decision 15 |
| The cover comes down through a private closure the app model hands in, `closeCover` | the cover holds `AppModel` (can't, from SarfQuiz); SwiftUI's `dismiss` (leaves the run going); an `isClosed` flag the app model watches | yes — S4.13 | `QuizCover.closeCover`, decision 16 |
| Public is only what the app makes, reads or calls: the starter's fields, `cover.starter` and `start(asking:from:)` are internal | everything public | yes — S4.13 | section c, decision 17 |
| A test opens a cover on Results with an internal `init(page:starter:closeCover:)`; the public init opens on the quiz | `page` as `public internal(set)` | yes — the stop tests, S4.13's flow tests | `QuizCover.init(page:…)`, decision 18 |
| Each stop's message is named now, and its exit test written now, the message check a known issue until the body exists | check the stop only; leave the tests to S4.13; `.disabled` until then | yes — S4.13 | `QuizCoverStopTests`, page section e, decision 19 |
| The cover's tests have their own samples (plan, clock, runs), beside `QuizRunSamples` | build on `QuizRunSamples.handMadeRun` | no | `QuizCoverSamples` |

## Proof

**After fix round 3, at `cc673ec`.** Scratch is `$TMPDIR/sprint-skeleton-cover/round3/`.

- **SarfQuiz:** **470 tests in 76 suites passed, with 8 known issues**, as after round 2: the round adds two typed
  reads to a test, and no test. No `warning:` lines. The cover's suites alone: 19 tests in 5 suites, with 7 known
  issues. Logs: `sarfquiz.log`, `cover-suites.log`.
- **App:** `agent-app-test.sh`: **527 tests in 80 suites passed**, `** TEST SUCCEEDED **`. One more than round 2:
  `aChangeToTheCoverIsSeenByWhoeverReadIt`. The one compiler warning is the base's, in `ChartPickersSection.swift:43`,
  compiled again after break B3 touched `AppModel.swift`. The other two `warning:` lines are
  `appintentsmetadataprocessor`'s. Log: `app-test.log`. `AppModelQuizTests` alone, before the break: 4 of 4 passed
  (`app-quiz-unbroken.log`).
- **SarfCore:** 460 tests in 91 suites passed, with the base's one known issue. Untouched.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date.
- **Files:** `unit-files.sh <worktree> 5e54cc3` lists the same files as after round 2. The net diff is still 14 files.
- **The checker's two uncaught breaks, made again**, one at a time, in the worktree, each put back from a copy of
  `HEAD`'s file. `git status --short` showed only this round's own edits after each.

  | break | caught by |
  |---|---|
  | B1 `QuizCover.run` answers `QuizRun?` (`b1.log`) | build: `CoverPublicAccessTests.swift:22`, "value of optional type 'QuizRun?' must be unwrapped to a value of type 'QuizRun'" |
  | B1b `QuizCoverPage.run` answers `QuizRun?`, and `QuizCover.run` too, so the source still builds (`b1c.log`) | build: `CoverPublicAccessTests.swift:21` and `:22`, the same message |
  | B3 `quizCover` marked `@ObservationIgnored` (`app-round3.sh`, through `agent-app-test.sh -only-testing:AwzanTests/AppModelQuizTests`; `app-b3.log`) | `aChangeToTheCoverIsSeenByWhoeverReadIt`: "Expectation failed: changed.withLock { $0 }" at `AppModelQuizTests.swift:47` |

  `QuizCoverPage.run` made optional on its own stops the build in `QuizCover.swift:58`, before any test (`b1b.log`).

**After fix round 2, at `5a4109f`.** Scratch is `$TMPDIR/sprint-skeleton-cover/round2/`.

- **SarfQuiz:** **470 tests in 76 suites passed, with 8 known issues**, as after round 1: the round changes two lines
  of a test and one comment, and adds no test. No `warning:` lines. The cover's suites alone: 19 tests in 5 suites,
  with 7 known issues. Logs: `sarfquiz.log`, `cover-suites.log`.
- **App:** `agent-app-test.sh`: **526 tests in 80 suites passed**, `** TEST SUCCEEDED **`. One more than round 1:
  `quizCoverIsSetFromOtherFiles`. The one compiler warning is the base's, in `ChartPickersSection.swift:43`, compiled
  again after break N3 touched `AppModel.swift`. The other two `warning:` lines are `appintentsmetadataprocessor`'s.
  Log: `app-test.log`.
- **SarfCore:** 460 tests in 91 suites passed, with the base's one known issue. Untouched.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date.
- **Files:** `unit-files.sh <worktree> 5e54cc3` lists the same files as after round 1. The net diff is still 14 files.
- **The checker's two uncaught breaks, made again**, one at a time, each put back:

  | break | the build stops at |
  |---|---|
  | N1 `start(drawingFrom:as:)` answers `QuizRun`, never nil (in a scratch copy, `probe3/`, `n1-break.py`) | `CoverPublicAccessTests.swift:36`: "initializer for conditional binding must have Optional type, not 'QuizRun'" |
  | N3 `quizCover`'s setter made private (in the worktree, `n3-break.py`, through `agent-app-test.sh -only-testing:AwzanTests/AppModelQuizTests`, then `AppModel.swift` put back from `HEAD`) | `AppModelQuizTests.swift:31`: "cannot assign to property: 'quizCover' setter is inaccessible" |

  `git status --short` was clean after N3. The unbroken probe built its tests before N1, so the pin is not too tight.

**After fix round 1, at `5e3761d`.** Scratch is `$TMPDIR/sprint-skeleton-cover/round1/`.

- **SarfQuiz:** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **470 tests in 76 suites passed, with 8
  known issues.** The base had 451 tests in 71 suites, with 1 known issue (`FixtureTests`). The 19 new tests are in 5
  suites, and the 7 new known issues are the stop tests' message checks. No `warning:` lines. Log: `sarfquiz.log`.
  The cover's suites alone, at each commit: `aaa1309` 9 tests in 4 suites; `a2dc0e4` 17 in 5, with 7 known issues;
  `7d437a0` 19 in 5, with 7 known issues.
- **App:** `ios/tools/agent-app-test.sh`: **525 tests in 80 suites passed**, `** TEST SUCCEEDED **`. There were 532
  before the move. 8 tests in 3 suites moved to SarfQuiz, and 1 is new (`aTabOpensAQuizWithAPoolAndAKind`). The one
  compiler warning is the base's, in `ChartPickersSection.swift:43`, compiled again because `AppModel.swift` changed.
  The other two `warning:` lines are `appintentsmetadataprocessor`'s. Log: `app-test-head.log`.
  - Each app commit alone, its tree exported to scratch: `d842016`, the wiring, 532 tests in 83 suites passed;
    `aaa1309`, the move, 524 in 80. `a2dc0e4` changes no app file. `7d437a0` and `5115888` are in the run above.
- **SarfCore:** 460 tests in 91 suites passed, with the base's one known issue. Untouched.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date. No engine or
  JS change, so no parity snapshot.
- **Files:** `unit-files.sh <worktree> 5e54cc3`. The unit's own commits list the card, the page, the three SarfQuiz
  sources and six SarfQuiz test files, and the app files the first attempt made: four in `Features/Quiz/` and five
  in `AwzanTests/`. Seven of those nine moved to SarfQuiz in `aaa1309`. The `wiring:` commits list only
  `AppModel.swift`. The net diff, `5e54cc3..HEAD`, is 14 files.
- **The stop tests, probed** in a scratch copy of both packages (`probe/`). Each intent's body was written as section
  e says, with a stand-in for the run's `end()` (S4.7 writes it) that stops when called twice.
  - With the known-issue wrapper off, all 7 pass.
  - With it on, as committed, all 7 fail: "Known issue was not recorded".
  - With one check taken out at a time (`probe-breaks.py`), each fails its own test and no other:

  | break, in the probe's bodies | caught by |
  |---|---|
  | B1 `finish()` without its page check | `finishingOnResultsStops`: it stops at the second `end()`, with the wrong message |
  | B2 `finish()` without its set-length check | `finishingWithAQuestionLeftStops` |
  | B3 `quit()` without its page check | `quittingOnResultsStops`: the second `end()` again |
  | B4 `close()` without its page check | `closingOnTheQuizStops` |
  | B5 `sameSetupAgain()` without its page check | `sameSetupAgainOnTheQuizStops` |
  | B6 `drillAgain(_:)` without its page check | `drillingAgainOnTheQuizStops` |
  | B7 `drillAgain(_:)` without its empty check | `drillingNoMissesStops` |
- **The signature pins, probed** in a scratch copy (`probe2/`, `pin-breaks.py`). Each break stops the tests building:

  | break | the build stops at |
  |---|---|
  | S1 `finish()` → `endQuiz()` (the checker's 14) | `CoverPublicAccessTests.swift:29`, and the two finish stop tests |
  | S2 `sameSetupAgain()` returns nothing (the checker's 16) | `CoverPublicAccessTests.swift:32`: "cannot convert value of type '()' to closure result type 'Bool'" |
  | S3 `quit()` → `leave()` | `CoverPublicAccessTests.swift:30`, `QuizCoverStopTests.swift:44` |
  | S4 `close()` → `done()` | `CoverPublicAccessTests.swift:31`, `QuizCoverStopTests.swift:52` |
  | S5 `drillAgain(_:)` → `drillAgain(misses:)` | `CoverPublicAccessTests.swift:33`, and the two drill stop tests |
  | S6 `start(drawingFrom:as:)` → `start(from:as:)` | `CoverPublicAccessTests.swift:34` |
  | S7 `start(asking:from:)` → `start(questions:from:)` | `QuizRunStarterTests.swift:39` |
  | S8 `start(drawingFrom:as:)` made internal | `CoverPublicAccessTests.swift:34`: "inaccessible due to 'internal' protection level" |
  | S9 the cover's public init made internal | `CoverPublicAccessTests.swift:14` |
  | S10 `QuizCoverPage.run` made internal | `CoverPublicAccessTests.swift:20` |
  | S11 `QuizCover.page` made internal | `CoverPublicAccessTests.swift:15`, `:20` |
  | S12 `QuizRunStarter`'s init made internal | `CoverPublicAccessTests.swift:12` |
  | S13 `finish()` made internal | `CoverPublicAccessTests.swift:29` |
- **The checker's breaks 1–4, 12 and 13, again after the move**, in `probe2/` (`cover-breaks.py`). Each is still
  caught: a new cover on `.results(run)` by `aNewCoverShowsTheQuizOfItsRun` and `theAppMakesACoverAndReadsIt`; the
  init calling `closeCover()` by `makingACoverClosesNothing`; an `id` of its run's by `aCoverIsToldApartByItself` and
  `theAppMakesACoverAndReadsIt`; a copy of the starter on the system clock by `aCoverKeepsItsStarter`; no
  `@Observable` and no `@MainActor` stop the build at `QuizCoverTests.swift:80` and `:81`.
- **Three app breaks**, in the worktree (`app-breaks.py`), each through `agent-app-test.sh
  -only-testing:AwzanTests/AppModelQuizTests`, then put back from `HEAD` and compared. `git status --short` was clean
  after.

  | break | the build stops at |
  |---|---|
  | A1 `openQuiz(drawingFrom:as:)` → `openQuiz(_:kind:)` (the checker's 15) | `AppModelQuizTests.swift:31`: "incorrect argument labels in call" |
  | A2 `openQuiz` returns nothing | `AppModelQuizTests.swift:31`: "cannot convert value of type '()' to closure result type 'Bool'" |
  | A3 `quizCover` holds a `QuizRun?` | `AppModelQuizTests.swift:24`: "cannot assign value of type 'QuizRun?' to type 'QuizCover?'" |
- **Decision 2's measured line, again in SarfQuiz:** an `id` worked out from the page still stops the build with
  "conformance of 'QuizCover' to protocol 'Identifiable' crosses into main actor-isolated code".

**Not checked:**
- **`openQuiz`'s stop, for a cover already up, has no exit test.** It stays in the app (D23). The app's tests run on
  the simulator, where Swift Testing has no exit tests, so a break that drops this stop passes every test.
  `AppModel+Quiz.swift` says so, as an `ACCEPTED TRADE-OFF`.
- No intent has a body, so none of the cover's moves is tested. Today each stop test passes because its stub stops,
  and its message check is a known issue. The probe with written bodies is scratch, and is not committed.
- Whether a change to `page` tells a view that read it. Only the intents change `page`, and they are stubs. S4.13's
  flow tests move it.
- `aChangeToTheCoverIsSeenByWhoeverReadIt` sets `quizCover` from nil to nil. The change is what is watched, not what
  it holds, so nil to nil catches a field the model doesn't watch. The app's tests could put a real cover up (they
  reach SarfQuiz's internal inits, ledger row 51); `AppModelOpenQuizTests.aPoolWithWordsPutsTheCoverUpOnItsQuiz`
  does. *(Corrected by tidy-3, the checker's finding 12.)*
- For SarfQuiz, each commit alone ran the cover's suites, not the whole package. Fix round 2's commits were not
  built one by one. Each changes one test file, a comment or the page. Fix round 3's two test commits were each
  tested as committed: `6b02a91` by the cover's suites, `ab49e52` by the app's whole suite.
- The first attempt's commits were not built one by one, as its card said.
- Not measured: whether `fullScreenCover(isPresented:)` slides down empty (decision 2 b), and whether Home reads its
  numbers again when the cover comes down. No screenshot: nothing is drawn.

## Checker found

*By the checker. First pass at `36ccb62`, recheck 1 at `0b798ed`, recheck 2 at `065d981`, recheck 3 at `19229fa`,
all 2026-11-10. I changed no code. Everything below is reported, not fixed.*

**Now, after recheck 3, the last (D4): ready to merge.** Findings 1–5 and 7–11 are fixed, and 6 is answered. Nothing
high or medium is open. One new low is open, finding 12: the reason the new observation test sets nil to nil isn't
true, because an app test can put a real cover up today. It leaves no break uncaught. Two of recheck 3's three new
breaks pass every test, and *Not checked* names both. Recheck 3 is at the end of this section, with what is still
open at merge.

**Status before the first break:** `git status --short` was empty. It was empty after every batch of breaks, and
before this commit.

**First-pass verdict: not ready to merge.** The owner's D23 move had not been made yet (finding 1). Besides that
there was one medium (three breaks no test caught) and four lows. D21, D22 and D24–D27 are what is built. The
quiz-run page is untouched, as the brief says: changing it is s4-6-4-7's job.

### Findings

| # | finding | severity | after recheck 1 | after recheck 2 | after recheck 3, final |
|---|---|---|---|---|---|
| 1 | D23: the cover's three types are not yet in `SarfQuiz/Cover` | **high** | fixed | fixed | fixed |
| 2 | gate 2: no test pins the intents', the starts' or `openQuiz`'s signatures; breaks 14–16 pass | medium | fixed | fixed | fixed |
| 3 | the `closeCover` `CHOICE:` has no row under *Choices to veto* and no decision on the page | low | fixed | fixed | fixed |
| 4 | sections a and d disagree on question 5 | low | fixed | fixed | fixed |
| 5 | `QuizCoverSamples`' `CHOICE:` depends on build order: "before the starts are written" | low | fixed | fixed | fixed |
| 6 | a page commit lands after the `wiring:` commit | low | answered | answered | answered |
| 7 | recheck 1, gate 2: the drawing start's pin passes a start that never answers nil (break N1) | low | open | fixed | fixed |
| 8 | recheck 1, gate 2: nothing pins `quizCover`'s setter (break N3) | low | open | fixed | fixed |
| 9 | recheck 1, checklist 19: `starterKeepingNothing()`'s `Used by:` names a suite that doesn't call it | low | open | fixed | fixed |
| 10 | recheck 2, gate 2: nothing pins that a cover always has a run (break B1) | low | — | open | fixed |
| 11 | recheck 2, gate 2: nothing pins that `quizCover` is observed (break B3) | low | — | open | fixed |
| 12 | recheck 3, checklist 20 and the card: "can't make a run" isn't true; an app test can put a real cover up today | low | — | — | **open** |

**1. High: D23: the cover's three types are not yet in `SarfQuiz/Cover`.** D23 (2026-11-09) says
`QuizCover`, `QuizCoverPage` and `QuizRunStarter` go in `SarfQuiz/Cover/`, with their tests in SarfQuiz's tests and
a Mac-only exit test for each stop, as `QuizRun`'s stops have. Only `AppModel.quizCover` and `openQuiz` stay in the
app. Today all three types are in `ios/Awzan/Features/Quiz/`, and `QuizCoverTests`, `QuizCoverPageTests`,
`QuizRunStarterTests` and `QuizCoverSamples` are in `ios/AwzanTests/`. Where they sit now also breaks checklist 12.
Neither type is an `XModel`, yet `QuizCover` calls SarfQuiz (`run.end()`), and so does `QuizRunStarter`
(`QuizRun.start`). The move fixes that. The types already import only `Foundation`, `Observation` and `SarfQuiz`, so
SarfQuiz still imports no SwiftUI. Text that still describes the app folder:
- the page's header (`:5`, `:12`), section c (`:140`), section e (`:240–241`, "can't be tested there"), and decision 8;
- the card's *Needs the owner* 3, *Files*, *Choices to veto* row 8, and *Leaves for later*.

Section e names seven stops in the cover's intents. Each needs its exit test: `finish()` on Results; `finish()` with a
question of a set length unanswered; `quit()` on Results; `close()` on the quiz; `sameSetupAgain()` and
`drillAgain(_:)` on the quiz; and `drillAgain([])`. One stop, `openQuiz` with a cover already up, stays in the app
after the move, so it still has no exit test. The page should say so, and the card should name it under *Not
checked*.

**2. Medium: gate 2. Breaks 14, 15 and 16 pass every test.** The tests read every stored field by name. Nothing
names an intent or a start. I renamed `finish()` to `endQuiz()`, relabelled `openQuiz(drawingFrom:as:)` to
`openQuiz(_:kind:)`, and took the `Bool` off `sameSetupAgain()`. Each time the app built and all 9 tests passed. These
signatures are the skeleton's contract: decision 15 names them, D27 is the owner's ruling on that `Bool`, and S4.13,
S5.6, S6.3 and S7.5 are written against them. A test can pin a signature without running its stub, through a
closure it makes and never calls. In a scratch package, `let _: (Cover) -> Bool = { $0.sameSetupAgain() }` builds.
After a rename the build stops with *"value of type 'Cover' has no member …"*. One test, for the five intents, the
two starts and `openQuiz`, would catch all three breaks.

**3. Low: checklist 22. The `closeCover` choice has no row.** `QuizCover.swift:33` has `CHOICE: the owner hands in
how to take the cover down`. *Choices to veto* has no row for it, and section f has no decision with alternatives.
Section c and section e each mention the closure in passing. The alternatives:
- The cover holds `unowned let app: AppModel` and sets `app.quizCover = nil`. D23 rules this out, because SarfQuiz
  can't see `AppModel`.
- The cover's screen calls SwiftUI's `dismiss`, which sets the binding to nil with the run still going. Section e
  rules this out.
- The cover sets an `isClosed` flag that `AppModel` watches.

After the move, the closure is the only one of these that works. One row should say so.

**4. Low: question 5.** Section a answers it with "`finish()` closes the session before Results shows". Section d
lists 5 among "Questions 3, 5, 12, 13, 21 and 24 [that] need no field". Either move 5 to `finish()`'s row in d, or
mark it "not here" in a.

**5. Low: checklist 20.** `QuizCoverSamples.swift:7–8` says the internal init is used "so a test can make a run
before the starts are written". That stops being true once S4.7 merges. Say instead what will always be true: a
test makes a run with exactly the fields it needs.

**6. Low: commit order.** `e71c8e7`, a page change, lands after `be7ceb7 wiring:`. `BRIEF.md` puts code and tests in
reading order first, then the wiring, then the card. `fa996ae` (`AppModelQuizTests`) also comes after the wiring.
That one has to, because it needs the new field, and the page says why.

### Gate 2: 16 breaks, one at a time, each put back

Each break ran alone against the four cover suites (`-only-testing`) through `agent-app-test.sh`, on the agents'
simulator. The 16 ran in four batches, and each batch took the simulator lock once. After each break the five files
were restored from `git show HEAD:` and checked with `cmp`. Nothing here is saved, so there are no raw values and no
`Codable` keys. The breaks rename stored names, drop a case, and change what the init keeps. Thirteen fail. Three
pass every test (finding 2).

| # | break | caught by |
|---|---|---|
| 1 | a new cover opens on `.results(run)` | `aNewCoverShowsTheQuizOfItsRun` |
| 2 | the init calls `closeCover()` | `makingACoverClosesNothing` |
| 3 | the cover's `id` is its run's, `ObjectIdentifier(run)` (decision 2's alternative a) | `aCoverIsToldApartByItself`, both expectations |
| 4 | the cover keeps a copy of the starter on the system clock, in place of the one handed in | `aCoverKeepsItsStarter` |
| 5 | `QuizCoverPage.quiz` → `.answering` | build: `QuizCoverPageTests.swift:11`, `:18`; `QuizCoverTests.swift:32` |
| 6 | drop `QuizCoverPage.results` | build: `QuizCoverPageTests.swift:12`, `:22` |
| 7 | `QuizRunStarter.makeRecorder` → `recorder` | build: `QuizCoverSamples.swift:47`, `QuizCoverTests.swift:45`, `QuizRunStarterTests.swift:22` |
| 8 | `QuizRunStarter.now` → `clock` | build: `QuizCoverSamples.swift:47`, `QuizCoverTests.swift:44`, `QuizRunStarterTests.swift:22` |
| 9 | `QuizRunStarter.random` → `randomSource` | build: `QuizCoverSamples.swift:47`, `QuizRunStarterTests.swift:22` |
| 10 | `QuizCover.starter` → `runStarter` | build: `QuizCoverTests.swift:44`, `:45` |
| 11 | `AppModel.quizCover` → `cover` (the wiring line) | build: `AppModelQuizTests.swift:23` |
| 12 | `QuizCover` without `@Observable` | build: `QuizCoverTests.swift:68`, `requireObservable` |
| 13 | `QuizCover` without `@MainActor` | build: `QuizCoverTests.swift:69`, "does not conform to the 'Sendable' protocol" |
| 14 | `finish()` → `endQuiz()` | **nothing**: 9 of 9 pass (finding 2) |
| 15 | `openQuiz(drawingFrom:as:)` → `openQuiz(_:kind:)` | **nothing**: 9 of 9 pass (finding 2) |
| 16 | `sameSetupAgain()` returns nothing, where D27 says it returns `false` | **nothing**: 9 of 9 pass (finding 2) |

Breaks 12 and 13 are the two the card left unrun. Both stop the build. Not run: `page` without `private(set)`, and
`closeCover` made internal. A test that uses `@testable` can't see an access level, so neither is a missing test.

### The gates, re-run

- **App:** `agent-app-test.sh`: **532 tests in 83 suites passed**, `** TEST SUCCEEDED **`, as the card says. The only
  two `warning:` lines come from `appintentsmetadataprocessor`. Neither is a compiler warning.
- **SarfQuiz:** 451 tests in 71 suites passed, with one known issue. **SarfCore:** 460 tests in 91 suites passed,
  with one known issue. Neither package was touched.
- **JS:** not touched. `smoke.mjs` gave 502 passed, 0 failed, and `export-content.mjs --check` said "up to date".
- **Gate 6, the files:** `unit-files.sh <worktree> 5e54cc3` lists the card, the page, the four Swift files and the five
  test files under the unit's own commits, and only `AppModel.swift` under `wiring:`. That matches the brief: its
  two folders, the app's test folder, and the skeleton page. `RootView.swift` and `AppRoot.swift` are untouched. Under
  D23 the three types and their tests now sit in the wrong place (finding 1).
- **The card against the diff:** the *Files* table, the page's line counts (99, 31, 52, 19) and "9 new in 4 suites"
  all match. The *Wiring* diff is `be7ceb7` exactly. Every commit ends with the `Co-Authored-By` line.
- **The spec:** I read every line the page cites, and each one says what the page says. In `02-quiz.md` that is
  `:4`, `:40`, `:224`, `:275`, `:284`, `:289` and `:292`. In `05-results.md`, `:4`, `:71–73`, `:79–80`, `:84`, `:91`
  and `:110`. Also `03-practice.md:144`, `:147`; `01-home.md:89`, `:90`, `:108`; `platform.md:53–56`;
  `history-and-stats.md:49`; Q-03 ("a killed app ends the run"); D-09; `IOS_PORT_PLAN.md:269`; and
  `TECHNICAL_PLAN.md:160–161`. I also checked decision 1(b)'s claim against the live-recount page's `PracticeModel`
  init, and it has no history service.
- **The JS:** I read every line the page cites, and each one is right. In `main.js` that is `:3–4`, `:62–65`, `:73–78`
  and `:76`. In `quiz.js`, `:57–61`, `:142–143`, `:162–170` and `:277–287`. In `results.js`, `:25–35` and `:99–105`.
  Also `practice.js:29–56`, `home.js:81–96`, `state.js:47–48` and `store.js:94`, `:117`. The cover has no JS twin, so
  there is no literal-port check. Section d's table covers each JS route the cover replaces.

**Checklist items checked:** 1, 2, 4, 11, 12 (finding 1), 15, 16, 17, 18, 19, 20 (finding 5), 21, 22 (finding 3), 23,
24, 25 (finding 2), 27, 28, 31. They don't apply here: 3, 5–10, 13, 14 (no JS twin), 26, 30, 32. Item 29: my runs were
on the agents' simulator.

**Not checked:** I did not build any commit on its own. I only read the stub bodies, because running one stops the
app. The page's unmeasured claims (decision 2(b)'s empty slide, and Home reading its numbers again) are still
unmeasured.

### Fix round 1, by the writer

Commits `d842016` to `5e3761d`, then this card. I changed none of the checker's text above.

- Writer: 1 fixed. `aaa1309` moves the three types to `SarfQuiz/Cover/`, and their tests and samples to SarfQuiz's
  tests. `a2dc0e4` gives each of the seven stops its exit test, on the Mac. `5115888` names `openQuiz`'s stop as the
  one left without, as an `ACCEPTED TRADE-OFF`, and the page and *Not checked* say so too. `5e3761d` rewrites the
  page's header, section c, section e and decision 8. This card's *Needs the owner*, *Files*, *Choices to veto* and
  *Leaves for later* are rewritten.
- Writer: 2 fixed in `7d437a0`. Your breaks 14, 15 and 16 now stop the build: S1, A1 and S2 under *Proof*. So do ten
  more renames and hidden members, S3–S13 and A2–A3.
- Writer: 3 fixed. *Choices to veto* has a row, and the page has decision 16, with the three alternatives. The
  `CHOICE:` now says "the app model hands in", not "the owner", which could be read as you.
- Writer: 4 fixed in `5e3761d`. Section d traces question 5 to `finish()`, and its "no field" line says 5 is half
  here.
- Writer: 5 fixed in `aaa1309`. The `CHOICE:` about build order is gone. In SarfQuiz's tests every sample run is made
  with `QuizRun`'s internal init, so that is no longer a choice. The samples' one `CHOICE:` now says why they are the
  cover's own.
- Writer: 6 answered. A fix round doesn't rewrite history, so `e71c8e7` stays after `be7ceb7`. This round's `wiring:`
  commit, `d842016`, also comes before the code, against the brief's order. `AppModel.swift` has to import SarfQuiz
  before `QuizCover` moves there, or the app doesn't build between the two commits. With the wiring first, every
  commit of this round builds: `d842016` passes 532 tests, and `aaa1309` passes 524.

### Recheck 1, by the checker

*At `0b798ed`, 2026-11-10. I changed no code. Scratch: `$TMPDIR/sprint-skeleton-cover/checker/recheck1/`, with
`quiz-breaks.py`, `app-breaks.py`, `breaks.log` and a log for each break.*

**Status:** `git status --short` was empty before the first break, after each batch, and before this commit. HEAD
stayed at `0b798ed`.

**The first pass's findings, each with its final state**

| # | final state | what I checked |
|---|---|---|
| 1 | fixed | The three types are in `SarfQuiz/Cover/`, and their tests and samples in SarfQuiz's tests. Nothing of theirs is left in `Features/Quiz/` or `AwzanTests/`. `QuizCover` imports only Observation and `QuizRunStarter` only Foundation, so SarfQuiz still has no SwiftUI, and the cover's `run.end()` is now called inside SarfQuiz (checklist 12). `QuizCoverStopTests` has an exit test for each of the seven stops. Each passes today with its message check a known issue, so SarfQuiz has 8 known issues. `openQuiz`'s stop is named in section e's table, in decision 8, as an `ACCEPTED TRADE-OFF` in `AppModel+Quiz.swift`, and under *Not checked*. The page's header, section c, section e and decision 8 now say SarfQuiz, and so do the card's *Needs the owner*, *Files*, *Choices to veto* and *Leaves for later*. |
| 2 | fixed | I made breaks 14–16 again in the worktree. Each one stops the build (R14, R15, R16 below). One pin is weaker than its doc comment says: finding 7. |
| 3 | fixed | A row under *Choices to veto*, and decision 16 with (a)–(d). |
| 4 | fixed | Section d's `finish()` row lists 5. The line under the table says 5 is half here, as section a does. |
| 5 | fixed | The build-order `CHOICE:` is gone. The samples' one `CHOICE:` has its row, the last under *Choices to veto*. |
| 6 | answered | A fix round doesn't rewrite history. `d842016 wiring:` comes before the move so that every commit builds, and its message says so. I accept that. |

**7. Low: gate 2, break N1.** `CoverPublicAccessTests.swift:34` pins `start(drawingFrom:as:)` with a closure typed
`-> QuizRun?`. Swift turns a `QuizRun` into a `QuizRun?` without being asked. So a start that answers a plain
`QuizRun`, never nil, still builds, and 19 of 19 pass. D27's false depends on that nil, and the test's doc comment
says "a lost answer" stops the build. A binding that needs an optional pins it: `{ guard let run = $0.start(drawingFrom:
$1, as: $2) else { return nil }; return run }`. In a scratch file, a start that answers a plain run then stops the
build with "initializer for conditional binding must have Optional type". The alternative is to name it under *Not
checked*. The `Bool` pins don't have this gap, and neither does the asking start's plain `QuizRun`.

**8. Low: gate 2, break N3.** `private(set) var quizCover` builds, and `AppModelQuizTests` passes 2 of 2, because
the tests only read the field. Section c says it is a plain `var` because `RootView`'s `$model.quizCover` binding
needs a setter, and `openQuiz`'s close sets it from another file. Neither is written yet, so nothing sets it today.
One line in `AppModelQuizTests` pins it, for example `app.quizCover = nil`: `@testable` can't reach a private setter.
The alternative is to name it under *Not checked*.

**9. Low: checklist 19.** `QuizCoverSamples.swift:67` says `starterKeepingNothing()` is used by
`CoverPublicAccessTests`. That suite makes its own starter through the public init, as the app does (`:12`), and never
calls it.

**Gate 2, recheck: 9 breaks, one at a time, each put back.** The SarfQuiz breaks ran through `swift test --filter
"QuizCover|QuizRunStarter|CoverPublicAccess"`. The app breaks ran through `agent-app-test.sh
-only-testing:AwzanTests/AppModelQuizTests` on the agents' simulator. After each break, the file was written back from
`git show HEAD:` and checked with `cmp`.

| # | break | caught by |
|---|---|---|
| R14 | `finish()` → `endQuiz()` (first pass 14) | build: `CoverPublicAccessTests.swift:29`; `QuizCoverStopTests.swift:27`, `:36` |
| R15 | `openQuiz(drawingFrom:as:)` → `openQuiz(_:kind:)` (first pass 15) | build: `AppModelQuizTests.swift:31`, "incorrect argument labels in call" |
| R16 | `sameSetupAgain()` returns nothing (first pass 16) | build: `CoverPublicAccessTests.swift:32`, "cannot convert value of type '()' to closure result type 'Bool'" |
| R1 | a new cover opens on `.results(run)` (first pass 1, after the move) | `aNewCoverShowsTheQuizOfItsRun`, `theAppMakesACoverAndReadsIt` |
| R2 | the init calls `closeCover()` (first pass 2, after the move) | `makingACoverClosesNothing` |
| N1 | `start(drawingFrom:as:)` answers `QuizRun`, never nil | **nothing**: 19 of 19 pass, with the 7 known issues (finding 7) |
| N2 | `quit()`'s stub returns without stopping | `quittingOnResultsStops`: ".failure → .exitCode(0)" |
| N3 | `quizCover`'s setter made private | **nothing**: 2 of 2 pass (finding 8) |
| N4 | `finish()`'s stub stops with its real message, with the known-issue wrapper still on | `finishingOnResultsStops`: "Known issue was not recorded". So the wrapper fails if it is left on, as the `FUTURE FIX` says. `finishingWithAQuestionLeftStops` still passes, because its message is different |

N1–N4 are one part over from the fixes. N1 and N3 are beside the signature pins (finding 2), and N2 and N4 beside
the exit tests (finding 1). I did not run the first pass's breaks 3–13 again. The writer ran 1–4, 12 and 13 again in
a scratch copy. Breaks 5–11 are renames, and the moved tests still use each name.

**The gates, re-run at `0b798ed`**

- **App:** `agent-app-test.sh`: **525 tests in 80 suites passed**, `** TEST SUCCEEDED **`, as the card says. The only
  `warning:` lines come from `appintentsmetadataprocessor`. The build was incremental, so no compiler warning appeared.
- **SarfQuiz:** **470 tests in 76 suites passed, with 8 known issues**: the seven stop tests' message checks and
  `FixtureTests`. No `warning:` lines.
- **SarfCore:** 460 tests in 91 suites passed, with 1 known issue.
- **JS, not touched:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date.
- **Gate 6:** `unit-files.sh <worktree> 5e54cc3` lists these under the unit's own commits: the card, the page,
  `AppModel+Quiz.swift`, `AppModelQuizTests`, the three SarfQuiz sources, six SarfQuiz test files, and the first
  attempt's seven app files, which `aaa1309` deleted. Under `wiring:` it lists only `AppModel.swift`. The net diff is
  14 files. No `Package.swift` or `project.pbxproj` change was needed. That matches D23 and the card.
- **The card against the diff:** these all match: the tests in each file (6, 2, 2, 2 and 7, and 2 in the app), the 19
  new, the page's line counts (108, 29, 59, 21) and both *Wiring* diffs. Every commit ends with the `Co-Authored-By`
  line.

**Checklist items checked:** 1, 2, 4, 11, 12, 16, 17, 18, 19 (finding 9), 20, 21, 22, 23, 24, 25 (findings 7 and 8),
27, 28, 31. The rest don't apply, as on the first pass.

**Not checked:** I did not build each fix-round commit on its own. The writer's probe bodies are scratch, and I did
not run them; N2 and N4 are on the stubs. The page's unmeasured claims are still unmeasured.

**To merge:** findings 7 and 8 each need one test line, or one line under *Not checked*. Finding 9 is one `Used by:`
line.

### Fix round 2, by the writer

Commits `e9d6297` to `5a4109f`, then this card. I changed none of the checker's text above.

- Writer: 7 fixed in `e9d6297`. The drawing start's pin binds its answer with a `guard let`, as you suggested. N1 now
  stops the build at `CoverPublicAccessTests.swift:36` (*Proof*). The test's doc comment says a start that can't
  answer nil stops it, and one inline line says why the `guard let` is there.
- Writer: 8 fixed in `3fd26f5`. A new test, `quizCoverIsSetFromOtherFiles`, sets `app.quizCover = nil`. N3 now stops
  the build at `AppModelQuizTests.swift:31`. The app has 526 tests.
- Writer: 9 fixed in `5017c0f`. `starterKeepingNothing()`'s `Used by:` is `QuizCoverTests` and the two covers. I read
  the file's other eight `Used by:` lines against their callers, and each is right.
- `5a4109f` says in the page's section c what the two new pins catch.

### Recheck 2, by the checker

*At `065d981`, 2026-11-10. I changed no code. Scratch: `$TMPDIR/sprint-skeleton-cover/checker/recheck2/`, with
`quiz-breaks.py`, `app-breaks.py`, a log for each break, and `obsprobe/`.*

**Status:** `git status --short` was empty before the first break, after each batch, and before this commit. HEAD
stayed at `065d981`.

**Recheck 1's findings, each with its final state**

| # | final state | what I checked |
|---|---|---|
| 7 | fixed | I made N1 again in the worktree. The build stops at `CoverPublicAccessTests.swift:36`: "initializer for conditional binding must have Optional type, not 'QuizRun'". The unbroken tree builds, so the pin isn't too tight. |
| 8 | fixed | I made N3 again in the worktree, through `agent-app-test.sh -only-testing:AwzanTests/AppModelQuizTests`. The build stops at `AppModelQuizTests.swift:31`: "cannot assign to property: 'quizCover' setter is inaccessible". |
| 9 | fixed | `starterKeepingNothing()`'s `Used by:` is now `QuizCoverTests` and the two covers, which are its only callers. I also checked the file's other eight `Used by:` lines against a grep of every `QuizCoverSamples.` call. Each one is right. |

**10. Low: gate 2, break B1.** This is finding 7's gap, on the cover's run instead of the start. Make
`QuizCover.run` answer `QuizRun?` and everything still builds: Swift turns `page.run` into an optional without being
asked. All 19 tests pass, with the 7 known issues. Every test reads the run with `===`, and `===` takes optionals on
both sides (`CoverPublicAccessTests.swift:20–21`, `QuizCoverTests.swift:36`, `:49`, `QuizCoverPageTests.swift:12–13`).
But a cover always has a run. Row 6 of section a ("which run is on screen?") is answered by `run`, and a run that might
be missing breaks checklist 1. A plain-typed binding pins it: `let read: QuizRun = cover.run` in
`theAppMakesACoverAndReadsIt`, and the same for `cover.page.run`. B2 below shows what Swift says when an optional
reaches a plain `QuizRun`. The other way to settle it is one line under *Not checked*.

**11. Low: gate 2, break B3.** This is finding 8's gap, one step on. Finding 8 pinned `quizCover`'s setter for
`RootView`'s binding. The binding also needs the field to be observed. Mark it `@ObservationIgnored` and the app
builds, and `AppModelQuizTests` passes 3 of 3. Section e puts the cover up through
`.fullScreenCover(item: $model.quizCover)`, so with that break `openQuiz` would set a cover that never shows. The app
already has a test of this kind: `AppModelTests.aChangeToTheListIsSeenByWhoeverReadIt`, a `withObservationTracking`
with a `Mutex`. The same test would work here: read `app.quizCover`, set it to nil, and expect the change to be seen.
I checked this in a scratch file, `obsprobe/main.swift`, with an `@Observable` class holding an optional class field.
Setting it from nil to nil reaches the observer. With `@ObservationIgnored`, it doesn't. The other way to settle it is
one line under *Not checked*.

**Gate 2, recheck 2: 5 breaks, one at a time, each put back.** The SarfQuiz breaks ran through `swift test --filter
"QuizCover|QuizRunStarter|CoverPublicAccess"`. The app breaks ran through `agent-app-test.sh
-only-testing:AwzanTests/AppModelQuizTests` on the agents' simulator. After each break, the file was written back from
`git show HEAD:` and checked with `cmp`.

| # | break | caught by |
|---|---|---|
| N1 | `start(drawingFrom:as:)` answers `QuizRun`, never nil (recheck 1's, made again) | build: `CoverPublicAccessTests.swift:36` |
| N3 | `quizCover`'s setter made private (recheck 1's, made again) | build: `AppModelQuizTests.swift:31` |
| B1 | `QuizCover.run` answers `QuizRun?` | **nothing**: 19 of 19 pass, with the 7 known issues (finding 10) |
| B2 | `start(asking:from:)` answers `QuizRun?`, so Drill these again might get no run | build: `QuizRunStarterTests.swift:39`, "value of optional type 'QuizRun?' must be unwrapped to a value of type 'QuizRun'" |
| B3 | `quizCover` marked `@ObservationIgnored` | **nothing**: 3 of 3 pass (finding 11) |

B1 and B2 are one step on from finding 7, where Swift's quiet optionals sit on the two other reads of a run: the
cover's run and the asking start. B3 is one step on from finding 8.

**The gates, re-run at `065d981`**

- **App:** `agent-app-test.sh`: **526 tests in 80 suites passed**, `** TEST SUCCEEDED **`, as the card says. The one
  compiler warning is the base's, `ChartPickersSection.swift:43`, compiled again after the breaks touched
  `AppModel.swift`. The other two `warning:` lines are `appintentsmetadataprocessor`'s.
- **SarfQuiz:** **470 tests in 76 suites passed, with 8 known issues**. No `warning:` lines.
- **SarfCore:** 460 tests in 91 suites passed, with 1 known issue.
- **JS, not touched:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date.
- **Gate 6:** `unit-files.sh <worktree> 5e54cc3` lists the same files as at recheck 1, and only `AppModel.swift`
  under `wiring:`. The net diff is still 14 files. Fix round 2 touched only `CoverPublicAccessTests`,
  `AppModelQuizTests`, `QuizCoverSamples`, the page and the card.
- **The card against the diff:** these all match: the test counts in *Files* (3 in `AppModelQuizTests`, 2 in
  `CoverPublicAccessTests`), the build-stop lines under *Proof*, and "no new choice". No `CHOICE:` line was added. Every
  fix-round commit ends with the `Co-Authored-By` line.

**Checklist items checked:** 18 (the new first line of `AppModelQuizTests`), 19 (finding 9), 20 and 21 (the new doc
comments, and the one inline line about the `guard let`), 22, 24, 25 (findings 10 and 11), 27, 28, 31. Item 29: my app
runs were on the agents' simulator.

**Not checked:** I did not build each fix-round commit on its own. I only ran B1 on `QuizCover.run`. If
`QuizCoverPage.run` were also made optional, the same `===` reads would let it through, so the pin in finding 10 should
bind both. The observation probe is a Mac file with its own class, not `AppModel`.

**To merge:** findings 10 and 11 each need one test, or one line under *Not checked*. This is the last fix round. After
it, D4 says an uncaught break is named under *Not checked* and the unit merges.

### Fix round 3, by the writer

Commits `6b02a91` to `cc673ec`, then this card. I changed none of the checker's text above. This is the last round
(D4).

- Writer: 10 fixed in `6b02a91`. `theAppMakesACoverAndReadsIt` binds `cover.page.run` and `cover.run` each to a plain
  `QuizRun`, as you suggested, with one inline line saying why. B1 now stops the build at
  `CoverPublicAccessTests.swift:22`. Both made optional together stop it at `:21` and `:22` (*Proof*).
- Writer: 11 fixed in `ab49e52`. A new test, `aChangeToTheCoverIsSeenByWhoeverReadIt`, follows
  `AppModelTests.aChangeToTheListIsSeenByWhoeverReadIt`: it reads `app.quizCover` inside `withObservationTracking`,
  sets it to nil, and expects the change. B3 now fails it. It sets nil to nil because the app's tests can't make a
  run yet; *Not checked* says so. The app has 527 tests.
- `cc673ec` says in the page's section c what the two new pins catch.

### Recheck 3, by the checker

*At `19229fa`, 2026-11-10. This is the last check (D4). I changed no code. Scratch:
`$TMPDIR/sprint-skeleton-cover/checker/recheck3/`, with `quiz-breaks.py`, `app-breaks.py`, `probe-real-cover.py`,
and a log for each.*

**Status:** `git status --short` was empty before the first break, after each batch, after the probe, and before
this commit. HEAD stayed at `19229fa`.

**Recheck 2's findings, each with its final state**

| # | final state | what I checked |
|---|---|---|
| 10 | fixed | I made B1 again, and B1b, with `QuizCoverPage.run` and `QuizCover.run` both optional. B1 stops the build at `CoverPublicAccessTests.swift:22`, and B1b at `:21` and `:22`: "value of optional type 'QuizRun?' must be unwrapped to a value of type 'QuizRun'". The unbroken tree builds, and the cover's suites pass 19 of 19 with the 7 known issues, so the pin isn't too tight. |
| 11 | fixed | I made B3 again, through `agent-app-test.sh -only-testing:AwzanTests/AppModelQuizTests`. `aChangeToTheCoverIsSeenByWhoeverReadIt` fails at `AppModelQuizTests.swift:47`: "Expectation failed: changed.withLock { $0 }". The other 3 pass. |

**12. Low: the reason for nil to nil isn't true.** The new test's inline comment says "a test here can't make a run
until the starts are written". *Not checked* says "The app's tests can't make a run: `QuizRun`'s init is internal to
SarfQuiz". But the app's tests already reach SarfQuiz's internal inits: `SampleAnswers.swift` uses `@testable import
SarfQuiz` (ledger row 51). I checked with a probe test, added to `AppModelQuizTests` and then removed
(`probe-real-cover.py`). It walks the first-open pool, makes a `QuizRun` with its internal init and
`SampleAnswers.parseCard()`, makes a cover through the public init, and sets `app.quizCover` from nil to that cover.
It builds and the change is seen: 5 of 5 pass. So the test could put a real cover up today. Nil to nil still catches
B3, so no break is left uncaught. But the comment and the card give a reason that is false, and "until the starts
are written" goes out of date when S4.7 merges, as finding 5's line did. *Not checked* also leaves "a real cover
going up is seen" to `AppModelOpenQuizTests`, but the page's section e describes that test as covering only the
false case. To fix at merge: correct the comment and the *Not checked* line, or set a real cover in the test.

**Gate 2, recheck 3: 6 breaks, one at a time, each put back.** The SarfQuiz breaks ran through `swift test --filter
"QuizCover|QuizRunStarter|CoverPublicAccess"`, and all of them finished before any app build. The app break ran
through `agent-app-test.sh -only-testing:AwzanTests/AppModelQuizTests` on the agents' simulator. After each break,
every file it touched was written back from `git show HEAD:` and checked with `cmp`.

| # | break | caught by |
|---|---|---|
| B1 | `QuizCover.run` answers `QuizRun?` (recheck 2's, made again) | build: `CoverPublicAccessTests.swift:22` |
| B1b | `QuizCoverPage.run` and `QuizCover.run` both answer `QuizRun?` | build: `CoverPublicAccessTests.swift:21`, `:22` |
| B3 | `quizCover` marked `@ObservationIgnored` (recheck 2's, made again) | `aChangeToTheCoverIsSeenByWhoeverReadIt`, `AppModelQuizTests.swift:47` |
| C1 | `QuizCover.page` marked `@ObservationIgnored`, so the cover's screen would never see Results | **nothing**: 19 of 19 pass, with the 7 known issues. *Not checked* names it: "Whether a change to `page` tells a view that read it." No test can move `page` today: its setter is private, and every intent is a stub. |
| C2 | `sameSetupAgain()` answers `Bool?`, so a failed replay might say nothing | build: `CoverPublicAccessTests.swift:36`, "value of optional type 'Bool?' must be unwrapped to a value of type 'Bool'" |
| C3 | the cover keeps its first run beside the page, and `run` answers that | **nothing**: 19 of 19 pass, with the 7 known issues. The two differ only after a move, and *Not checked* says none of the cover's moves is tested. S4.13's replay test catches it if it reads `cover.run`, not only `cover.page`. |

C1 is one step on from finding 11: the same kind of observation, on the cover's page instead of the app model's
field. C2 and C3 are one step on from finding 10. C2 is a quiet optional on the replay's answer. In C3 the cover's run
is read from somewhere other than its page, against `QuizCoverPage`'s `CHOICE:`. I did not add a third page case.
The page's section e says the cover's screen switches on `cover.page` with no `default`, so S4.13's screen would stop
building on it.

**The gates, re-run at `19229fa`**

- **App:** `agent-app-test.sh`: **527 tests in 80 suites passed**, `** TEST SUCCEEDED **`, as the card says. The one
  compiler warning is the base's, `ChartPickersSection.swift:43`, compiled again after B3 touched `AppModel.swift`.
  The other two `warning:` lines are `appintentsmetadataprocessor`'s.
- **SarfQuiz:** **470 tests in 76 suites passed, with 8 known issues**. No `warning:` lines.
- **SarfCore:** 460 tests in 91 suites passed, with 1 known issue.
- **JS, not touched:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date.
- **Gate 6:** `unit-files.sh <worktree> 5e54cc3` lists the same files as at recheck 2, and only `AppModel.swift`
  under `wiring:`. The net diff is still 14 files. Fix round 3 touched only `CoverPublicAccessTests`,
  `AppModelQuizTests`, the page and the card.
- **The card against the diff:** these match: 4 tests in `AppModelQuizTests` and 2 in `CoverPublicAccessTests`, the
  build-stop and failure lines under *Proof* (`:21`, `:22`, `:47`), and "no new choice". No `CHOICE:` line was
  added. Every fix-round commit ends with the `Co-Authored-By` line. The one claim that doesn't hold is finding 12's.

**Checklist items checked:** 18 (the new first line of `AppModelQuizTests`), 19 and 20 (the new doc comments; finding
12), 21 (the two new inline lines, one sentence each), 22 (no new choice), 24, 25 (C1 and C3, both named under *Not
checked*), 27, 28 (no shared file this round), 29 (my app runs were on the agents' simulator), 31.

**Not checked:** I did not build each fix-round commit on its own. The probe ran only on the unbroken tree, so I did
not check that a real-cover test also catches B3.

**Still open at merge.** Finding 12 (low): one comment and one *Not checked* line. Then the gaps *Not checked*
already names, which pass every test today and wait for S4.12–4.13:
- `openQuiz`'s stop for a cover already up has no exit test, because the app's tests run on the simulator.
- No intent has a body, so no move of the cover is tested. That covers C3, `run` following the page across a move.
- Nothing checks that a change to `page` is seen (C1).
- The seven stop messages: each check is a known issue until the bodies are written.

## Wiring

Two `wiring: skeleton-cover` commits, both in `ios/Awzan/App/AppModel.swift`.

`be7ceb7`, the first attempt:

```diff
     /// The tab on screen. It lasts as long as the app is open.
     var selectedTab: AppTab = .home
+
+    /// The quiz cover over the tabs, or nil when none is up. `openQuiz` puts
+    /// one up; the cover takes itself down, at Done or Quit.
+    var quizCover: QuizCover?
```

`d842016`, fix round 1, so the field can name SarfQuiz's `QuizCover`:

```diff
 import Observation
 import SarfCore
+import SarfQuiz
```

## Leaves for later

- **S4.12–4.13** writes every body marked "written in S4.12–4.13": in SarfQuiz's `Cover/QuizCover.swift` and
  `Cover/QuizRunStarter.swift`, and in the app's `AppModel+Quiz.swift`. It writes nothing else in them. Each stop
  says the message in the page's section e. It takes the known-issue wrapper off `QuizCoverStopTests` (the `FUTURE
  FIX` there). Left on, all seven tests fail. It creates the app's `QuizCoverScreen.swift`, whose `.results` page is a
  stand-in until S6.3. It also writes the flow tests in the page's section e, which need S4.7's real starts. They go in
  SarfQuiz's tests, except `AppModelOpenQuizTests`, which is the app's. Its `wiring:` commit gives `AppModel` its
  `quizRunStarter` (and the history service and model container, if no unit has made them). It puts the one
  `.fullScreenCover` on `RootView`'s `TabView`, and adds the debug launch to `AppRoot`.
- **s4-6-4-7** changes the run page's two lines (D21, D22): the Quiz model doesn't forward `end()`, and the Results
  model starts no run. **S4.10** and **S6.1** are built to match.
- **S6.2–6.3** swaps S4.13's stand-in for `ResultsScreen` in `QuizCoverScreen.swift` (one line its brief must name).
  It says what Results shows when `sameSetupAgain()` answers false, and does the keyboard check before Same setup
  again.
- **S5.6** and **S7.4–7.5** each take `openQuiz` from `RootView`, and say what they show when it answers false. S7.5
  checks on the simulator that Home's numbers are read again after Done.
- **One `FUTURE FIX` added:** *the stop messages*, in `QuizCoverStopTests.swift`. Take the known-issue wrapper off
  once the bodies are written.
