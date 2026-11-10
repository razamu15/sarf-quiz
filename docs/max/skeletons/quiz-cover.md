# Skeleton · The quiz cover

*The full-screen cover a quiz plays in, over the tabs, from Start to Done: who puts it up, what it shows, how Results
and a replay happen inside it, and every way it comes down. Nothing here is saved.*
*The Swift is in `ios/Awzan/Features/Quiz/`, with one line in `AppModel.swift` (the `wiring:` commit). It holds no
logic: each body that needs one stops with "written in S4.12–4.13". S4.12–4.13 fills them. S5.6, S6.2–6.3 and
S7.4–7.5 build on it.*

**How to read it.** Section f, the decisions, is what needs you. Decisions 1, 4 and 5 shape the most code after them.
**Decisions 4 and 5 change two lines of the quiz-run page's section e**: the Quiz model no longer calls `end()`, and
the Results model no longer starts a run. The cover does both. S4.10 and S6.1 have not started, so their briefs can
take this in. Decision 8 asks whether the cover belongs in SarfQuiz instead, which my brief's folders don't allow.
Sections a and d are the proof that every field is needed. Paths below are short: `quiz.js`, `results.js`,
`practice.js` and `home.js` are in `web-prototype/js/screens/`; `main.js` in `web-prototype/js/`; `state.js` in
`web-prototype/js/ui/`; `store.js` in `web-prototype/js/history/`; `02-quiz.md` is `product-spec/screens/02-quiz.md`,
`platform.md` is `product-spec/reference/platform.md`, and so on. *The run page* is
`docs/max/skeletons/quiz-run.md`.

---

## a · What asks these types

Every question a consumer asks of the cover. **have**: the JS answers it today. **new**: the spec or the plan asks
and the JS does not. Section d traces each field back to these numbers.

In the JS there is no cover. `main.js` holds the one run in `state.run` and redraws the whole page as the quiz
(`main.js:62–65`), then as Results (`results.js:33`), and leaving always goes to Home (`main.js:73–78`).

### Practice's Start (S5.6)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Start: play the pool the count walked, as custom or endless, in the cover. | have: the page becomes the quiz | `practice.js:29–56`, `main.js:62–65` | `AppModel.openQuiz(drawingFrom:as:)` |
| | | new: a full-screen cover | `03-practice.md:144` | |
| 2 | The start gave no question. | have, an alert | `practice.js:54` | `openQuiz` answers false, and nothing goes up |
| | | new: unreachable, Start is off at zero | `03-practice.md:147` | |
| 3 | Write the word: the Arabic keyboard check comes first. | new | `02-quiz.md:275` | not here: Practice checks before it calls `openQuiz` |

### Home's drills (S7.4–7.5)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 4 | Start, or a tapped row: a drill, in the cover. | have | `home.js:81–96`; `01-home.md:89` | `openQuiz(drawingFrom: the drill's pool, as: .preset(drill))` |
| 5 | After Done, the streak and the hero count the session. | new | `05-results.md:110`, `01-home.md:90` | `finish()` closes the session before Results shows; Home reads it again (not here) |

### The Quiz screen (S4.12–4.13)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 6 | Is a quiz up, and which run is on screen? | have | `state.js:47`, `main.js:62–65` | `AppModel.quizCover`, `QuizCover.page`, `run` |
| 7 | Over the tabs, with no tab bar. | have: the quiz redraws the page without one | `quiz.js:57–61` | `.fullScreenCover(item: $model.quizCover)` on `RootView` |
| | | new: a full-screen cover | `02-quiz.md:4`, `platform.md:55`, D-09 | |
| 8 | See results, after the last answer: Results, in the same cover. | have | `quiz.js:142–143`, `results.js:33` | `finish()` |
| 9 | End quiz: Results with the count served, or straight out with nothing answered. | have | `quiz.js:168–170`; `02-quiz.md:284` | `finish()` |
| 10 | ✕: ask first if anything was answered. Quit ends the session, keeps the answers, and leaves. | have | `quiz.js:162–167`; `02-quiz.md:289` | `quit()`. The asking is the Quiz screen's |
| 11 | Leaving: back to the tab it started from. | have: always to Home | `main.js:73–78` | the tab under the cover never changes (decision 6) |
| | | new: where it started | D-09, `02-quiz.md:40` | |
| 12 | Full table: over the quiz, and the run goes on. | have: to the Tables tab, the run dropped | `quiz.js:277–287` | not here: the peek is the Quiz screen's, inside the cover |
| | | new | D-45, `02-quiz.md:224` | |
| 13 | A swipe down, a phone call, the app sent away or killed. | new | `02-quiz.md:292`, `platform.md:53–55` | nothing (decision 4) |
| 14 | A debug launch straight into a quiz, for screenshots. | new | `IOS_PORT_PLAN.md:269` ("driven by a hardcoded debug plan") | `openQuiz`, called from S4.13's launch hook |

### Results (S6.2–6.3)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 15 | The finished run: its answers, its score, its setup. | have | `results.js:34`, `:37` | `.results(run)` |
| 16 | The session is closed before any number is read. | have | `results.js:35`; `05-results.md:79` | `finish()` ends the run before the page changes |
| 17 | Results only with at least one answer. | have | `quiz.js:169`; `05-results.md:80` | `finish()` |
| 18 | Same setup again: a fresh draw of the same plan, in the same cover. Endless stays endless. | have, a closure | `results.js:99–102`, `practice.js:55`, `home.js:94`; `05-results.md:71` | `sameSetupAgain()` |
| 19 | Drill these N again: the misses as they were asked, in the same cover. | new | D-50, `05-results.md:72` | `drillAgain(_:)` |
| 20 | Done: close the cover, back to the tab it started from. | have: to Home | `results.js:104–105`; `05-results.md:73` | `close()` |
| 21 | See the table on a miss card: the peek, over Results. | new | `05-results.md:84` (Q-07 b) | not here: Results' own, inside the cover |

### The history service (S7.2)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 22 | A session closes when the cover comes down on a run still going. | have | `quiz.js:164`; `history-and-stats.md:49` | `quit()` ends the run; `close()` is for Results only; nothing else takes the cover down |
| 23 | Each run tells its own recorder. | have: one store | `store.js:94`, `:117`; the run page, S7.2 | `QuizRunStarter.makeRecorder` |
| 24 | A run the app is killed in keeps its answers, and is not resumed. | new | `02-quiz.md:292`, Q-03 | nothing closes it; its `endedAt` stays nil |

### Every run started (S4.13, tests, previews)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 25 | Where each run's random source and clock come from: the system's in the app, a seed and a stopped clock in a test. | new | the run page, decisions 9 and 12 | `QuizRunStarter.random`, `now` |

---

## b · The types, and how they connect

```
 Putting it up                                                          RootView
   Practice's Start ──┐ counted.pool · .custom or .endless                .fullScreenCover(item: $model.quizCover)
   a Home drill ──────┼─▶ AppModel.openQuiz(drawingFrom: pool, as: kind) ─▶ Bool
   the debug launch ──┘     ├ starter.start(drawingFrom:as:) ─▶ QuizRun?     nil: false, nothing goes up
                            └ quizCover = QuizCover(run:, starter:, closeCover: { quizCover = nil })

 AppModel                        @MainActor @Observable
 ├ selectedTab     AppTab          never set while a cover is up
 ├ quizCover       QuizCover?      nil: the tabs. A cover: over them, with no tab bar
 └ quizRunStarter  QuizRunStarter  S4.13's wiring, once the history recorder exists

 QuizCover                       @MainActor @Observable · Identifiable, by itself
 ├ page            QuizCoverPage
 │   ├ .quiz(QuizRun)              the run goes on
 │   └ .results(QuizRun)           the run has ended, with at least one answer
 ├ starter         QuizRunStarter  makeRecorder · random · now
 ├ closeCover      () -> Void      private: sets the app model's cover to nil
 └ run             read off the page

 How it moves         the button            the run                    the page              the cover
   finish()           See results           end()                      .results(run)         stays up
                      End quiz              end()                      .results(run), or ─▶  down, if nothing was answered
   quit()             ✕, then Quit          end()                                            down
   close()            Done                  ended already                                    down
   sameSetupAgain()   Same setup again      a new run, saved as replay .quiz(new run)        stays up
   drillAgain(_:)     Drill these N again   a new run of the misses    .quiz(new run)        stays up

 Who calls whom
   PracticeScreen, HomeScreen ─▶ openQuiz (a closure RootView hands them)
   QuizScreen ─▶ finish · quit          ResultsScreen ─▶ close · sameSetupAgain · drillAgain
   QuizCover ─▶ run.end() · starter.start(…) · closeCover()
```

One showing, as these types hold it:

```
 21:30  Practice's Start   openQuiz(pool, as: .custom)   run A opens its session            page quiz(A)
 21:41  See results         finish()                       A.end(): its session closed         page results(A)
 21:42  Same setup again    sameSetupAgain()               run B opens a session, as replay    page quiz(B)    the same cover
 21:45  ✕, then Quit        quit()                         B.end(): closed, its 3 answers kept the cover down, on Practice
```

---

## c · The files

In `ios/Awzan/Features/Quiz/`, one type per file. The cover is how the quiz is shown, and Results is its last page,
so its files sit with the quiz's. `App/` holds the app's root, its tabs and its shared model. Lines are the file's
whole length.

| file | owns | lines |
|---|---|---|
| `QuizCover.swift` | one showing of the cover: its page, its starter, how it closes; the five things its buttons do | 99 |
| `QuizCoverPage.swift` | the two pages, each with its run | 31 |
| `QuizRunStarter.swift` | what every run is handed, and the two ways to start one | 52 |
| `AppModel+Quiz.swift` | `openQuiz`: a tab puts the cover up | 19 |

The `wiring:` commit adds one stored field to `ios/Awzan/App/AppModel.swift`: `var quizCover: QuizCover?`. An
extension can't hold a stored field, and `RootView`'s binding needs it. It is nil until S4.13 writes `openQuiz`.

**Who sees what.** The app is one module, so everything here is internal. `page` is `private(set)`, and the intents
that set it are in `QuizCover.swift`, so nothing else can move the cover. `closeCover` is private, so a screen can't
take the cover down without ending the run. `AppModel.quizCover` is a plain `var`, because `RootView`'s
`$model.quizCover` binding needs a setter.

Tests, in `ios/AwzanTests/`. Nothing here is saved, so there is no raw value or saved key to pin. As in the run page,
the tests make each type and read each stored field by name, so a rename stops them building:

- `QuizCoverTests`: a new cover shows the quiz of the run it was given, and reads its run off the page; it keeps its
  starter; making one takes nothing down; a cover is told apart by itself, so two covers of one run differ; it is
  `Observable`, and `Sendable` only through the main actor.
- `QuizCoverPageTests`: each page keeps its run; the two cases by name.
- `QuizRunStarterTests`: a starter keeps its three fields; it makes a recorder only when asked.
- `AppModelQuizTests`: no cover is up at launch. It lands after the `wiring:` commit, which it needs.
- What they share: `QuizCoverSamples`, a run made by hand through `@testable import SarfQuiz` (the parse card for
  تَنْصُرُ on a walked first-open pool) and a starter whose runs keep nothing.

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `AppModel` | `quizCover` | 6, 7, 11, 20, 22 |
| | `openQuiz(drawingFrom:as:)` *(an intent)* | 1, 2, 4, 14 |
| `QuizCover` | `page` | 6, 8, 9, 15, 16, 18, 19 |
| | `starter` | 18, 19, 23, 25 |
| | `closeCover` | 10, 20, 22 |
| | `id` *(its own identity)* | 7, 18, 19 |
| | `run` *(read off the page)* | 6, 15 |
| | `finish()` · `quit()` · `close()` | 8, 9, 10, 16, 17, 20, 22 |
| | `sameSetupAgain()` · `drillAgain(_:)` | 18, 19 |
| `QuizCoverPage` | `.quiz(QuizRun)` | 6, 8, 18, 19 |
| | `.results(QuizRun)` | 15, 16, 17 |
| | `run` *(read off the case)* | 6, 15 |
| `QuizRunStarter` | `makeRecorder` | 23 |
| | `random` · `now` | 25 |
| | `start(drawingFrom:as:)` · `start(asking:from:)` | 1, 4, 18, 19 |

Questions 3, 5, 12, 13, 21 and 24 need no field: each is answered by what is *not* here.

**What the JS has that is not here**, because no question above needs it:

| JS | why it went | the question it served now reads |
|---|---|---|
| `state.run` beside `state.tab` (`state.js:47`) | the run is on the cover's page | 6: `quizCover.page` |
| `state.replay`, a closure (`state.js:48`, `practice.js:55`, `home.js:94`) | the run keeps its pool (the run page, decision 13) | 18: `sameSetupAgain()` |
| `leaveQuiz({ keepTab })`, to Home unless told (`main.js:73–78`) | the tab is never changed under the cover; the peek stays inside it | 11, 20: `close()`, `quit()` |
| `startRun`, injected into Results (`results.js:25–31`) | the cover starts the next run itself | 18, 19 |
| `renderResults()`, called by the quiz (`quiz.js:143`, `:169`) | Results is a page | 8, 9: `finish()` |
| `endSession()` at Results and on ✕ (`results.js:35`, `quiz.js:164`) | the run's `end()`, called by the cover | 16, 22 |
| *New round* only when `state.replay` is set (`results.js:99`) | every run has a pool, so Same setup again always can | 18 |

---

## e · What the next units fill

Signatures are above, in the Swift. Each block says which unit writes what, and which files it creates. Every body
that says "written in S4.12–4.13" is S4.12–4.13's to write, in that file; nothing else in these files changes.

| unit | its own files | shared files, in a `wiring:` commit |
|---|---|---|
| **S4.12–4.13** | the bodies in `QuizCover.swift`, `QuizRunStarter.swift`, `AppModel+Quiz.swift`. New: `QuizCoverScreen.swift` (switches on the page), its tests (`QuizCoverFlowTests`, `QuizRunStarterStartTests`, `AppModelOpenQuizTests`) | `AppModel.swift`: `let quizRunStarter`, made from the history service; `RootView.swift`: the `.fullScreenCover`; `AppRoot.swift`: the debug launch |
| **S6.2–6.3** | `ResultsScreen.swift` and its sections. Its brief names `QuizCoverScreen.swift` for one line: the `.results` page shows `ResultsScreen` in place of S4.13's stand-in | none |
| **S5.6** | `PracticeScreen.swift`: on Start, `currentCount()`, the keyboard check for Write the word, then `openQuiz` | `RootView.swift`: hands it `model.openQuiz` |
| **S7.4–7.5** | `HomeScreen.swift` and its sections: a drill's Start calls `openQuiz` | `RootView.swift`: hands it `model.openQuiz` |
| **S4.10** | `QuizModel.swift`, as the run page says, with one change: it does not forward `end()` (decision 4) | none |
| **S6.1** | `ResultsModel.swift`, as the run page says, with one change: it starts no run (decision 5) | none |

**S4.12–4.13 · the bodies.**

- `QuizRunStarter.start(drawingFrom:as:)`: `QuizRun.start(drawingFrom: pool, as: sessionKind, recorder:
  makeRecorder(), random: random, now: now)`. `start(asking:from:)`: `QuizRun.start(asking: questions, from: pool,
  recorder: makeRecorder(), now: now)`. Each run gets a new recorder.
- `AppModel.openQuiz`: stops if a cover is already up (no tab can be tapped under one). Starts the run with
  `quizRunStarter`. On nil, answers false and changes nothing. Otherwise sets `quizCover = QuizCover(run: run,
  starter: quizRunStarter, closeCover: { [weak self] in self?.quizCover = nil })` and answers true.
- `finish()`: on the quiz page only. Stops if a run of a set length still has a question unanswered: only End quiz,
  which only an endless run shows, ends a run early. Calls `run.end()`. With no answers, `closeCover()`; otherwise
  `page = .results(run)`.
- `quit()`: on the quiz page only. `run.end()`, then `closeCover()`.
- `close()`: on the results page only. `closeCover()`.
- `sameSetupAgain()`: on the results page only. `starter.start(drawingFrom: run.pool, as: .replay)`. On nil, answers
  false and the page stays. Otherwise `page = .quiz(newRun)` and true.
- `drillAgain(_:)`: on the results page only. Stops on an empty list (the button shows only with a miss).
  `page = .quiz(starter.start(asking: misses, from: run.pool))`.
- Every stop is a `preconditionFailure`. The app's tests run on the simulator, where Swift Testing has no exit
  tests, so these stops can't be tested there (decision 8).
- The cover never calls SwiftUI's `dismiss`. If it did, the binding would set `quizCover` to nil with the run still
  going.

**S4.12–4.13 · the cover's screen.**

```swift
// Features/Quiz/QuizCoverScreen.swift
/// The quiz cover's one view: the Quiz screen or Results, as the page says.
/// Used by: RootView's full-screen cover.
struct QuizCoverScreen: View {
    let cover: QuizCover
}
```

It switches on `cover.page` with no `default`. Each run's page gets its own identity, `.id(ObjectIdentifier(run))`,
so a replay starts with a fresh Quiz model (decision 7). Until S6.3, `.results` shows a stand-in with a Done button
that calls `close()`, as `RootView`'s `EmptyTab` stands in for a tab.

**S4.12–4.13 · its tests.** They need a real start, so they run once S4.7 has merged:

- Same setup again keeps the cover: the same `id`, a new run, the page back on the quiz, `sessionKind == .replay`.
- Drill these again: a run of exactly the misses, in order, as `.drillTheMisses`, in the same cover.
- `finish()` with answers shows Results of the same run, and its `endedAt` is set; with none, the cover closes.
- `quit()` closes the cover, and the run's recorder was told `close` once.
- `close()` on Results closes the cover and tells the recorder nothing more.
- `openQuiz` with a pool that gives nothing answers false, and no cover is up.
- A recorder that keeps a log sees `open`, each `record`, `close`, in order, across a quit and a replay.

**The wiring S4.13 proposes.** `AppModel` makes `quizRunStarter` at launch: `QuizRunStarter(makeRecorder: {
HistoryRecorder(history: history) }, random: SystemRandomNumberGenerator(), now: Date.init)`. That needs the history
service, and so the one model container, if no unit before it has made them (the s7-1-7-3 card, *Needs the owner* 2).
`RootView` puts `.fullScreenCover(item: $model.quizCover) { QuizCoverScreen(cover: $0) }` on the `TabView`, once, so
the cover is above every tab.

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, what is built, and the alternatives with an example of each. Nothing here is
saved, so each is a reshape, never a migration. But S4.12–4.13, S5.6, S6.2–6.3 and S7.4–7.5 are all written against
them, and decisions 4 and 5 reach S4.10 and S6.1.

### 1 · Who owns "a quiz is showing", and what it holds

- **JS.** The router: `state.run`, a `QuizRun` or null (`state.js:47`). `main.js` "owns exactly one decision: which
  screen is showing" (`main.js:3–4`).
- **Spec.** "The selected tab, the Practice draft, the Tables selection and the live run live for the app session"
  (`platform.md:56`). Results "Starts: a new run" (`05-results.md:91`); Home "Starts: a QuizRun" (`01-home.md:108`).
- **Built.** `AppModel.quizCover: QuizCover?`, beside `selectedTab`. A cover holds the run on its page. The run is
  started *before* the cover goes up, so a cover never opens empty, and a start that gives nothing puts nothing up.
  - Practice's Start: `model.openQuiz(drawingFrom: counted.pool, as: .custom)` → `quizCover` is a cover showing ten
    parse cards.
  - Done: the cover sets `quizCover` to nil, and the tabs are back.
- **Alternatives.**
  - (a) A router object, say `AppNavigation`, holding the tab and the cover, made by `AppModel`. One more type, and
    `selectedTab` moves out of `AppModel`, a change to `AppRoot` and `RootView`. Worth it once there are several
    routes (a stats screen, a paywall); today there is one.
  - (b) Each tab's model holds its own cover, and each tab's screen puts up its own `.fullScreenCover`. Done would
    land on the right tab with nothing kept. But `PracticeModel`'s init is fixed by the live-recount page, and has no
    history service to start a run with; and Practice and Home would each carry the same cover modifier.
  - (c) `AppModel` holds the `QuizRun` itself, `var quizRun: QuizRun?`. Results then has nowhere to live but beside
    it: a second field, `isShowingResults`, that must agree with the run.
  - (d) A value that makes a run, a pool and a kind, and the cover's screen starts the run as it appears. A start
    that gives nothing would then find the cover already up, with nothing to show.
  - (e) `AppModel` holds a `QuizCover`, and the run is started first. **Built.**

### 2 · The presentation, and its item

- **JS.** None: the page is redrawn as the quiz (`quiz.js:57–61`). The tab bar is simply not drawn (`main.js:59`).
- **Spec.** "A full-screen cover over the tabs — no tab bar" (`02-quiz.md:4`). "Quiz cover suppresses the tab bar
  (`fullScreenCover`); Results lives **inside** it, so *Done* is one dismissal and *Same setup again* swaps the run
  with no navigation" (`platform.md:55`).
- **Built.** `.fullScreenCover(item: $model.quizCover)` on the `TabView` in `RootView`, once. The item is the
  `QuizCover` object, `Identifiable` by itself. A replay changes the cover's page, never the cover, so SwiftUI keeps
  it up.
  - Same setup again: the cover's `id` is the same before and after; its page goes from `results(A)` to `quiz(B)`.
  - The `id` is Swift's own for any object, read from no actor. An `id` worked out from the page does not build: in
    Swift 6 it is on the main actor, and the build stops with "conformance of 'QuizCover' to protocol
    'Identifiable' crosses into main actor-isolated code" (measured, in this unit's own break run).
- **Alternatives.**
  - (a) The item is the `QuizRun`. A replay is a new run, so a new item: SwiftUI takes the cover down and puts a new
    one up. The student would see it slide down and back up between rounds.
  - (b) `.fullScreenCover(isPresented:)`, with a Bool worked out from the cover being set. If SwiftUI draws the
    content again as the cover slides away, the cover is already nil, and it slides down empty unless the screen
    keeps a copy. With an item, SwiftUI keeps the last one while it slides. Not measured.
  - (c) A struct item with an id made up for each showing, a `UUID`. It works, but the identity is invented, where an
    object already has one.
  - (d) No system cover: `RootView` draws the quiz in place of the `TabView`. The tabs' views would be torn down and
    rebuilt, losing their scroll positions, and the slide up is ours to write.
  - (e) A push on a `NavigationStack`, with the tab bar hidden. The back button and the swipe back would leave in
    the middle of a run.
  - (f) A cover object as the item. **Built.**

### 3 · Results lives inside the same cover, as a page

- **JS.** The same page is redrawn as Results (`results.js:33–41`).
- **Spec.** "Ends in Results (inside the same cover)" (`02-quiz.md:40`); "the last page inside the quiz cover"
  (`05-results.md:4`); D-09.
- **Built.** `QuizCoverPage`: `.quiz(run)` or `.results(run)`. Each case carries its run, so the run on screen is
  read off the page, never kept beside it. The cover's screen switches on it.
  - The last Continue: `quiz(A)` becomes `results(A)`, the same run, now ended.
- **Alternatives.**
  - (a) A `NavigationStack` inside the cover, with Results pushed. Its back button would lead back to a finished
    quiz, so it must be hidden, and so must the swipe back.
  - (b) Results as a second cover, put up as the first comes down. Done would come back to a tab, but the two
    slides make the end of every quiz a flicker.
  - (c) `page` as `.quiz` and `.results` with no run, and the run as a field beside it. Two fields that change
    together on every replay.
  - (d) A page with its run. **Built.**

### 4 · How it comes down, and what each way saves

- **JS.** ✕ calls `endSession()` and leaves (`quiz.js:162–167`). End quiz goes to Results, or out with nothing
  answered (`quiz.js:168–170`). Results calls `endSession()` before it reads anything (`results.js:35`). Every exit
  goes to Home (`main.js:76`).
- **Spec.** Quit "ends the session and keeps the answers" (`02-quiz.md:289`). End quiz → Results "or straight out if
  nothing was answered" (`:284`). "Killed or backgrounded mid-quiz: answers already given stay in history … The
  in-flight run is not resumed" (`:292`, Q-03). Results "is reachable only with ≥1 answer" (`05-results.md:80`).
- **Built.** The cover is the one caller of the run's `end()`. Ending the run and moving the cover are one call:

  | the student | the cover | the run | the cover then | saved |
  |---|---|---|---|---|
  | Continue on the last card (*See results*) | `finish()` | `end()` | Results | the session closed; its answers were saved one by one |
  | End quiz, with answers | `finish()` | `end()` | Results | closed |
  | End quiz, with none | `finish()` | `end()` | down | nothing: a session with no answers is never saved |
  | ✕ with none | `quit()` | `end()` | down | nothing |
  | ✕, then Quit | `quit()` | `end()` | down, with no Results | closed, the answers kept |
  | ✕, then Cancel | — | — | as it was | — |
  | Done | `close()` | ended at Results | down | nothing more |
  | a swipe down | — | — | a full-screen cover has none | — |
  | a call, the app sent away | — | goes on | still up when the app comes back | each answer as it was given |
  | the app killed | — | never ended | gone | the answers given; `endedAt` stays nil, and the run is not resumed |

- **This changes the run page.** Its decision 15 keeps `end()` to one call per run, and says that one caller is the
  Quiz model. Here it is the cover. The Quiz model (S4.10) then forwards five intents, not six; the Quiz screen calls
  `finish()` and `quit()`.
- **Alternatives.**
  - (a) The Quiz model calls `end()`, as the run page says, and the screen then tells the cover. The cover's
    `showResults()` and `close()` stop if the run has not ended. Two calls in a row on every exit, but the run page
    stands as written.
    - End quiz: `quizModel.end()`, then `cover.showResults()`.
  - (b) The cover takes itself down whenever it is told, and ends the run if it is still going. A safety net, but
    then `end()` has two callers, and the run's second `end()` stops the app.
  - (c) The cover calls `end()`, inside the move. **Built.**
    - End quiz: `cover.finish()`.

### 5 · A replay, and who starts every run

- **JS.** Each starter builds the run and keeps a closure, `state.replay`, that builds another (`practice.js:34–56`,
  `home.js:84–95`). Results calls it through the router (`results.js:99–102`).
- **Spec.** Same setup again: "Same plan, fresh draw … Endless stays endless" (`05-results.md:71`). Drill these
  again: "the missed questions exactly as they were asked" (`:72`). "Same setup again swaps the run with no
  navigation" (`platform.md:55`).
- **The run page** gives each start a recorder, a random source and a clock, and says Practice, Home and Results
  each start their own (its section e).
- **Built.** Every run the app starts goes through one `QuizRunStarter`: a new recorder for each run, the random
  source, the clock. `AppModel` holds it and hands it to each cover. A tab asks `AppModel.openQuiz`. Results asks the
  cover, which starts the run and puts it on its page; the cover stays up.
  - Same setup again: `cover.sameSetupAgain()` starts `run.pool` as `.replay` and shows `quiz(B)`.
  - Drill these 2 again: `cover.drillAgain([the تَنْصُرُ card, the يَظْهَرُ card])` starts them as
    `.drillTheMisses`.
- **This changes the run page.** Practice, Home and Results start no run themselves. Practice can't: its init, fixed
  by the live-recount page, has no history service. The Results model (S6.1) then calls neither start.
- **Alternatives.**
  - (a) Results' model starts the run with a starter of its own, then hands it over: `cover.play(run)`. As the run
    page says. The Results model then needs the starter, and the cover takes any run, a fresh one or not.
  - (b) Done, then a new cover with the new run. The cover slides down and up between rounds, against
    `platform.md:55`.
  - (c) No starter type: `AppModel` and the cover each call `QuizRun.start` and pass `makeRecorder()`, `random` and
    `now` themselves, in three places.
  - (d) One starter, and the cover starts its replays. **Built.**

### 6 · A tab switch while a quiz is up

- **JS.** Leaving goes to Home whatever the tab was (`main.js:76`). *See the full table* switches to Tables
  (`quiz.js:284–285`).
- **Spec.** "✕ or *Done* returns to the **tab you started from**" (`02-quiz.md:40`, D-09). The peek "closes back to
  the question. It must not end the run" (D-45, `02-quiz.md:224`).
- **Built.** Nothing switches a tab while a cover is up. The tab bar is under it; the quiz's peek and Results' *See
  the table* stay inside it; `AWZAN_TAB` acts once, at launch, before any quiz. So `selectedTab` is still the tab the
  quiz started from, and Done lands on it. Nothing stores that tab.
  - Start a drill on Home, Same setup again twice, then Done: Home.
- **Alternatives.**
  - (a) Store `startedFrom: AppTab` on the cover and set it back at Done. A second fact that can only ever equal
    `selectedTab`.
  - (b) A tab change takes the cover down, ending the run. No tab change can happen today, so this is code with no
    caller.
  - (c) Refuse a tab change while a cover is up: a check on `selectedTab`. The same.
  - (d) Nothing. **Built.** If a later route (a notification, a deep link) can change the tab, it decides then.

### 7 · Where each page's model lives

- **JS.** No model: `quiz.js` and `results.js` read `state.run` directly.
- **Plan.** The Quiz model "is derived from it rather than reimplementing quiz state" (`TECHNICAL_PLAN.md:160–161`).
  "State lives at the lowest level that outlives the view that reads it" (`platform.md:56`).
- **Built.** The page carries the run, not the models. Each page's screen makes its model from that run once, and
  keeps it in `@State`. The cover's screen gives each run's page its own identity, so a replay makes a fresh model.
  This page can't name `QuizModel` or `ResultsModel`: S4.10 and S6.1 haven't built them.
  - `quiz(A)` → `QuizScreen(run: A)` makes `QuizModel(run: A)` once. Same setup again → `quiz(B)`, a new identity, a
    new model.
- **Alternatives.**
  - (a) The page carries the models: `.quiz(QuizModel)`, `.results(ResultsModel)`, made by the cover. The models
    then live as long as the page, whatever SwiftUI redraws. S4.13 changes the page's two cases once S4.10 and S6.1
    have merged, a change to this skeleton you would approve now. The cover then also holds what the Results model
    needs, the stats service.
  - (b) A new model each time the cover's screen draws, as `AppModel.more` is made. Fine only if neither model keeps
    anything. A Quiz model that remembers the peek is open, or the quit alert, would lose it whenever SwiftUI draws
    the cover's screen again.
  - (c) Made once per run, kept in the screen's `@State`. **Built.**

### 8 · Where the files live

- **Brief.** `ios/Awzan/App/` or `ios/Awzan/Features/Quiz/`.
- **Built.** `Features/Quiz/`, beside the Quiz screen. `AppModel+Quiz.swift` there follows `AppModel+More.swift` in
  `Features/More/`.
- **The cost.** The app's tests run on the simulator, about 80 s a run, and Swift Testing has no exit tests on iOS.
  So S4.13's stops (a Done on the quiz page, a finish with cards left) can't be tested, and a checker's break that
  removes one passes.
- **Alternatives.**
  - (a) `App/`, beside `AppModel` and `AppTab`: the cover is how the app shows anything over its tabs. The same cost.
  - (b) **SarfQuiz**, in a `Cover/` folder: `QuizCover`, `QuizCoverPage` and `QuizRunStarter` use no SwiftUI and only
    SarfQuiz's own types. Their tests would run on the Mac in seconds, and each stop would get an exit test, as the
    run's do. `AppModel.quizCover` and `openQuiz` stay in the app. But SarfQuiz would then hold how the app shows a
    quiz, and my brief's folders don't allow it.
  - (c) `Features/Quiz/`. **Built.**
- **Say** if (b) should be built: it moves three files and their tests, and nothing else.

### Other decisions

| # | Built | Instead | Why |
|---|---|---|---|
| 9 | `openQuiz` and `sameSetupAgain()` answer false when the start gives nothing, and nothing moves | stop the app; an alert, as the JS (`practice.js:54`) | the pool can have words and still give no question (every builder fails 250 times, the run page's decision 7). The caller says what the student sees |
| 10 | `drillAgain(_:)` takes the misses Results lists | the cover works them out from its run | what counts as a miss is then worked out in one place, the Results model |
| 11 | The starter keeps one random source for every run | a function that makes one for each run | the system's keeps no state. A seeded one makes every run of a test draw alike, which no cover test minds |
| 12 | The starter's two starts wrap `QuizRun`'s two | callers pass the three tools in each of three places | one place hands every run its tools |
| 13 | `page` is `private(set)`; the intents sit in `QuizCover.swift`, with bodies that stop until S4.13 writes them | the intents in their own file, with `page` settable from anywhere in the app | only the cover moves the cover |
| 14 | `openQuiz` stops if a cover is already up | put the new one up over it | no tab can be tapped under a cover |
| 15 | The names `QuizCover`, `QuizCoverPage` (`.quiz`, `.results`), `QuizRunStarter`, `quizCover`, `openQuiz`, `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain` | `QuizSession`, `QuizRouter`; `.answering`; `endQuiz`, `done` | each names the thing: the cover, its page, what starts a run. `done()` names the button, not what it does |

---

## Not in this skeleton, and whose it is

- **The ✕'s alert**, "Quit this quiz?", is the Quiz screen's state (S4.12–4.13), shown only when something was
  answered.
- **The peek** over the quiz, and over Results' miss cards, is each screen's own, inside the cover.
- **The Arabic keyboard check** comes before `openQuiz` (S5.6) and before `sameSetupAgain()` (S6.3). Drill these again
  of a Write the word session is not named by the spec (`02-quiz.md:275` names Start and Same setup again); S6.3 says
  what it does.
- **Home's numbers after Done** are S7.4–7.5's. The session is closed before Results shows; Home must read its
  numbers again when the cover comes down. S7.5 checks that it does, on the simulator: not measured here.
- **The page change's motion** is S4.13's. Reduced motion drops it.
- **Making the history service and the model container at launch** is S4.13's wiring, if no unit before it has.
- **A run is not resumed** after the app is killed (Q-03).
