# skeleton-cover · the quiz cover skeleton

*Branch `u/skeleton-cover` · base `5e54cc3` · kind: Logic, new shape (a skeleton) · merged at `<commit>` (I fill this in
at merge)*

## Needs the owner

Read these first, in this order. Each names the page's decision, what is built, and the one alternative worth
weighing. **1 and 2 change two lines of the quiz-run page's section e**, so S4.10 and S6.1 need your answer before
they are briefed.

1. **Decision 4 · who calls the run's `end()`.** Built: the cover. *See results* and *End quiz* call
   `cover.finish()`, ✕ then Quit calls `cover.quit()`; each ends the run and moves the cover in one call. The run
   page said the Quiz model is `end()`'s one caller. Instead: the Quiz model calls `end()`, as the run page says, and
   the screen then tells the cover (`quizModel.end()`, then `cover.showResults()`), and the cover stops if the run
   hasn't ended.
2. **Decision 5 · who starts a run.** Built: one `QuizRunStarter` (a new recorder for each run, the random source,
   the clock), held by `AppModel` and handed to each cover. Practice and Home call `appModel.openQuiz(drawingFrom:as:)`;
   Results calls `cover.sameSetupAgain()` and `cover.drillAgain(misses)`. So the Results model (S6.1) starts no run,
   where the run page said it calls the two starts. Instead: the Results model holds a starter, starts the run
   itself, and hands it over with `cover.play(run)`.
3. **Decision 8 · where the cover's three types live.** Built: `ios/Awzan/Features/Quiz/`, as my brief allows. The
   cost: app tests run on the simulator, which has no exit tests, so none of S4.13's stops (Done on the quiz page, a
   finish with cards left) can be tested, and a checker's break that removes one passes. Instead: SarfQuiz, in a
   `Cover/` folder. The three types use no SwiftUI; their tests would run on the Mac in seconds, each stop with an
   exit test. Only `AppModel.quizCover` and `openQuiz` stay in the app. That folder is outside my brief, so I did not.
4. **Decision 7 · where the Quiz and Results models live.** Built: each page carries its run; each page's screen
   makes its model from it once and keeps it in `@State`, and a replay gives the page a new identity, so a new model.
   Instead: the page carries the models, `.quiz(QuizModel)` and `.results(ResultsModel)`, made by the cover. Then
   S4.13 changes the page's two cases once S4.10 and S6.1 merge, and the cover also holds the stats service the
   Results model needs.
5. **Decision 1 · who owns "a quiz is showing".** Built: `AppModel.quizCover: QuizCover?`, presented once by
   `RootView` with `.fullScreenCover(item:)`, the cover object as the item. Instead: each tab's model holds its own
   cover. Done would need nothing to land on the right tab, but `PracticeModel`'s fixed init has no history service
   to start a run with.
6. **Decision 6 · a tab switch while a quiz is up.** Built: nothing stores the tab. Nothing can switch it while the
   cover is up (the tab bar is under it, the peeks stay inside it), so Done lands where the quiz started (D-09).
   Instead: store `startedFrom: AppTab` on the cover.
7. **Decision 9 · a start that gives no question.** Built: `openQuiz` and `sameSetupAgain()` answer false, and
   nothing moves; the caller says what the student sees. Instead: stop the app.

## What it is

The shape of the quiz cover, as three Swift types and one `AppModel` intent with doc comments, and no logic: every
body that needs one stops with "written in S4.12–4.13". `QuizCover` is one showing of the full-screen cover, from
Start to Done; `QuizCoverPage` is what it shows, the quiz or Results, each with its run; `QuizRunStarter` is what
every run the app starts is handed. **The page to read is
[`docs/max/skeletons/quiz-cover.md`](../skeletons/quiz-cover.md)**: what asks these types, the picture, every field
traced to a question, what each later unit writes, and the decisions.

## Picture

```
 Practice's Start, a Home drill ─▶ AppModel.openQuiz(drawingFrom: pool, as: kind) ─▶ Bool
                                     starter.start(…) ─▶ QuizRun?  ─▶ quizCover = QuizCover(run:, starter:, closeCover:)
 RootView ─▶ .fullScreenCover(item: $model.quizCover)

 QuizCover   page: .quiz(run) ─ finish() ─▶ .results(run) ─ sameSetupAgain() / drillAgain(_:) ─▶ .quiz(new run)
                        └─ quit() ─▶ down              └─ close() ─▶ down          the cover stays up between rounds
             starter: QuizRunStarter (makeRecorder · random · now)      closeCover: private
```

## Builds on

From the run skeleton: `QuizRun`, `SessionRecorder`, `NoHistoryRecorder`, and in signatures only S4.7's two starts.
From the saved-records skeleton: `SessionKind`. From the pool skeleton: `WordPool`. From the Question and Answer
skeleton: `Question`, `RandomSource`, `SeededRandomSource`. From the app: `AppModel`. In the tests: `SampleAnswers`
(the تَنْصُرُ parse card).

## Files

| file | owns | used by |
|---|---|---|
| `ios/Awzan/Features/Quiz/QuizCover.swift` | one showing of the cover: its page, its starter, its private close; `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain`, stubbed | `AppModel`, `RootView`, the cover's screen, the Quiz and Results screens |
| `ios/Awzan/Features/Quiz/QuizCoverPage.swift` | `.quiz(QuizRun)`, `.results(QuizRun)`, and the run read off either | `QuizCover`, the cover's screen |
| `ios/Awzan/Features/Quiz/QuizRunStarter.swift` | `makeRecorder`, `random`, `now`; the two starts, stubbed | `AppModel`, `QuizCover` |
| `ios/Awzan/Features/Quiz/AppModel+Quiz.swift` | `openQuiz(drawingFrom:as:)`, stubbed | Practice's Start, Home's drills, the debug launch |
| `ios/AwzanTests/QuizCoverSamples.swift` | a run made by hand on a walked first-open pool; a starter whose runs keep nothing | the three suites below |
| `ios/AwzanTests/QuizCoverTests.swift` | 5 tests: the new cover's page and run; its starter; making one closes nothing; told apart by itself; observed, on the main actor | gates 1, 2 |
| `ios/AwzanTests/QuizCoverPageTests.swift` | 2 tests: each page keeps its run; the two cases by name | gates 1, 2 |
| `ios/AwzanTests/QuizRunStarterTests.swift` | 1 test: the three fields by name, the recorder made only when asked | gates 1, 2 |
| `ios/AwzanTests/AppModelQuizTests.swift` | 1 test: no cover is up at launch | gates 1, 2 |
| `docs/max/skeletons/quiz-cover.md` | the reading page | you, S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5, S4.10, S6.1 |
| `ios/Awzan/App/AppModel.swift` *(wiring)* | `var quizCover: QuizCover?` | `RootView`'s binding, `openQuiz`, each cover's close |

## Read these first

1. **The page, section f**: eight decisions, then seven shorter ones, each with the JS, the spec and an example.
   Decisions 4 and 5 are the two that change the run page.
2. **The page's decision 4 table**: every way the cover comes down, and what each saves.
3. **`QuizCover`'s doc comment**: the cover as the one caller of `end()`, and why Done lands on the right tab.
4. **The page's section e, its first table**: which unit writes which body, and every shared file each touches.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `AppModel` owns the cover on screen, `quizCover: QuizCover?`; a run is started before the cover goes up | a router object; each tab's model; the run itself on `AppModel`; a value the cover's screen starts | yes — S4.13, S5.6, S6.3, S7.5 | page decision 1, the wiring |
| `.fullScreenCover(item:)` on `RootView`, once; the item is the cover object, told apart by itself | the run as the item; `isPresented:`; a `UUID` item; drawn in place of the `TabView`; a `NavigationStack` push | yes — S4.13 | `QuizCover`, decision 2 |
| Results is a page of the same cover: `QuizCoverPage.results(run)` | a push inside the cover; a second cover; the page without its run | yes — S4.13, S6.3 | `QuizCoverPage`, decision 3 |
| The cover is the one caller of `end()`: `finish()` and `quit()` end the run and move the cover in one call | the Quiz model calls `end()` (the run page), and the cover checks; the cover ends a run still going when told to close | yes — S4.10, S4.13 | `QuizCover`, decision 4 |
| One `QuizRunStarter`, on `AppModel` and each cover; the cover starts its own replays; Practice, Home and Results start nothing | the Results model starts and hands over (the run page); close and reopen; no starter type | yes — S4.13, S6.1, S6.3 | `QuizRunStarter`, decision 5 |
| Nothing stores the tab the quiz started from | `startedFrom` on the cover; close on a tab change; refuse a tab change | yes — S4.13 | decision 6 |
| Each page's screen makes its model from the page's run once, in `@State`; a replay gives the page a new identity | the page carries the models; a new model on every draw | yes — S4.13, S6.3 | decision 7 |
| The files are in `Features/Quiz/` | `App/`; SarfQuiz, where the stops could be tested | yes | decision 8 |
| `openQuiz` and `sameSetupAgain()` answer false when the start gives nothing | stop; an alert | yes — S5.6, S6.3, S7.5 | decision 9 |
| `drillAgain(_:)` takes the misses Results lists | the cover works them out | yes — S6.3 | decision 10 |
| The starter keeps one random source for every run | a function that makes one per run | yes — S4.13 | `QuizRunStarter.random`, decision 11 |
| The starter's two starts wrap `QuizRun`'s two | callers pass the three tools themselves | yes — S4.13 | decision 12 |
| `page` is `private(set)`; the intents sit in `QuizCover.swift` with bodies S4.13 writes | intents in their own file, `page` settable | yes — S4.13 | decision 13 |
| `openQuiz` stops if a cover is already up | put the new one up over it | yes — S4.13 | decision 14 |
| The names `QuizCover`, `QuizCoverPage` (`.quiz`, `.results`), `QuizRunStarter`, `quizCover`, `openQuiz`, `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain` | `QuizSession`, `QuizRouter`; `.answering`; `endQuiz`, `done` | yes | decision 15 |

## Proof

- **App:** `ios/tools/agent-app-test.sh`: **532 tests in 83 suites passed**, `** TEST SUCCEEDED **` (523 at the base;
  9 new in 4 suites), with the code as committed. No `warning:` lines (the build was incremental, so the base's known
  warning in `ChartPickersSection.swift:43`, not this unit's file, was not compiled again; the first, failed run
  showed it). Log: `$TMPDIR/sprint-skeleton-cover/app-test-2.log`. The first run failed to build: `QuizCoverSamples`
  lacked `@testable import Awzan`; fixed before any commit.
- **SarfQuiz:** 451 tests in 71 suites passed, with the base's one known issue. **SarfCore:** 460 tests in 91 suites
  passed, with the base's one known issue. Both untouched; run anyway.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date. No engine or
  JS change, so no parity snapshot.
- **Files:** `unit-files.sh <worktree> 5e54cc3` lists the page, the four Swift files and five test files under the
  unit's own commits, and `AppModel.swift` under the `wiring:` commit. Nothing else.
- **Three breaks of my own**, together in one run of the two cover suites (`-only-testing`), each aimed at its own
  test, by `$TMPDIR/sprint-skeleton-cover/breaks/run.sh`, which put the file back and checked it with `cmp`:

  | break, in `QuizCover.swift` | caught by |
  |---|---|
  | a new cover opens on `.results(run)` | `aNewCoverShowsTheQuizOfItsRun` |
  | the init calls `closeCover()` | `makingACoverClosesNothing` |
  | every cover has the same `id` | `aCoverIsToldApartByItself`, both expectations |

  A first try at the third break, an `id` read off the page, did not build: Swift 6 puts it on the main actor, and
  the `Identifiable` conformance then "crosses into main actor-isolated code". The page's decision 2 now says so.

**Not checked:** Each commit alone was not built: the app build needs the agents' simulator, and the queue for it was
long. The order was planned so each builds (the samples and both page suites land with the starter; the app model test
after the `wiring:` commit). No intent has a body, so nothing about the cover's moves is tested here; that is
S4.12–4.13's, with S4.7's starts. Not measured: whether `fullScreenCover(isPresented:)` slides down empty (decision 2
b), and whether Home is told to read its numbers again when the cover comes down. No screenshot: nothing is drawn. The
two checks in `aCoverIsObservedOnTheMainActor`, `Observable` and `Sendable`, stop the build rather than fail a test, so no
break of them was run.

## Checker found

## Wiring

The `wiring: skeleton-cover` commit, `ios/Awzan/App/AppModel.swift`:

```diff
     /// The tab on screen. It lasts as long as the app is open.
     var selectedTab: AppTab = .home
+
+    /// The quiz cover over the tabs, or nil when none is up. `openQuiz` puts
+    /// one up; the cover takes itself down, at Done or Quit.
+    var quizCover: QuizCover?
```

## Leaves for later

- **S4.12–4.13** writes every body marked "written in S4.12–4.13", in `QuizCover.swift`, `QuizRunStarter.swift` and
  `AppModel+Quiz.swift`, and nothing else in them. It creates `QuizCoverScreen.swift`, whose `.results` page is a
  stand-in until S6.3, and the flow tests the page's section e lists, which need S4.7's real starts. Its `wiring:`
  commit gives `AppModel` its `quizRunStarter` (and the history service and model container, if no unit has made
  them), puts the one `.fullScreenCover` on `RootView`'s `TabView`, and adds the debug launch to `AppRoot`.
- **S4.10** builds the Quiz model without forwarding `end()`, if decision 4 stands. **S6.1** builds the Results model
  without the two starts, if decision 5 stands.
- **S6.2–6.3** swaps S4.13's stand-in for `ResultsScreen` in `QuizCoverScreen.swift` (one line its brief must name),
  says what Results shows when `sameSetupAgain()` answers false, and does the keyboard check before Same setup again.
- **S5.6** and **S7.4–7.5** each take `openQuiz` from `RootView` and say what they show when it answers false. S7.5
  checks on the simulator that Home's numbers are read again after Done.
- **No `FUTURE FIX` was added.**
