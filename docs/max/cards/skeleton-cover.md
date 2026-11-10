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

*By the checker, first pass at `36ccb62`, 2026-11-10. I changed no code. Everything below is reported, not fixed.*

**Status before the first break:** `git status --short` was empty. It was empty after every batch of breaks, and
before this commit.

**Verdict: not ready to merge.** The owner's D23 move has not been made yet (finding 1). Besides that there is one
medium (three breaks no test catches) and four lows. D21, D22 and D24–D27 are what is built. The quiz-run page is
untouched, as the brief says: changing it is s4-6-4-7's job.

### Findings

| # | finding | severity | state |
|---|---|---|---|
| 1 | D23: the cover's three types are not yet in `SarfQuiz/Cover` | **high** | open |
| 2 | gate 2: no test pins the intents', the starts' or `openQuiz`'s signatures; breaks 14–16 pass | medium | open |
| 3 | the `closeCover` `CHOICE:` has no row under *Choices to veto* and no decision on the page | low | open |
| 4 | sections a and d disagree on question 5 | low | open |
| 5 | `QuizCoverSamples`' `CHOICE:` depends on build order: "before the starts are written" | low | open |
| 6 | a page commit lands after the `wiring:` commit | low | open |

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
