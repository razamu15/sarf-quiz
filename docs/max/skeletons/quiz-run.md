# Skeleton · The quiz run

*One session, from its first question to its last answer: how it starts, where each question comes from, what it
keeps, and what it tells history as it goes. Nothing here is saved.*
*The Swift is in `ios/Packages/SarfQuiz/Sources/SarfQuiz/Run/`. It holds no logic. S4.6–4.7 fill it. S4.9, S4.10,
S6.1 and S7.2 build on it.*

**How to read it.** Section f, the decisions, is what needs you. Decisions 1, 3, 6 and 7 shape the most code after
them. You settled 6 and 7 on 2026-11-09: a repeat is keyed on the word a card shows (ledger D10), and decision 7
stands as built, replacing the pool skeleton's default (ledger D11). The quiz cover skeleton then moved two callers:
the cover, not the Quiz model, calls `end()` (ledger D21), and the cover, not the Results model, starts every replay
(ledger D22). Sections a and d
are the proof that every field is needed. Paths below are short: `quiz-run.js`, `relevance.js` and `drills.js` are
in `web-prototype/js/quiz/`; `quiz.js`, `results.js`, `practice.js` and `home.js` in `web-prototype/js/screens/`;
`store.js` in `web-prototype/js/history/`; `02-quiz.md` is `product-spec/screens/02-quiz.md`, and so on. Every
number marked *measured* comes from a scratch run of the JS in `$TMPDIR/sprint-skeleton-run/` (`stream.mjs`,
`repeats.mjs` and its larger runs `repeats-wide.mjs`, `drills-stream-wide.mjs` and `endless-wide.mjs`,
`timing.mjs`).

---

## a · What asks these types

Every question a consumer asks of a run. **have**: the JS answers it today. **new**: the spec or the plan asks and
the JS does not. Section d traces each field back to these numbers.

### Practice's Start (S5.3)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Start a session from the draft's plan: a set number of questions, or endless. | have | `practice.js:29–51` | `QuizRun.start(drawingFrom:as:…)`, with `.custom` or `.endless` |
| 2 | Which pool? The one the setup bar already walked, off the main thread. | new | `03-practice.md:170` | the start takes a `WordPool` |
| 3 | This plan gives no question at all. | have, an alert | `practice.js:39`, `:48`, `:54` | the start gives `nil` |
| | | new: unreachable, Start is disabled at 0 | `03-practice.md:147` | |

### Home's drills (S4.9)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 4 | A drill: five words, one parse card each. | have, its own loop | `drills.js:95–108`, `01-home.md:46` | the drill's plan, `.fixed(5)`, drawn like any other |
| 5 | No word twice in a drill. | have, by spelling | `drills.js:104`, `questions.md:185` | `RecentQuestion` (decision 6) |
| 6 | Which drill started it, for Home's hero and Results' label. | have | `home.js:87` | `sessionKind`, `.preset(drill)` |
| 7 | Can this drill give a question at all? | have | `drills.js:76–77`, `01-home.md:103` | `pool.wordCount` (the pool skeleton), before any run starts |

### Dispatch and the stream (S4.6–4.7)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 8 | Which builder makes the next question? | have | `relevance.js:122–126` | `QuestionDispatch`'s switch (section e) |
| 9 | Which kind, in a session that mixes kinds? | have | `relevance.js:125` | one live rule, picked with `random` |
| 10 | Is it one of the last 30 asked? | have | `quiz-run.js:41–44`, `questions.md:194` | `recentQuestions`, `RecentQuestion` |
| 11 | When is the pool dry? | have | `quiz-run.js:35` | `failuresBeforeGivingUp` |
| 12 | No word fits every live parse row: drop one for the rest of the session. Which one? | new | `parse.js:41–48`, `PARSE_CARD_PLAN_v1.md:293`, `MAX_UTILISATION_PLAN.md` Appendix B | `droppedForSession` |
| 13 | Where does every random pick come from? | new | `IOS_PORT_PLAN.md:246` | `QuestionStream.random` |
| 14 | An endless run keeps only what it served. | have | `quiz-run.js:76–83`, `02-quiz.md:284` | `questions`, one at a time |

### The Quiz model (S4.10)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 15 | The question on screen. | have | `quiz-run.js:88`, `quiz.js:58–59` | `currentQuestion` |
| 16 | What is picked or typed so far. One pick replaces; many toggle. | have, three fields | `quiz-run.js:65–70`, `quiz.js:89–99`, `:183–194`, `:208` | `submission` |
| 17 | Grade it, and save it at once. | have | `quiz-run.js:110–118` | `check()` (section e), through `grade()` and `recorder` |
| 18 | Is it answered, and how? | have | `quiz-run.js:103` | `currentAnswer` |
| 19 | The bar: "3 of 10" with its ticks, or ✓ and ✕ with End quiz. | have | `quiz.js:150–161`, `02-quiz.md:51–55` | `isEndless`, `total`, `currentIndex`, `score` |
| 20 | Next, or See results? | have, by drawing ahead | `quiz-run.js:121–128`, `quiz.js:142`, `:236` | `hasNext` |
| 21 | Which rows has the session stopped asking, so the bar can say so? | new | `MAX_UTILISATION_PLAN.md` Appendix B | `droppedForSession` |
| 22 | ✕: ask first only if something was answered. | have | `quiz.js:162–166`, `02-quiz.md:288` | `answers` |
| 23 | End quiz: to Results, or straight out with nothing answered. | have | `quiz.js:167–169`, `02-quiz.md:283` | `answers`; `end()`, which the quiz cover calls, not the Quiz model (ledger D21) |

### Results (S6.1)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 24 | The finished run's answers: misses, by question, vocabulary. | have | `results.js:33–37`, `:55`, `:73`, `:86` | `answers` |
| 25 | The score, in words. | have | `results.js:37`, `05-results.md:14` | `score` |
| 26 | The setup label: `Sound verbs · Parse the word`. | new | `05-results.md:14`, `:81` | `sessionKind`, `plan.quizType` |
| 27 | Same setup again: the same plan, a fresh draw; endless stays endless; saved as a replay. | have, a closure | `results.js:99–102`, `05-results.md:71`, ledger D6 | `pool`, `.replay` |
| 28 | Drill these again: every miss, as asked, with the original plan. | new | `05-results.md:72`, `:108` | `start(asking:…)`, `.given`, `pool` |
| 29 | Close the session before the streak is read. | have | `results.js:35`, `05-results.md:79` | `end()`, `endedAt` |

### The history service (S7.2)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 30 | A session began: what started it, its plan, when. | have | `store.js:94–104` | `SessionRecorder.open` |
| 31 | Each answer, the moment it is given. | have, in memory | `store.js:111–114` | `SessionRecorder.record` |
| | | new, saved at once (D-51) | `02-quiz.md:290` | |
| 32 | The session ended, at Results or on quitting. | have | `store.js:117–124`, `history-and-stats.md:49` | `SessionRecorder.close`, `endedAt` |
| 33 | Tests and previews: a run that records nothing. | have | `quiz-run.js:58`, `history-and-stats.md:50` | `NoHistoryRecorder` |
| 34 | When was each of these? | have, a clock in the file | `quiz-run.js:18` | `now` |

*Row 10:* the JS key has no word for a *Write the word* question, so an endless one ends after 14 questions. See
decision 6.

---

## b · The types, and how they connect

```
 Starting a run
   Practice's Start ───┐  the recount's pool · .custom or .endless
   a Home drill ───────┼─▶ QuizRun.start(drawingFrom: pool, as: kind, recorder:, random:, now:) ──▶ QuizRun?
   Same setup again ───┘  run.pool · .replay
   Drill these again ─────▶ QuizRun.start(asking: misses, from: run.pool, recorder:, now:) ──────▶ QuizRun
                                                                                       kind: .drillTheMisses

 QuizRun                @MainActor @Observable, in SarfQuiz
 ├ sessionKind    SessionKind          what started it            (the saved records skeleton)
 ├ pool           WordPool ─▶ plan     the plan is read off it    (the pool skeleton)
 ├ source         QuestionSource       and so, whether it is endless
 │   ├ .drawnAtStart(droppedForSession)      a set number, every one drawn at the start
 │   ├ .drawnOneAtATime(QuestionStream)      endless: the next drawn when this one is answered
 │   │        droppedForSession · recentQuestions: [RecentQuestion] · random: any RandomSource
 │   └ .given                                 Drill these again: asked exactly as they were
 ├ questions      [Question]           in the order asked
 ├ currentIndex   Int                  the one on screen
 ├ submission     Submission           picked or typed so far, not yet checked
 ├ answers        [Answer]             one per question checked
 ├ endedAt        Date?                nil while it goes on
 ├ recorder       any SessionRecorder ─▶ open · record · close ─▶ (app) HistoryRecorder ─▶ HistoryService
 └ now            () -> Date
   read off them:  plan · currentQuestion · currentAnswer? · isEndless · total? · hasNext · score: QuizScore
                   droppedForSession

 Drawing one question (S4.6–4.7)
   QuestionStream.next(from: pool)
     ├─▶ Relevance(of: pool, droppedForSession:)                       what is live now (S3.3)
     ├─▶ QuestionDispatch.question(from: pool, asking: relevance, using: &random)
     │      .parseCard(live:)      ─▶ the parse builder, with every live row
     │      .questionKinds(live:)  ─▶ one live rule at random ─▶ switch category
     │                                 produce · fromMeaning · derivedPick · derivedKind · derivedForm
     ├─▶ nil, or one of the last 30 ─▶ again; 250 in a row ─▶ the pool is dry
     └─▶ 250 in a row that found no word fitting every live row ─▶ drop a row, and go on

 Who calls whom
   QuizModel (S4.10) ─▶ pick · enterText · check · advance ─▶ the run ─▶ grade() · recorder
   QuizCover ─▶ end · QuizRunStarter ─▶ the two starts            (the quiz cover skeleton; ledger D21, D22)
   ResultsModel (S6.1) ─▶ answers · score · sessionKind · plan     starts no run
   HistoryRecorder (S7.2) ◀── open · record · close ── the run
```

A first-open Practice session of ten questions, on its third, as these types hold it:

```
 QuizRun
   sessionKind    custom
   pool           sound verbs · I, II, X · past and present active marfūʿ · 1,400 cells · length 10
   source         drawnAtStart(droppedForSession: [])
   questions      10 parse cards: تَنْصُرُ, كَتَبْنَا, …
   currentIndex   2
   submission     parse: form [I] · tense [mudari]               the doer not picked yet
   answers        تَنْصُرُ ✕ (the doer row), كَتَبْنَا ✓
   endedAt        nil
   read off them  total 10 · "3 of 10" · score 1 of 2 · hasNext true · nothing dropped
```

---

## c · The files

All in `SarfQuiz/Run/`, one type per file. Lines are the file's whole length.

| file | owns | lines |
|---|---|---|
| `QuizRun.swift` | one session: what started it, its pool, its questions, picks and answers; what the screens read off them | 159 |
| `QuestionSource.swift` | drawn at the start, drawn one at a time, or given | 27 |
| `QuestionStream.swift` | what drawing remembers: rows dropped, the last questions, the random source; its two numbers | 41 |
| `RecentQuestion.swift` | what makes two questions the same: the kind and the word the card is about, a `CardWord` (S4.6–4.7 adds `CardWord.swift`) | 31 |
| `QuizScore.swift` | words right out of words answered | 16 |
| `SessionRecorder.swift` | what a run tells history: open, record, close | 29 |
| `NoHistoryRecorder.swift` | a recorder that keeps nothing, for tests and previews | 15 |

**Who sees what.** The app reads a run and never sets it. SarfQuiz sets it, from the files the next units create
(section e), so a setter is internal, never private: a private one works only inside `QuizRun.swift`. A test file
with a plain import reads the app's column, so a read made internal stops the tests building; a setter made public
is seen by no test.

| | the app | SarfQuiz |
|---|---|---|
| `sessionKind` · `pool` | reads | reads (`let`) |
| `questions` · `currentIndex` · `submission` · `answers` · `endedAt` | reads | reads and sets: `public internal(set)` |
| `source` · `recorder` · `now` | nothing; it reads `isEndless`, `total` and `droppedForSession` | `source` read and set; `recorder` and `now` read (`let`) |
| the init | nothing; a run comes from the two starts | the starts, and tests by hand |
| `QuestionSource` · `QuestionStream` · `RecentQuestion` | nothing | all of it |
| `QuizScore` | reads its three numbers | makes it, by its internal memberwise init |
| `SessionRecorder` · `NoHistoryRecorder` | its recorder conforms to the one; tests and previews make the other | calls them |

Tests, in `Tests/SarfQuizTests/`. Nothing here is saved, so there is no raw value or saved key to pin. As in the pool
skeleton, the tests make every type by its memberwise init and read each stored field by name, so a rename stops
them building:

- `QuizRunTests`: a run keeps each of its ten fields, its recorder and its clock; another file of SarfQuiz can set
  each field an intent changes; its plan is its pool's; the question on screen is the one at its index; a question
  has an answer only once checked; a set length has a total and endless has none; the misses of an endless session
  have a set length, though their plan says endless (decision 4); another question follows until the last; an
  endless run has a next only once its check drew one (decision 5); the score counts words; the rows dropped are the source's own, and a given run drops none.
- `QuizRunObservationTests`: a view that read a field an intent changes is told when it changes. That is the five
  public fields, and the source through `droppedForSession`, which is how the app reads it.
- `RunPublicAccessTests`, with a plain `import SarfQuiz`, as the app has: it reads every field of a run and all
  that is read off them, a score's three numbers, and makes the recorder that keeps nothing.
- `QuestionSourceTests`: each case keeps what it was made with.
- `QuestionStreamTests`: its three fields by name; its two numbers, 30 and 250, from `quiz-run.js`.
- `RecentQuestionTests`: it keeps the kind and the word; a card that shows a word is keyed on it, the other three on
  their cell; the same kind showing the same word is the same question; which derivative and which form, on one
  noun, are two; تَنْصُرُ shown as she and as you (m) is one, and written as she and as you (m) is two (decision 6).
- `QuizScoreTests`: its fields; the wrong ones are the rest.
- `SessionRecorderTests`: a recorder is told its three things by name, in order; the one that keeps nothing takes
  all three.
- `RunConcurrencyTests`: the run is `Observable`; the run and a recorder class are on the main actor (each is
  `Sendable` only through it); the source, the stream, a recent question and the score are `Sendable`. Each check
  stops the tests building when its mark goes.
- What they share, one type per file: `QuizRunSamples` (the first-open plans, the pool, a run made by hand, a fixed
  clock, two answers), `SteppingRandomSource`, `RecorderKeepingALog`.

**The wiring.** `@Observable` needs macOS 14 on the Mac, and SarfQuiz's package names only iOS 18, so `swift test`
could not build `QuizRun`. The `wiring:` commit adds `.macOS(.v14)` to SarfQuiz's `Package.swift`. The app is not
affected: it is iOS only. Decision 1.

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `QuizRun` | `sessionKind` | 1, 6, 26, 27, 30 |
| | `pool` | 2, 8, 27, 28 |
| | `source` | 1, 3, 4, 14, 19, 28 |
| | `questions` | 4, 14, 15, 19, 20 |
| | `currentIndex` | 15, 18, 19, 20 |
| | `submission` | 16, 17 |
| | `answers` | 18, 22, 23, 24, 25, 28 |
| | `endedAt` | 29, 32 |
| | `recorder` | 17, 30, 31, 32, 33 |
| | `now` | 17, 30, 32, 34 |
| | `plan` *(read off the pool)* | 1, 26, 30 |
| | `currentQuestion` · `currentAnswer` *(read off the index)* | 15, 18 |
| | `isEndless` · `total` *(read off the source)* | 19, 23 |
| | `hasNext` *(read off the index)* | 20 |
| | `score` *(read off the answers)* | 19, 25 |
| | `droppedForSession` *(read off the source)* | 21 |
| `QuestionSource` | `.drawnAtStart(droppedForSession:)` | 1, 4, 21 |
| | `.drawnOneAtATime(_:)` | 1, 14, 19 |
| | `.given` | 28 |
| `QuestionStream` | `droppedForSession` | 12, 21 |
| | `recentQuestions` | 5, 10 |
| | `random` | 9, 13 |
| | `recentQuestionLimit` *(30)* | 10 |
| | `failuresBeforeGivingUp` *(250)* | 11, 12 |
| `RecentQuestion` | `category` · `cardWord` | 5, 10 |
| `QuizScore` | `correct` · `answered` | 19, 25 |
| | `wrong` *(read off them)* | 19 |
| `SessionRecorder` | `open` · `record` · `close` | 30, 31, 32 |
| `NoHistoryRecorder` | the type | 33 |

**What the JS has that is not here**, because no question above needs it:

| JS | why it went | the question it served now reads |
|---|---|---|
| `startedAt` on the run (`quiz-run.js:62`) | the recorder is told it at the start; nothing reads it after | 30: `open(_:plan:startedAt:)` |
| `plan` beside `pool` (`quiz-run.js:59`) | the pool holds its plan | 1, 26: `plan`, read off the pool |
| `mode` | named after its type | 6, 26: `sessionKind` |
| `selected`, `typed`, `axes`: one field per mode (`quiz-run.js:65–70`) | one `Submission`, whose case is the mode | 16 |
| `axisPicks` (`quiz-run.js:140`) | the submission is already the shape `grade()` takes | 17 |
| `#stream`, `null` for a set length (`quiz-run.js:74`) | the source's case says it | 19: `isEndless` |
| `hasNext()`, which draws (`quiz-run.js:121–128`) | an endless run draws in `check()`; `hasNext` only reads | 20 |
| `advance()` returning `false` | the model asks `hasNext` first; advancing past the end stops | 20 |
| `finish()`, the session for the store (`quiz-run.js:145`) | the recorder was told everything as it happened | 32 |
| `buildDrill`'s own loop (`drills.js:95–108`) | a drill is a plan, drawn by the stream | 4, 5 |
| `state.replay`, a closure (`practice.js:55`, `home.js:94`) | the run keeps its pool; Same setup again starts from it | 27 |

---

## e · What the next units fill

Signatures only. Each block says which unit writes it and which files it creates. No two units touch the same file,
and none edits a file of this skeleton.

| unit | creates | reads from this skeleton |
|---|---|---|
| **S4.6–4.7** · dispatch and the run | `Run/QuestionDispatch.swift` · `Run/QuestionStream+Next.swift` · `Run/QuizRun+Start.swift` · `Run/QuizRun+Answering.swift` · `Run/Submission+Blank.swift` · `Run/CardWord.swift` (decision 6, ledger D10); tests `QuestionDispatchTests` · `QuestionStreamNextTests` · `QuizRunStartTests` · `QuizRunAnsweringTests` | every type |
| **S4.9** · the drills | `Drills/DrillPreset+Plan.swift`; test `DrillPresetPlanTests` | the start (its test draws five) |
| **S4.10** · the Quiz model | `ios/Awzan/Features/Quiz/QuizModel.swift`; test `ios/AwzanTests/QuizModelTests.swift` | the run's reads and intents |
| **S6.1** · the Results model | `ios/Awzan/Features/Results/ResultsModel.swift`; test `ios/AwzanTests/ResultsModelTests.swift` | `answers`, `score`, `sessionKind`, `plan`. It starts no run: the quiz cover starts every replay through its `QuizRunStarter` (ledger D22) |
| **S7.2** · the recorder | `ios/Awzan/Services/HistoryRecorder.swift`; test `ios/AwzanTests/HistoryRecorderTests.swift` | `SessionRecorder` |
| **S5.3** · the Practice model | its own files | the drawing start |

**S4.6 · dispatch.**

```swift
// Run/QuestionDispatch.swift
/// Picks the builder for one question and asks it: a parse card asks every live
/// row; any other session picks one live kind at random.
/// Used by: QuestionStream's next question, its one caller.
enum QuestionDispatch {
    /// One question of a kind relevance says is live, or nil when its builder finds
    /// no word. In a parse session, nil means no word fits every live row.
    static func question(from pool: WordPool, asking relevance: Relevance,
                         using random: inout some RandomSource) -> Question?
}
```

`.parseCard(let live, _)`: nil when `live` is empty, else the parse builder with `live`. `.questionKinds(let live, _)`:
`live.randomElement(using: &random)`, nil when there is none, then a `switch` over its `category` with no `default`:
`.produce`, `.fromMeaning`, `.derivedPick`, `.derivedKind`, `.derivedForm` each call their builder; `.parse` stops,
as `QuestionRule.judgementCategory` does. The builders' names and signatures are the question-builder skeleton's;
dispatch calls them as that skeleton gives them, and if a builder takes more than the pool and the source, dispatch
takes it too and passes it on. A literal port of `relevance.js:122–126`, less the relevance it works out there.

**S4.7 · the stream.**

```swift
// Run/QuestionStream+Next.swift
extension QuestionStream {
    /// A stream that has asked nothing and dropped nothing.
    /// Used by: QuizRun's drawing start.
    init(random: some RandomSource)

    /// The next question from the pool that is not one of the last 30, or nil
    /// when the pool is dry. It may drop a parse row for the session (decision 7).
    /// Used by: QuizRun's drawing start (a set length), QuizRun.check (an endless run's next).
    mutating func next(from pool: WordPool) -> Question?
}
```

A literal port of `questionStream` (`quiz-run.js:32–48`). Each try works out
`Relevance(of: pool, droppedForSession: droppedForSession)` and asks dispatch. A nil, or a question whose
`RecentQuestion` is in `recentQuestions`, is a failure; anything else is appended, the oldest dropped past 30, the
count of failures reset, and the question returned. At 250 failures in a row the stream gives `nil`, except when it
is a parse session and every one of them was dispatch's nil: then it drops a row (decision 7) and counts again.

**S4.7 · starting a run.**

```swift
// Run/QuizRun+Start.swift
extension QuizRun {
    /// A session that draws its questions from `pool`: all of them now for a set
    /// length, or one at a time for endless. It tells the recorder it has begun.
    /// Nil when the pool gives no question.
    /// Used by: the quiz cover's run starter, for Practice's Start (custom,
    /// endless), Home's drills (preset) and Same setup again (replay).
    public static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind,
                             recorder: any SessionRecorder, random: some RandomSource,
                             now: @escaping () -> Date) -> QuizRun?

    /// A session of the questions given, asked exactly as they were, saved as
    /// drillTheMisses with the pool's plan. It tells the recorder it has begun.
    /// Used by: the quiz cover's Drill these again, through its run starter.
    public static func start(asking questions: [Question], from pool: WordPool,
                             recorder: any SessionRecorder, now: @escaping () -> Date) -> QuizRun
}
```

- **Drawing.** It stops on `.drillTheMisses`, on `.custom` or a drill with an endless plan, and on `.endless` with a
  set one; `.replay` takes either. A set length `N` asks the stream up to `N` times and keeps what comes. If the
  stream dropped a row while doing so, it draws all `N` again with that row dropped, so no card of the run asks it.
  The redraw starts from an empty window, `QuestionStream(droppedForSession: stream.droppedForSession,
  recentQuestions: [], random: stream.random)`: the cards thrown away were never asked, so they don't count as
  recent, and a small pool can still give all `N`. Zero questions gives `nil`. The source is
  `.drawnAtStart(droppedForSession: stream.droppedForSession)`. An endless plan asks the stream once, gives `nil`
  if it gets nothing, and keeps the stream: `.drawnOneAtATime(stream)`.
- **Asking.** It stops on an empty list. The source is `.given`, and the kind `.drillTheMisses`.
- **Both.** The first question goes on screen with `Submission(blankFor:)`, nothing answered, `endedAt` nil. Then
  `recorder.open(sessionKind, plan: pool.plan, startedAt: now())`.

**S4.7 · answering.**

```swift
// Run/QuizRun+Answering.swift
extension QuizRun {
    /// Picks an option of the choice question on screen: one replaces, many toggles.
    public func pick(_ key: OptionKey)
    /// Picks a chip in one row of the parse card on screen, by that row's selection rule.
    public func pick(_ key: OptionKey, in axis: ParseAxis)
    /// What is in the answer field of the typed question on screen.
    public func enterText(_ text: String)
    /// Grades the submission, tells the recorder at once, and for an endless run
    /// draws the next question. The one way an answer is made.
    @discardableResult public func check() -> Answer
    /// To the next question, with nothing picked.
    public func advance()
    /// Ends the session: Results appears, or the student quits or ends an endless run.
    public func end()
}

// Run/Submission+Blank.swift
extension Submission {
    /// Nothing picked or typed yet, in the mode of `response`:
    /// .choice(picked: []), .typed(text: ""), .parse(picked: [:]).
    /// Used by: QuizRun, as each question comes on screen.
    init(blankFor response: Response)
}
```

- `check()`: `grade(currentQuestion, submission, answeredAt: now())`, appended to `answers`, then
  `recorder.record(answer)` before it returns. For `.drawnOneAtATime`, when the question on screen is the last one
  drawn, the stream's `next(from: pool)` is appended to `questions` if it gives one.
- `end()`: `endedAt = now()`, then `recorder.close(endedAt:)`. With no answers too: the recorder knows such a session
  was never saved.
- Each stops on a mistake in the code: a pick in another mode, or for a row the card does not ask; a pick or a check
  after the question is checked; `advance()` before a check or with no next; anything after `end()`; `end()` twice.
  Every stop here and in the starts is a `preconditionFailure`, never an assertion, which a release build drops.
  Each has an exit test inside `#if os(macOS)`, as the pool skeleton's stops do.
- Whether Check is enabled is the Quiz model's: every row picked, ≥ 1 option ticked, or `TypedAnswerField.canCheck`.

**S4.9 · the drills.**

```swift
// Drills/DrillPreset+Plan.swift
extension DrillPreset {
    /// This drill's plan: five words, parsed, from the past and present active
    /// marfūʿ, in its verb types and forms, narrowed to those playable today.
    ///     salim    sālim, muḍāʿaf, mahmūz (the playable ones) · Form I
    ///     mazeed   every playable type · Forms II–X (IX gives no words)
    /// Used by: Home (each drill's pool, its Start, the hero).
    public func plan(playableTypes: [VerbType]) -> QuizPlan
}
```

A port of `planOf` (`drills.js:63–73`), with one change. The groups are expanded to their verb types here, at the
boundary, as the JS does. **The change is the length.** The JS plan keeps `quizPlan`'s default of 10
(`quiz-plan.js:37`), and `buildDrill` takes five itself (`drills.js:79`, `:95`). Here the plan says `.fixed(5)`,
because the stream draws as many as the plan asks (decision 3). So a drill's saved plan says 5, where the JS's says
10. Home walks each drill's pool off the main thread and reads `wordCount` to grey a drill out. The startup guard
`01-home.md:103` asks for is S4.9's test: each drill, every engine type playable, drawn through
`QuizRun.start(drawingFrom:…)`, gives five questions.

**S4.10, S6.1, Practice.** They call what is above. The Quiz model forwards the five intents other than `end()` and
reads the run; it works out each option's state from `submission` and `currentAnswer`, never stores it. The quiz
cover calls `end()` (ledger D21), and starts every run through one `QuizRunStarter` (ledger D22). For Results' two
buttons it starts `QuizRun.start(drawingFrom: run.pool, as: .replay, …)` and
`QuizRun.start(asking: run.answers.filter { !$0.isCorrect }.map(\.question), from: run.pool, …)`; the Results model
starts none. For Practice's Start it starts
`QuizRun.start(drawingFrom: pool, as: plan.length == .endless ? .endless : .custom, …)`.

**S7.2 · the recorder.**

```swift
// ios/Awzan/Services/HistoryRecorder.swift
/// Saves one run's history through the history service, as the run tells it.
/// Used by: the quiz cover's run starter, which makes one for each run it starts.
@MainActor final class HistoryRecorder: SessionRecorder {
    init(history: HistoryService)
}
```

`open` calls `history.openSession` and keeps the `SavedSession` it returns; `record` calls
`history.record(answer, in:)`; `close` calls `history.closeSession(_:endedAt:)`. A new one for each run. What a
failed save does is S7.2's to decide and to put on its card: the run never hears of it (decision 8).

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built. Nothing here is saved, so each is a
rename or a reshape, never a migration. But S4.6–4.7, S4.9, S4.10, S6.1 and S7.2 are all written against them.

### 1 · Where the run lives, and how the screens see it change

- **JS.** A class in `quiz-run.js`, read by the screens through `state.run`. Its header says it "Mirrors the SwiftUI
  view model named in TECHNICAL_PLAN §B.2" (`quiz-run.js:9`).
- **Plan.** `TECHNICAL_PLAN.md:114` puts `QuizRun.swift` in SarfQuiz. `IOS_PORT_PLAN.md:263` says
  `@Observable @MainActor`. `TECHNICAL_PLAN.md:160–161`: the Quiz screen's model "is derived from it rather than
  reimplementing quiz state".
- **Built.** `@MainActor @Observable public final class QuizRun`, in SarfQuiz. `import Observation` is not SwiftUI,
  so SarfQuiz still imports no SwiftUI. The Quiz model holds `let run: QuizRun`; a view that reads
  `run.currentQuestion` redraws when it changes, and Results' model reads the same run when it is over.
- **The cost.** Observation needs macOS 14 on the Mac. SarfQuiz's package names only iOS 18, so `swift test` stops
  with *"'Observable()' is only available in macOS 14.0 or newer"* (measured, in a scratch package). The `wiring:`
  commit adds `.macOS(.v14)` to `ios/Packages/SarfQuiz/Package.swift`, a shared file. The app is iOS only and builds
  as it did.
- **Alternatives.**
  - (a) In the app, `Features/Quiz/QuizRun.swift`. No package change. But the stream, the drop and the recording are
    then tested only through the app's tests, on the simulator, one unit at a time.
  - (b) A plain struct in SarfQuiz with mutating functions; the Quiz model is the only observed thing and holds
    `var run`. No Observation in SarfQuiz. But a change to any field redraws every view that reads the model, and
    Results gets a copy, not the run.
  - (c) `@available(macOS 14, *)` on the class instead of the package change. Every test of it then carries the
    same mark.
  - (d) An observed class in SarfQuiz, and the package says macOS 14. **Built.**

### 2 · Dispatch: relevance in, one builder out

- **JS.** `buildFor(pool)` works out relevance itself, then `isParse(pool) ? parseQuestion(pool, live) :
  rand(live).build(pool)` (`relevance.js:122–126`). The builder is a closure on each rule.
- **Spec and plan.** Relevance "only *decides*; it builds nothing" (`IOS_PORT_PLAN.md:248`). The pool skeleton gave
  dispatch a `switch` over `QuestionCategory` (its decision 5).
- **Built.** `QuestionDispatch.question(from: pool, asking: relevance, using: &random)`. The stream hands it the
  relevance, so the rows the session dropped apply.
  - First-open plan: `.parseCard(live: [form, tense, doer])` → the parse builder, with those three rows.
  - Derived nouns in one form: `.questionKinds(live: [derivedPick, derivedKind])` → one of the two at random → its
    builder.
- **Why a caseless enum.** A free function named `question` reads as anything, and `Dispatch` is already a system
  module's name.
- **Alternatives.**
  - (a) Dispatch works out relevance itself, as the JS does. It then needs the dropped rows handed in anyway.
  - (b) A table from category to builder, `[QuestionCategory: …]`. A kind with no builder is found when first drawn,
    not by the compiler.
  - (c) A `switch`, with relevance handed in. **Built.**

### 3 · How a run starts

- **JS.** Each starter draws and builds the run itself: `new QuizRun({ plan, pool, mode, source, record })`.
  Practice takes N from the stream, or hands it the stream (`practice.js:34–51`). Home builds five with the drill's
  own loop (`home.js:84–90`, `drills.js:95–108`). Same setup again re-runs the starter's closure, `state.replay`
  (`practice.js:55`, `home.js:94`, `results.js:99–102`).
- **Spec.** Five ways in (`02-quiz.md:32–38`): a drill of five words; Practice, fixed or endless; Same setup again,
  the same plan and a fresh draw; Drill these again, the misses verbatim. That last one "obliges a run whose source is
  a fixed list of stored questions rather than a fresh draw, and a new session mode (store the original plan)"
  (`05-results.md:72`).
- **Built.** Two starts, and a pool handed in.
  - A Sound verbs drill: `QuizRun.start(drawingFrom: drillPool, as: .preset(.salim), …)`.
  - Practice, endless: `QuizRun.start(drawingFrom: recountPool, as: .endless, …)`.
  - Same setup again, after anything: `QuizRun.start(drawingFrom: run.pool, as: .replay, …)`.
  - Drill these again: `QuizRun.start(asking: [the تَنْصُرُ card, …], from: run.pool, …)`. It saves
    `.drillTheMisses` itself.
  - A Home drill is only a plan, `.fixed(5)`, drawn by the same stream as Practice.
- **Why the drill goes through the stream.** A second round saves `replay` (ledger D6), which does not say which
  drill came first. If drills kept their own loop, Same setup again would have to know that a drill started the round
  before. Through the stream it is the same call, whatever came before.
- **The cost.** A drill gives up its own loop. Its rule, "no spelling twice", is kept by decision 6: a card that
  shows a word is keyed on that word (ledger D10).
- **Ledger D6 still holds.** Its "the Home drills port the JS as it is" is about the drills' charts, maʿrūf only, so
  a drill never asks Voice (the pool skeleton's note on the drills). Those charts are kept. It is not about
  `buildDrill`'s loop, which this decision replaces.
- **Alternatives.**
  - (a) Each starter draws and hands the run a list or a stream, as the JS. Four places draw. Same setup again must
    know how the round before was drawn.
  - (b) The run takes a plan and walks the pool itself. Then a run starts with a lexicon walk on the main thread
    (142–164 ms for the widest pool in Node, measured), or the start becomes `async`.
  - (c) Two starts, the pool handed in. **Built.**

### 4 · What the run keeps, and who owns the rest

- **JS.** The run keeps the questions, the index, the answers and the picks; the score is counted when asked; the
  generator's locals hold the window and the failures (`quiz-run.js:32–100`). Results counts every number "from its
  answers rather than tracked as the quiz went along" (`results.js:2–3`).
- **Plan.** An option's look is derived, never applied (`IOS_PORT_PLAN.md` § *How the SwiftUI code is cut*). The
  spec is silent on who owns what.
- **Built.**

  | what | owner | JS |
  |---|---|---|
  | the questions, in the order asked | `QuizRun.questions` | `#served` |
  | which is on screen | `QuizRun.currentIndex` | `index` |
  | what is picked so far | `QuizRun.submission` (decision 11) | `selected`, `typed`, `axes` |
  | the answers | `QuizRun.answers` | `answers` |
  | the score | read off the answers, never kept | `score`, a getter |
  | endless or not | the case of `QuizRun.source` | `#stream !== null` |
  | when it ended | `QuizRun.endedAt` | `endedAt`, in `finish()` |
  | the last 30, the random source | `QuestionStream` | the generator's locals |
  | the rows dropped | the stream; for a set length, the source's case once drawn | nothing |
  | what is live now | `Relevance`, worked out from the pool and the rows dropped | `relevance(pool)`, each time |
  | each option's look | the Quiz model, worked out on every draw | the screen's class names |
  | saved history | the app's recorder, through the history service | `store.js` |

  The example in section b is one moment of this table.
- **Alternatives.**
  - (a) The stream as fields on the run itself. Then a run of given questions carries a random source and a window it
    never uses.
  - (b) `isEndless` read off the plan's length. Drill these again after an endless session is a run of a set length
    whose plan says endless, so the plan can't tell. `theMissesOfAnEndlessSessionHaveASetLength` fails if it does.
  - (c) The source as one of three cases. **Built.**

### 5 · A set length is drawn at the start; endless draws one ahead

- **JS.** A set length takes its N from the stream before the run exists (`practice.js:43–47`), so its total is
  exact: a pool that runs dry at 7 gives "1 of 7". Endless draws its first in the constructor, and the next when the
  screen asks `hasNext()` after the answer (`quiz-run.js:81–82`, `:121–128`).
- **Spec.** Endless "streams" and "records only the questions it served" (D-29, `02-quiz.md:283–284`). A set length
  shows a tick per word (`02-quiz.md:51`).
- **Built.** As the JS. The endless draw moves into `check()`, so `hasNext` only reads. Nothing drawn ahead is
  recorded, because only answers are.
  - Practice for 10: ten questions in `questions` from the start, `total` 10.
  - Practice endless: one question; after its check, two; `total` nil.
  - Practice endless when the pool runs dry: after the check, still one, so no next and *See results*, as the JS
    (`quiz-run.js:124`). `anEndlessRunHasANextOnlyOnceItIsDrawn` fails if every endless run has a next.
- **Alternatives.**
  - (a) Draw every question when it is reached, a set length too. A pool that gives 7 then reads "of 10", and a
    *Next* can lead to Results.
  - (b) Draw endless questions at `advance()`, not at `check()`. *Next* or *See results* is then a guess on the
    sheet before it.
  - (c) As the JS. **Built.** *Accepted trade-off, endless only:* a row the stream drops while drawing ahead shows
    on the bar while the sheet of the card before is still up.

### 6 · What makes a question a repeat

- **JS.** The key is `category | the prompt's text, meaning or verb | slot` (`quiz-run.js:41`). A *Write the word*
  prompt has none of the three (`question.js:77`), so its key is the slot alone: at most 14 keys. Measured: an
  endless *Write the word* session on the first-open verbs ends after **14 questions**; on the widest pool, after 14
  too. A set length of 20 gets 14. The drills keep their own rule, no spelling twice (`drills.js:104`).
- **Spec.** "It avoids repeating any of the last 30 (for a parse card, keyed on the word and its slot)"
  (`questions.md:194`). "Words never repeat within a drill" (`questions.md:185`).
- **Settled: (c), ledger D10, 2026-11-09.** A repeat is the same kind showing the same word.
  `RecentQuestion(question)` keeps its `category` and a `CardWord`: `.shown(the word)` for the two prompts that show
  one (`.word`, `.derivedWord`), and `.described(its wordSpec)` for the other three (`.spec`, `.meaning`,
  `.derivedRequest`). The key is a `switch` over the five prompt kinds.
  - A parse card: `parse · shown تَنْصُرُ`. Drawn as she, and later as you (m), it is one question, so it doesn't come
    back within 30, and a drill never shows a word twice.
  - Write the word: `produce · described نصر I present active marfūʿ 3fs`. On the first-open plan it has 1,400 keys,
    not 14. Writing تَنْصُرُ as she and as you (m) are two questions: the card describes two cells.
- **What (b), the kind and the cell, would have cost**, and why it was not built. One spelling that is two cells is
  two questions. تَنْصُرُ drawn as she, and later as you (m), is the same card twice. Measured on the JS, whose key
  and the cell agree when a plan has one voice and one mood. The figures are rare events, so they move from run to
  run; each is given with how much was drawn:
  - an endless first-open session: **about 0.7%** of cards repeat a word shown in the 29 before (730 of 100,000, in
    five sessions of 20,000 that gave 0.68–0.80% each);
  - five-word drills through the stream repeat a word in **about 0.2%** of Sound verbs drills (0.21%) and Weak verbs
    drills (0.19%), and **about 0.04%** of Mazīd drills (15), 40,000 drills each. Runs of 4,000 gave 0.05–0.33%. The
    JS drill's own loop: never.
- **Alternatives.**
  - (a) The JS key. *Write the word* ends at 14.
  - (b) The kind and the cell. Built first, as the default.
  - (c) The kind and what the card shows: the word, for the two prompts that show one (`.word`, `.derivedWord`), and
    the cell for the other three. No card comes back within 30, and a drill keeps its rule. The key is then a
    `switch` over the five prompt kinds. **Built: ledger D10.**

### 7 · Dropping a parse row for the session: when, and which

- **JS.** Nothing. A parse card whose joint draw finds nothing is `null` (`parse.js:49`), the stream tries again, and
  after 250 failures in a row the session ends without a word (`quiz-run.js:35`). The `FUTURE FIX` at `parse.js:41–48`
  says to retire the row for the session and say so.
- **Spec.** A live row never vanishes from one card (`questions.md:80–81`). When the joint draw over-constrains a
  narrow pool, "when the draw fails, retire the axis for the session and say so" (`PARSE_CARD_PLAN_v1.md:293`). The
  sprint plan gives it to the quiz run, with the quiz bar saying so (Appendix B).
- **The approved default.** The pool skeleton's decision 9 left *when* and *which* to this skeleton, with a default:
  "after a draw fails, draw again leaving out one requirement at a time … and drop the first row whose absence lets a
  word through". Ledger D6 approved every default of that skeleton, this one included. Its *which* is built here as
  it stands. **Its *when*, at the first failed draw, is (a) below, and this decision replaces it with (c).** Ledger
  D11 (2026-11-09) settled it so: (c) stands, and D6's default for the *when* is gone.
- **When it bites.** Today, hardly ever. Once Voice is live, every past or present cell of a verb that takes an
  object meets both requirements. A draw fails only by chance: in a pool where one verb in 31 takes an object, about
  7% of draws (80 tries each) miss (the pool skeleton's decision 9). The drop is for a pool, a row or a requirement
  where no word can be drawn.
- **Built, and settled by ledger D11.**
  - **When:** where the JS gives up. When all of 250 failures in a row were "no word fits every live row", the stream
    drops a row instead of ending, and counts again. Failures that were repeats mean the pool is dry, and end it as
    the JS does. No new number.
  - **Which:** the pool skeleton's default. Draw again leaving out one row's requirement at a time, in card order:
    Voice's, then the doer's. Drop the first row whose absence lets a word through. If none does on its own, the
    stream ends.
  - **Where it is kept:** `droppedForSession`, handed to `Relevance(of:droppedForSession:)`, which retires the row with
    `.noWordFitsEveryRow`. The quiz bar prints it as the setup bar prints a retired row.
  - **A set length** that drops a row while being drawn draws all of it again with the row dropped, from an empty
    window, so no card of the run asks it and the bar can say so from the first card.
  - Example: Voice dropped. `droppedForSession == [.voice]`; the bar reads "Voice — no word fits every row" (the
    sentence is the Quiz model's wording); the cards after it ask form, tense, iʿrāb and the doer.
- **The cost.** 250 draws of 80 tries before a drop, on the main thread: a pause, in a case today's pools don't reach.
- **Alternatives.**
  - (a) Drop at the first draw that fails: the pool skeleton's default, approved in D6, and the spec's "when the
    draw fails". In the one-in-31 pool, Voice would go in about half of all ten-card sessions (1 − 0.927¹⁰ ≈ 53%),
    though the next draw would almost always find a word.
  - (b) After a few failed draws in a row, say 3: about 0.04% of cards in that pool. A number nothing measured.
  - (c) Where the JS gives up. **Built, in place of (a). Settled: ledger D11, 2026-11-09**, which replaces D6's
    first-failed-draw default with it.
  - For a set length: keep the cards drawn before the drop. Its first cards then ask a row the bar says is gone.

### 8 · What is saved when

- **JS.** The starter opens the session (`practice.js:40`, `:49`; `home.js:87`). Each answer goes to `recordAnswer`,
  which appends in memory (`store.js:111–114`). `endSession()` saves it all, at Results (`results.js:35`) or on
  quitting (`quiz.js:164`). A killed run keeps nothing.
- **Spec.** "Every answer is persisted the moment it is given" (D-51, `02-quiz.md:290`). Closed at Results or on
  quitting; none kept with no answers. "The recorder is injected into the run… tests construct it with a no-op"
  (`history-and-stats.md:47–50`).
- **Built.** A `@MainActor` protocol of three calls, none of which throws. The run calls `open` as it starts,
  `record` inside `check()` right after `grade()`, and `close` in `end()`. The app's recorder (S7.2) calls the
  history service, which saves a session with its first answer (the saved-records skeleton).

  ```
   21:30:00  start           open(custom, the plan, 21:30:00)       nothing saved yet
   21:31:07  check           record(تَنْصُرُ ✕)                      the session and this answer saved
   21:31:40  check           record(كَتَبْنَا ✓)                     saved
   21:33     the app killed                                          two answers kept; endedAt nil
  ```
- **Alternatives.**
  - (a) Three closures, as the JS's one `record`. Three things to pass and keep together.
  - (b) The calls throw, and the run hands the error up. The run can do nothing with it, and every intent that
    records becomes `throws`.
  - (c) The run holds the history service. SarfQuiz would see SwiftData.
  - (d) A protocol that doesn't throw; the app's recorder decides what a failed save does. **Built.**

### 9 · The random source

- **JS.** `Math.random()`, inside each builder.
- **Plan.** Every pick and shuffle takes `inout some RandomSource` (the Question and Answer skeleton's decision 5).
  The app passes the system's generator; tests a seeded one (the pool skeleton's decision 7).
- **Built.** The drawing start takes `random: some RandomSource`, and the stream keeps it as `any RandomSource`. Each
  draw hands `&random` on; Swift opens the stored source for the `inout some` it is passed to (checked in a scratch
  package). A run of given questions has none: it shuffles nothing.
  - The app: `random: SystemRandomNumberGenerator()`.
  - A test: `random: SeededRandomSource(seed: 7)` gives the same ten cards every run.
- **Alternatives.**
  - (a) A generic `QuizRun<Random>`. The Quiz model is then generic, or tied to one source, and a preview can't hand
    the app's model a seeded run.
  - (b) Each intent takes `inout random`. The Quiz model then keeps the run's random state for it.
  - (c) The stream keeps it, as `any`. **Built.**

### 10 · What runs off the main actor

- **JS.** One thread.
- **Spec.** Only the pool walk is named: "run it off the main actor" (`03-practice.md:170`, `platform.md:63`).
- **Built.** The pool is walked off the main thread before a run starts, by whoever starts it: Practice's recount,
  Home's drills. Same setup again reuses the run's pool and walks nothing. The run is on the main actor and draws on
  it, synchronously. Measured in Node on the widest pool: a parse card takes **145 µs** to build, a meaning question
  33 µs, a derived one 36 µs; a set length of 20 parse cards is about 3 ms. The stream and dispatch are plain
  synchronous code over `Sendable` values, so the drawing can move off the main thread later without a reshape. The
  recorder's writes are on the main actor too: the history service is.
- **S4.7 measures** a card in Swift on the agents' simulator and puts the number on its card.
- **Alternatives.**
  - (a) Draw the next endless question on a background task while the sheet is read. An `await` and a cancel, for
    about 0.1 ms.
  - (b) The run as an actor. Every view that reads it would `await`.
  - (c) The walk off the main thread, the run on it. **Built.**

### Other decisions

| # | Built | Instead | Why |
|---|---|---|---|
| 11 | The picks so far are the run's, as one `Submission` whose case is the mode | the Quiz model keeps them, and hands the run a `Submission` | the JS run keeps them (`quiz-run.js:65–70`), and the approved `Submission` says the run builds it "from the screen's picks". One owner for "one replaces, many toggle", tested on the Mac |
| 12 | The run is handed a clock once, `now: () -> Date` | each intent takes `at: Date` | the JS reads a clock inside (`quiz-run.js:18`); the Question and Answer skeleton said the run is handed one (its decision 6). The model then never reads a clock |
| 13 | The run keeps its pool, and reads the plan off it | the plan beside the pool, as the JS (`quiz-run.js:59–60`) | one plan, never two that disagree; Same setup again walks nothing. Whoever starts a run hands a pool made from the very plan it starts, length included |
| 14 | `QuizScore(correct:answered:)`, counted from the answers in words | `{ right, total }` (JS) | D-77: the session counts words. The JS's `total` meant answered there and questions on the run |
| 15 | `end()` closes the session once, with no answers too; a second `end()` stops | each screen calls `endSession()`, which guards itself (JS) | one caller, the quiz cover (ledger D21): its `finish()` for See results and End quiz, its `quit()` for Quit. The Quiz model doesn't forward it. The recorder knows a session with no answers was never saved |
| 16 | Drill these again asks every miss, in the order asked, with the original pool | a fresh pool, or the first two misses | it "replays the missed questions" (`05-results.md:72`), and its button reads "Drill these N again (N = the number of misses)" (`:84`); Same setup again after it needs the pool |
| 17 | The stream's two numbers, 30 and 250, are data on the stream | numbers in the code (JS) | each is one line you can read and change; a test pins each |
| 18 | A drawing start gives `nil` when the pool gives no question | stop the app | Practice can't reach it, Start is disabled at 0 (`03-practice.md:147`); Home shows a line (`01-home.md:103`) |
| 19 | No `startedAt` on the run | keep it, as the JS (`quiz-run.js:62`) | the recorder is told it at the start, and nothing reads it after |
| 20 | `NoHistoryRecorder` is public in SarfQuiz | a test-only recorder | the app's model tests and SwiftUI previews play a quiz too, as with the seeded source |

---

## Not in this skeleton, and whose it is

- **The builders' names and signatures** are the question-builder skeleton's. Dispatch calls them as it gives them.
- **Each option's look and whether Check is enabled** are the Quiz model's (S4.10), worked out from `submission` and
  `currentAnswer` on every draw.
- **The bar's sentence for a dropped row** is the Quiz model's wording. Its label is the glossary's, by
  `JudgementCategory(axis)`.
- **Which screen holds the run while the cover is up, and how the cover swaps it for a new one from Results' two
  buttons**, is the quiz cover skeleton's.
- **The Arabic keyboard check** before a *Write the word* run starts (`02-quiz.md:274`) is the Practice screen's
  (S5.6), and Results' for Same setup again.
- **Whether a change of length alone walks the pool again** is the live recount skeleton's. The run reads its length
  off `pool.plan`.
- **What a failed save does** is S7.2's.
- **A run is not resumed** after the app is killed (Q-03). Nothing of it is kept but its answers.
- **A cap on stored answers per endless session** is open (`TECHNICAL_PLAN` open decision 4).
- **Property tests owed by S4.6–4.7.**
  - Every parse card asks exactly its relevance's live rows, in card order.
  - A mixed session builds only live kinds, and over many seeds every live kind appears.
  - No question matches one of the 30 before it.
  - A set length has `min(N, what the pool gives)` questions, and a run never starts with none.
  - Every answer is recorded once, in order, before `check()` returns; a session is closed once.
  - A set length that dropped a row asks it on no card; a dropped row is retired with `.noWordFitsEveryRow`.
  - An endless *Write the word* session goes past 14 questions.
  - A seeded run gives the same questions twice.
