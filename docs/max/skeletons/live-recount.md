# Skeleton · The live recount

*The setup bar's count, made again off the main thread after every change to the Practice draft. It is the app's
first cancellable background work. Nothing here is saved.*
*The Swift is in `ios/Packages/SarfQuiz/Sources/SarfQuiz/Recount/`. It holds no logic. S5.2–5.3 fill it and write
the Practice model. S5.4–5.5 read it.*

**How to read it.** Section f, the decisions, is what needs you. Decisions 2, 5 and 6 shape the most code after
them. Section e ends with a table of which Swift concurrency feature each part uses. Sections a and d are the proof
that every field is needed. Paths are short: `practice-classic.js` and `practice.js` are in
`web-prototype/js/screens/`, `state.js` and `dom.js` in `web-prototype/js/ui/`, `relevance.js` in
`web-prototype/js/quiz/`; `03-practice.md` is `product-spec/screens/03-practice.md`, `platform.md` is
`product-spec/reference/platform.md`.

---

## a · What asks these types

Every question a consumer asks of the recount. **have**: the JS answers it today. **new**: the spec or the plan asks
and the JS does not. Section d traces each field back to these numbers.

In the JS, every chip's tap redraws the whole screen (`dom.js:26`), and the redraw walks the pool again, on the
page's one thread (`practice-classic.js:133`). So the JS never has a count still running, and never a stale one. Most
of the **new** questions come from that.

### The Practice model (S5.2–5.3)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | After each change to the draft, count it again. | have, on the one thread | `practice-classic.js:52`, `:63`, `:74`, `:84`, `:94`, `:124`, `:130`, then `:133` | `SetupCounter.recount(_:)` |
| | | new, off the main actor | `03-practice.md:170`, `platform.md:63`, `IOS_PORT_PLAN.md:279` | |
| 2 | Which plan is counted? The one Start would run. | have | `practice-classic.js:133`, `state.js:53` | `draft.plan(playableTypes:)`; kept as `CountedSetup.plan` |
| 3 | The first count, before the screen first draws. | have, the first draw | `practice-classic.js:133` | `SetupCounter.count(_:)`, at once |
| 4 | A newer change replaces a count still running. | new | `IOS_PORT_PLAN.md:279` | `Task.cancel()`; `recount` throws `CancellationError` if it is cancelled before its walk |
| 5 | Is the count that just landed still the draft's? | new | `IOS_PORT_PLAN.md:279` | `CountedSetup.plan`, compared with `draft.plan(playableTypes:)` |
| 6 | Has a setting changed what is playable since the last count? | have, read on every draw | `state.js:66–72` | the same comparison |
| 7 | Start: which words to play. | have, by walking again | `practice.js:30–31` | `CountedSetup.pool` |
| 8 | Start: is there anything to play? | have | `practice.js:54`, `practice-classic.js:163`; `03-practice.md:147` | `CountedSetup.isEmpty` |
| 9 | *Same setup again*: which plan did this session run? | have | `practice.js:38`, `:50`, `quiz-run.js:59–60` | `CountedSetup.pool.plan`, the pool skeleton's question 31 |
| 10 | Tests: choose which count lands first. | new | `CHECKLIST.md` 24, gate 2 | the model's recount function, which a test holds (decision 9) |

### The setup bar (S5.4–5.5)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 11 | How many, in which unit: `≈ 1,400 words`. | have | `practice-classic.js:156–160`, `relevance.js:143–147`; `03-practice.md:58`, `:78–86` | `CountedSetup.questionCount` |
| 12 | Which rows or kinds are asked: the ticks. | have | `practice-classic.js:134–138`; `03-practice.md:59` | `relevance.liveCategories` |
| 13 | Which are retired, each with its reason. | have | `practice-classic.js:139`; `03-practice.md:60–61`, `:72` | `relevance.retired` |
| 14 | Nothing to ask: one line, every reason, and Start disabled at its size. | have | `practice-classic.js:138`, `:158–163`; `03-practice.md:76`, `:133`, `:174` | `CountedSetup.isEmpty` (decision 11) |
| 15 | What to show while a count runs. | new | `platform.md:63` | the last `CountedSetup` that landed (decision 7) |
| 16 | The length row: 5 · 10 · 20 · ∞. | have | `practice-classic.js:127–131`; `03-practice.md:62`, `:75` | the draft's `length`; not the count |

### The setup sections (S5.4–5.5)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 17 | Can the Voice chips apply? Not with only the amr. | have | `practice-classic.js:68–74`; `03-practice.md:116`, `:173` | the draft, at once, not the count (decision 3): `PlanDraft.voiceApplies`, section e |
| 18 | Can the Iʿrāb chips apply? Only with the muḍāriʿ. | have | `practice-classic.js:77–88`; `03-practice.md:113`, `:172` | `PlanDraft.moodApplies` |
| 19 | Are the chart axes shown? Not for derived nouns. | have | `practice-classic.js:55–56`; `03-practice.md:133`, `:178` | `PlanDraft.chartAxesApply` |
| 20 | Does the pool disable a chip it finds no words for? | have: no | `practice-classic.js:110`; `03-practice.md:127`, `:133` | no: the count says so. Nothing in the recount. |
| 21 | How many charts are in scope: `2 of 9`. | new | `03-practice.md:32`, `:117` | `draft.plan(playableTypes:).charts.count`; no walk |

---

## b · The types, and how they connect

```
 PracticeModel  @MainActor, in the app                        SarfQuiz/Recount
   draft: PlanDraft
   a chip ─▶ draft.toggle(…) ─▶ recountDraft()
                                  runningRecount?.cancel()                    Task.cancel()
                                  plan = draft.plan(playableTypes:)
                                  runningRecount = Task {                    starts on the main actor
                                      try await recount(plan) ─────────────▶ SetupCounter.recount(_:)   @concurrent
                                                                               ├ already cancelled? throw CancellationError
                                                                               └ count(plan)        on a background thread
                                                                                   WordPool(plan:lexicon:conjugation:)
                                                                                   Relevance(of: pool, droppedForSession: [])
                                                                                   QuestionCount(of: pool)
                                      ◀──────────────────────────────────── CountedSetup
                                      back on the main actor:
                                      landed.plan == draft.plan(…)?   yes: counted = landed   no: dropped
                                  }
   counted: CountedSetup ───▶ the setup bar     questionCount · relevance · isEmpty
                         ───▶ Start             pool, and the plan read off it
   init: counted = counter.count(draft.plan(…))       the first count, at once, on the main thread

 CountedSetup                    Sendable · nothing saved
   pool           WordPool
   relevance      Relevance        .parseCard / .questionKinds: live · retired
   questionCount  QuestionCount    .words(n) / .questions(n)
   plan           (read off the pool)
   isEmpty        (read off the count)

 SetupCounter                    Sendable · tied to no actor
   lexicon        LexiconService
   conjugation    ConjugationService
   count(_:)      at once, on the thread that asks                                   S5.2–5.3
   recount(_:)    @concurrent: off the main actor; cancelled before its walk, it walks nothing
```

Three taps on the first-open plan, as these types hold them. The counts are the spec's (`03-practice.md:92–94`).

```
 the draft                 the recount                                          the bar shows
 first open       P0       made at once: P0, words(1400)                        ≈ 1,400 words   Form Tense Doer
 tap majhūl       P1       R1 starts, walking P1                                ≈ 1,400 words   P0's, until one lands
 tap majhūl again P0       R1 cancelled, still walking; R2 starts on P0         ≈ 1,400 words
                           R1 lands: P1 is not the draft's plan. Dropped.
                           R2 lands: P0 is. Shown: words(1400).                 ≈ 1,400 words
 tap māḍī         P2       R3 starts on P2, lands: words(700)                   ≈ 700 words     Form Doer
```

---

## c · The files

One type per file. Lines are the file's whole length.

| file | owns | lines |
|---|---|---|
| `Recount/CountedSetup.swift` | one count of a setup: its pool, what it asks, how many; its plan and whether it is empty, read off them | 55 |
| `Recount/SetupCounter.swift` | what counts a setup: the lexicon and the service the walk needs | 31 |

Tests, in `Tests/SarfQuizTests/`. Nothing here is saved, so there is no raw value or saved key to pin. Instead the
tests make each type by its memberwise init and read each stored field by name, so a rename stops them building:

- `CountedSetupTests`: a count keeps its pool, relevance and count; its plan is its pool's, length and all; its plan
  keeps the length picked, 20 or endless; a count with words is not empty, in either unit; a count of no questions is
  empty though Write the word is live; a count with words that asks nothing is empty; a count of no words is empty; a
  count comes back from another task.
- `SetupCounterTests`: a counter keeps its lexicon and its service; it can be handed to another task.

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `CountedSetup` | `pool` | 7, 9 |
| | `relevance` | 12, 13 |
| | `questionCount` | 11, 14 |
| | `plan` *(read off the pool)* | 2, 5, 6, 9 |
| | `isEmpty` *(read off the count)* | 8, 14 |
| `SetupCounter` | `lexicon` · `conjugation` | 1, 3 |

**What the JS has that is not here**, because no question above needs it:

| JS | why it went | the question it served now reads |
|---|---|---|
| `wordPool(draftPlan(), [...playable])`'s second argument (`practice-classic.js:133`) | the plan holds playable types only (`PlanDraft.plan(playableTypes:)`; the pool skeleton's decision 6) | 2 |
| `possible` and `unit`: a number, and a word picked by quiz type (`practice-classic.js:156–157`) | the count carries its unit (the pool skeleton's decision 10) | 11 |
| the second walk at Start (`practice.js:31`) | Start plays the counted pool (decision 2) | 7 |
| `alert('No questions possible …')` (`practice.js:54`) | Start is disabled while the count shown is empty, and a tap waits for the draft's count (decision 8) | 8 |
| `hasVoiced`, `hasMudari` on the screen (`practice-classic.js:68`, `:77`) | facts of the draft, not of a count (decision 3) | 17, 18 |
| `state.practice.lastCount`, `lastLive` (`practice-wizard.js:156–157`) | they fed the wizard's delta line, which the spec dropped (`03-practice.md:17`, `:74`) | — |
| `state.practice.sample` (`practice-summary.js:46–55`) | the wizard's sample question, dropped with it (`03-practice.md:17`) | — |

---

## e · What the next units fill

Signatures only. Each block says which unit writes it. S5.2–5.3 is one unit, and S5.4–5.5 is one unit that starts
after it (`MAX_UTILISATION_PLAN.md:334–335`).

**S5.2–5.3 · the count, in SarfQuiz.**

```swift
// Recount/SetupCounter+Count.swift
extension SetupCounter {
    /// Counts a plan at once, on the thread that asks: walks its pool, then works
    /// out what the pool asks and how many questions it gives.
    /// The first-open plan walks 1,400 cells in about 3 ms.
    /// Used by: the Practice model, once, for the first-open draft; recount(_:).
    public func count(_ plan: QuizPlan) -> CountedSetup

    /// Counts a plan off the main actor. Cancelled before its walk starts, it
    /// throws and walks nothing. Once the walk starts, it runs to the end.
    /// Used by: the Practice model, after every change to the draft.
    @concurrent
    public func recount(_ plan: QuizPlan) async throws(CancellationError) -> CountedSetup
}
```

`count` makes `WordPool(plan:lexicon:conjugation:)`, then `CountedSetup(pool:relevance:questionCount:)` with
`Relevance(of: pool, droppedForSession: [])` and `QuestionCount(of: pool)`. Practice drops no row, so the set is
empty. `recount` reads `Task.isCancelled` once, throws `CancellationError()` if it is set, and calls `count`.

Its tests, in `SetupCounterCountTests`:

- The six standard plans, as all four quiz types, count to `plan-pools.json`'s `possibleQuestions`, `live` and
  `dead`, in the right unit.
- `recount` gives what `count` gives. A count's plan is the plan asked, its length included.
- A recount cancelled before it starts throws `CancellationError`. The test's task cancels itself, then calls
  `recount`. A `Task` can't take a body with a typed throw, so its body says `throws`.

**S5.2–5.3 · the Practice model, in the app.**

```swift
// ios/Awzan/Features/Practice/PracticeModel.swift
/// The Practice tab's draft, and the last count of it that landed. Every change
/// to the draft starts a recount off the main actor, and cancels the one before.
/// Used by: AppModel (makes one at launch, so the draft lasts while the app is
/// open), the Practice screen.
@MainActor @Observable
final class PracticeModel {
    /// The student's choices. Each intent changes it, then recounts.
    private(set) var draft: PlanDraft
    /// The last count that landed. The setup bar shows it while a newer one runs.
    private(set) var counted: CountedSetup
    /// The last recount started, or nil before the first change. It is kept after
    /// it ends. A newer change cancels it; tests await it.
    private(set) var runningRecount: Task<Void, Never>?
    /// A function and not a list, because a setting can change it while the app is open.
    let playableTypes: @MainActor () -> [VerbType]
    /// Counts a plan off the main actor: the counter's `recount` in the app, and
    /// one the test holds in the model's tests.
    let recount: @Sendable (QuizPlan) async throws(CancellationError) -> CountedSetup

    /// Counts the draft once, at once, with `counter.count`.
    init(draft: PlanDraft, counter: SetupCounter,
         playableTypes: @escaping @MainActor () -> [VerbType],
         recount: @escaping @Sendable (QuizPlan) async throws(CancellationError) -> CountedSetup)
}

// PracticeModel+Draft.swift: one intent per control, as PlanDraft has them. Each ends with recountDraft().
extension PracticeModel {
    func choose(_ quizType: QuizType)
    func toggle(_ tense: Tense)                 // and one each for Voice, Mood and VerbForm
    func toggle(_ group: VerbTypeGroup)
    func choose(_ length: QuizPlan.Length)
}

// PracticeModel+Recount.swift
extension PracticeModel {
    /// Cancels the running recount, and starts one for the draft's plan as it is
    /// now. When it lands, it is shown only if its plan is still the draft's.
    /// Used by: every intent; recountIfOutOfDate().
    func recountDraft()

    /// Recounts only when the count shown is not of the draft's plan, as after a
    /// setting changed what is playable.
    /// Used by: the Practice screen, each time it appears.
    func recountIfOutOfDate()

    /// The count of the draft's plan as it is now: the one shown, if it is the
    /// draft's, or the next one to land.
    /// Used by: Start, which plays its pool, and starts nothing when it is empty.
    func currentCount() async -> CountedSetup
}
```

`recountDraft()`'s body, as a scratch probe of the same shape ran it:

```swift
runningRecount?.cancel()
let plan = draft.plan(playableTypes: playableTypes())
runningRecount = Task {
    guard let landed = try? await recount(plan) else { return }                    // cancelled
    guard landed.plan == draft.plan(playableTypes: playableTypes()) else { return } // the draft moved on
    counted = landed
}
```

The app makes the counter and the model in `AppModel.swift`, a shared file, so that is a `wiring:` commit: `practice =
PracticeModel(draft: .firstOpen(length: …), counter: counter, playableTypes: { … }, recount: counter.recount)`.

Its tests, in the app:

- `AwzanTests/HeldRecount.swift`, the recount a test hands the model:
  ```swift
  /// A recount the test lets through plan by plan, so it chooses which count lands first.
  /// It stands for a walk already under way: it never stops for a cancel, it only notes one.
  /// Used by: PracticeModelRecountTests.
  actor HeldRecount {
      init(counter: SetupCounter)
      /// The model's recount: waits until the test lets this plan through, notes
      /// whether its task was cancelled, then counts it with `counter.count(_:)`.
      /// It never throws.
      nonisolated func recount(_ plan: QuizPlan) async throws(CancellationError) -> CountedSetup
      /// Lets every recount of this plan finish, now or as soon as it starts.
      func letThrough(_ plan: QuizPlan)
      /// How many recounts of this plan had been cancelled when they were let through.
      func cancelledRecounts(of plan: QuizPlan) -> Int
      /// Awaits a recount the model started, for at most `limit`: false if it
      /// had not ended by then.
      /// Used by: every model test that awaits a recount.
      static func ended(_ recount: Task<Void, Never>?, within limit: Duration = .seconds(5)) async -> Bool
  }
  ```
  It counts with `count(_:)`, never `recount(_:)`. It reads `Task.isCancelled` once it is let through, only to note
  it: it never throws, and it always counts. A test's two taps run one after the other on the main actor, so the
  older task is cancelled before it starts. A held recount that stopped for that would throw, the older count would
  never land, and the test would pass with the plan check deleted. In the app a walk that has started runs to its end
  (decision 5), and only the plan check drops its count. What it notes lets the test check the cancel itself: with
  `runningRecount?.cancel()` deleted, the older recount is not cancelled, and the two-tap test fails. A recount
  cancelled before it starts is `SetupCounterCountTests`' to test.

  It keeps a list of waiting recounts for each plan, not one. Tap majhūl, tap it again, tap it a third time: two
  recounts of the + majhūl plan wait at once. With one per plan, the second would replace the first, and the first
  task would never end.

  **A lost recount hangs its test. It doesn't fail it.** `@Test(.timeLimit(…))` doesn't end it either: the limit
  cancels the test, and neither a waiting continuation nor a `Task`'s `value` answers a cancel. The app's tests run on
  the agents' simulator, and `agent-app-test.sh` has no time bound, so one hang holds the simulator from every other
  agent. So the model's tests never await `runningRecount?.value` directly. They await each recount through
  `HeldRecount.ended(_:within:)`, which starts two tasks, one awaiting the recount and one sleeping for the limit, and
  answers with whichever finishes first. With one continuation per plan, the three-tap test then fails in about five
  seconds. The guard has its own test, because a timer that answered true would let a lost recount pass every test.
  Only that test waits for the sleep, for 100 ms.
- `PracticeModelRecountTests`, each test `@MainActor` and `async`:
  - the first count is there before any tap: the first-open plan, `.words(1400)`;
  - after a tap, the old count is shown until the new one lands;
  - two taps, the newer let through first, then the older: the newer is shown, and the older is dropped. The older
    recount was cancelled, and the newer was not. This is the test that pins the plan check and the cancel: with
    `guard landed.plan == …` deleted, or with `runningRecount?.cancel()` deleted, it must fail;
  - a tap and a tap back: the first plan's count is shown, whichever lands first;
  - a tap, a tap back and a tap again: both recounts of the one plan end, and its count is shown. With one
    continuation per plan, it must fail, not hang;
  - a tap whose recount is never let through: `ended(runningRecount, within: .milliseconds(100))` is false. Let it
    through, and `ended(runningRecount)` is true and its count is shown. With the guard's timer answering true, it
    must fail;
  - a length tap recounts, and the count's plan has the new length;
  - a setting holds a picked type back: `recountIfOutOfDate()` recounts, and once that count lands a second call
    starts nothing;
  - `currentCount()` while a recount runs waits for it.
- `PracticeModelTests`: each intent changes the draft as `PlanDraft` does, then recounts.

**S5.4–5.5 · the sections, reading the count.**

```swift
// SarfQuiz/Models/PlanDraft+Applies.swift
extension PlanDraft {
    /// Whether the Voice chips can apply: a tense other than the amr is ticked.
    /// Used by: Practice's chart scope.
    public var voiceApplies: Bool
    /// Whether the Iʿrāb chips can apply: the muḍāriʿ is ticked. The moods are kept either way.
    /// Used by: Practice's chart scope.
    public var moodApplies: Bool
    /// Whether the chart axes apply: every quiz type but Derived nouns, which have no chart.
    /// Used by: the Practice screen, which shows the chart scope or not.
    public var chartAxesApply: Bool
}
```

Port the JS: with no tense ticked, `hasVoiced` is false too (`practice-classic.js:68`). The spec names only the
amr-only case (`03-practice.md:116`).

The setup bar section takes the `CountedSetup` the model shows, the length and Start. It reads `questionCount`,
`relevance.liveCategories`, `relevance.retired` and `isEmpty`, and never the pool. When `isEmpty`, it passes
`.nothing("Nothing — widen the selection")`; otherwise `.liveKinds` with the glossary's labels. A
`RetirementReason.noWordFitsEveryRow` can't reach Practice, which drops no row; S5.4–5.5 says what its switch does with
it. Its tests make a real count with `SetupCounter.count(_:)`, which exists by then.

**Which files each unit owns.** No file is in two rows. `CountedSetup.swift` and `SetupCounter.swift` stay as they
are.

| unit | its own files | shared files, in a `wiring:` commit |
|---|---|---|
| S5.2–5.3 | SarfQuiz: `Recount/SetupCounter+Count.swift`, `Tests/SarfQuizTests/SetupCounterCountTests.swift`. App: `Features/Practice/PracticeModel.swift`, `PracticeModel+Draft.swift`, `PracticeModel+Recount.swift`; `AwzanTests/HeldRecount.swift`, `PracticeModelTests.swift`, `PracticeModelRecountTests.swift` | `AppModel.swift`: makes the counter and the model, as it makes `tables` |
| S5.4–5.5 | SarfQuiz: `Models/PlanDraft+Applies.swift`, `Tests/SarfQuizTests/PlanDraftAppliesTests.swift`. App: one `Practice…Section.swift` each for the quiz-type cards, the verb types, the forms, the chart scope and the setup bar; `PracticeWording.swift`; their tests | none |
| S5.6 | `PracticeScreen.swift`: lays out the sections, calls `recountIfOutOfDate()` when it appears, and on Start calls `currentCount()`, then opens the quiz | `RootView.swift` |

**Which Swift concurrency feature each part uses.**

| part | feature | in plain words |
|---|---|---|
| the Practice model | `@MainActor` | its draft, its count and every tap live on the main thread, where SwiftUI reads them |
| | `@Observable` | setting `counted` redraws the setup bar |
| each recount | `Task { … }`, an unstructured task | started by a change. It starts on the main actor, because it is made there |
| | its handle, a `Task<Void, Never>`, kept in `runningRecount` | what the next change cancels, and what a test awaits |
| replacing a recount | `runningRecount?.cancel()` | marks the older task cancelled. It stops nothing by itself: code has to look |
| the walk | `@concurrent` on `recount(_:)` | runs on Swift's pool of background threads, whatever actor calls it. Swift 6 mode already runs a nonisolated `async` function there. `@concurrent`, from Swift 6.2, says so in the signature. The setting that would change it is per module: `recount` is SarfQuiz's, so only `NonisolatedNonsendingByDefault` in SarfQuiz's `Package.swift` could move such a function onto the caller's actor, and `@concurrent` keeps it off. The app's *approachable concurrency* would change only the app's own parts, the model's `recount` function type and `HeldRecount.recount`, and the walk still leaves the main actor (scratch-tested) |
| | `Task.isCancelled`, read once before the walk | a recount replaced before it began walks nothing |
| | `throws(CancellationError)`, a typed throw | being cancelled is the only way a recount fails |
| crossing over | `Sendable` | the plan goes out and the `CountedSetup` comes back. The compiler checks that both are safe to hand across. `WordPool`, `Relevance`, `QuestionCount`, `QuizPlan`, `LexiconService` and `ConjugationService` already are |
| landing | the `await` resumes on the main actor | the task comes back to the main thread to compare plans and set the count. Every change also runs there, so no lock is needed |
| the model's tests | Swift Testing `async` tests on `@MainActor`; an `actor` holding a list of `CheckedContinuation`s for each plan | a held recount waits until the test resumes it, so the test picks the order counts land in. Then it notes whether its task was cancelled, and counts at once, as a walk already under way would |
| | `runningRecount?.value`, awaited through `HeldRecount.ended(_:within:)` | waits until the last recount has landed, or been dropped, for at most five seconds. If it has already ended, it returns at once. A time limit can't end a hung `value`. Two tasks can: one awaits it, one sleeps with `Task.sleep`, and the first to finish answers through an `AsyncStream` |

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built. Nothing here is saved, so each is a
rename or a reshape, never a migration. But S5.2–5.3, S5.4–5.5 and S5.6 are all written against them.

### 1 · A recount takes a plan

- **JS.** The screen walks `wordPool(draftPlan(), [...playable])` on every draw (`practice-classic.js:133`). Start
  calls `draftPlan()` again (`practice.js:30`).
- **Spec.** `draft.plan()` is the single call that builds a plan (`03-practice.md:143`). The S5.1 card says the count
  should read it, as Start does.
- **Built.** `counter.recount(draft.plan(playableTypes: playable))`. On first open that plan is `identify · madi
  mudari · malum · raf · I II X · salim · 10`, and it is counted with its length.
- **Alternatives.**
  - (a) The draft and the playable types, with the counter calling `draft.plan` itself. The counter then knows about
    drafts, and the count and Start make the plan in two places.
  - (b) A plan. **Built.**
  - (c) A smaller key with no length, since the length doesn't move the pool (`03-practice.md:75`). Decision 10 says
    why not.

### 2 · A recount returns the counted setup, its pool included

- **JS.** The screen keeps nothing. It prints `relevance(pool)` and `possibleQuestions(pool)` and drops the pool
  (`practice-classic.js:134`, `:156`). Start walks the same plan again (`practice.js:31`).
- **Spec.** Silent on the shape. The bar's count, ticks and reasons move together (`03-practice.md:71`).
- **Built.** `CountedSetup(pool:relevance:questionCount:)`, with `plan` and `isEmpty` read off it. On first open: a pool
  of 50 verbs and 1,400 cells; `.parseCard(live: form tense doer, retired: mood voice)`; `.words(1400)`. Start plays
  `counted.pool`.
- **Why the pool.** Start plays the words the bar counted, without walking again. The widest pool walks in 83 ms in a
  release build on the Mac, and 270 ms in a debug one. Start would wait that long a second time.
- **What it costs.** `WordPool` holds a service, so a count can't be `Equatable`. Tests compare its plan, its
  relevance and its count.
- **Alternatives.**
  - (a) The plan, the relevance and the count, with no pool. `CountedSetup` is then `Hashable`, and Start walks again,
    as the JS does.
  - (b) Those, and the pool. **Built.**
  - (c) Only the pool, with relevance and the count worked out each time they are read. That is cheap, but it is work
    the recount already did off the main actor, done again on it each time the bar draws.
- **Not in it: which chips can't apply.** Decision 3.

### 3 · Which chips can't apply: the draft's, at once

- **JS.** Read off the draft as the screen draws. Voice is disabled unless a tense other than the amr is ticked
  (`practice-classic.js:68`, `:74`); Iʿrāb, unless the muḍāriʿ is (`:77`, `:84`); Derived nouns hides the chart rows
  (`:56`). The pool disables nothing.
- **Spec.** The same three rules (`03-practice.md:113`, `:116`, `:133` c). "No per-verb-type disabling — the live
  count is what tells you a combination is thin" (`:133` b). A disabled chip means "exists but cannot apply"
  (`:127`).
- **Built.** No chip's state is in the recount. They are facts of the draft, read in the frame of the tap: S5.4–5.5's
  `voiceApplies`, `moodApplies` and `chartAxesApply` (section e).
  - Untick the māḍī and the muḍāriʿ, leaving the amr. Voice disables in that frame, before any count lands.
- **Why.** A chip state that waited for a count would stay tappable for up to 150 ms after it stopped applying.
- **Alternatives.**
  - (a) In the count, beside the ticks. It lags the tap, and a count would carry facts that need no walk.
  - (b) On the draft, at once. **Built.**
  - (c) Also disable a chip the pool has no words for, such as Form VII for a verb type that has none. The spec rules it
    out.

### 4 · Where it lives, and what it runs on

- **JS.** One thread. The walk is inline in the screen's draw (`practice-classic.js:133`).
- **Spec and plan.** "Run it off the main actor" (`03-practice.md:170`). "The live recount (in its own file; it only
  calls the pool)" (`MAX_UTILISATION_PLAN.md:334`). SarfCore stays `nonisolated` and `Sendable` "so the pool recount
  can leave the main actor" (`IOS_PORT_PLAN.md:159`).
- **Built.** `SetupCounter`, in `SarfQuiz/Recount/SetupCounter.swift`: a `Sendable` struct holding the lexicon and the
  service. It calls `WordPool`, `Relevance` and `QuestionCount`, and nothing else. `recount(_:)` is `@concurrent`, so
  the walk runs on Swift's pool of background threads, never on the main actor. The model is `@MainActor`: it holds
  the task and decides what to show.
  - Scratch-tested in a package with the same Swift 6 settings: from a `@MainActor` task, the `@concurrent` count ran
    with `Thread.isMainThread` false. The first count, made in the model's `init`, ran on the main thread.
- **Alternatives.**
  - (a) In the app, beside the model. Its tests then run only on the simulator, about 80 s a run, and a checker's ten
    breaks take a quarter of an hour.
  - (b) In SarfQuiz, tied to no actor. **Built.** Its tests run headless, in seconds.
  - (c) An `actor` that owns the walk. Recounts would then run one at a time, and a newer one would wait behind the
    older one it replaces.
  - (d) `Task.detached { … }` in the model, with no counter. It leaves the main actor too, but the walk is then written
    in the app, and cancelling the model's task doesn't reach a detached one.

### 5 · A newer change cancels the older recount, and a walk runs to its end

- **JS.** Nothing to cancel. Each draw finishes before the next tap is read.
- **Plan.** "Cancellable" (`IOS_PORT_PLAN.md:279`). The pool skeleton left this here, to be decided from S3.1's
  measurement (its decision 6).
- **The numbers.** The widest pool (9 verb types, every form, all nine charts, 54,566 cells) walks in 83–148 ms in a
  release build on the agents' simulator, and 242–383 ms in a debug one (S3.1's card, on its branch). Measured again
  on the Mac for this page, five walks each with S3.1's walk:

  | plan | cells | release | debug |
  |---|---:|---:|---:|
  | first open | 1,400 | 2.8–2.9 ms | 6.9–7.2 ms |
  | sound verbs, I II X, every chart | 5,396 | 10.6–10.8 ms | 25.3–25.7 ms |
  | the widest | 54,566 | 82.3–83.4 ms | 268.5–282.4 ms |

- **Built.** Each change calls `runningRecount?.cancel()` and starts a new task. The count looks at cancellation once,
  before its walk, so a recount replaced before it began walks nothing. A walk that has started runs to the end, and
  its count is dropped by decision 6. That is a named `ACCEPTED TRADE-OFF` on `SetupCounter`.
  - Five quick taps on the widest pool: at most five walks of about 100 ms, side by side on the background threads.
    Only the last is shown.
- **Alternatives.**
  - (a) A walk that can stop part way: an `async` pool build that looks for cancellation between verbs (the pool
    skeleton's decision 6 b). A replaced walk would stop within one verb. It changes S3.1's walk, and every caller of
    that build must `try await`. Worth it only if a phone shows the count lagging.
  - (b) A short wait before each walk, say 100 ms (`try await Task.sleep`, which throws when cancelled). Quick taps
    walk once, but every count lands 100 ms later, even after a single tap.
  - (c) Cancel, look once, run to the end. **Built.**

### 6 · How the model knows a count is stale: its plan

- **JS.** A count is never stale. The nearest thing: the wizard keeps its sample question against the plan that made
  it (`practice-summary.js:47–48`).
- **Spec.** Silent.
- **Built.** A count that lands is shown only if `landed.plan == draft.plan(playableTypes: playableTypes())`. The
  comparison and every change both run on the main actor, so no tap can come between them.
  - Tap majhūl, then tap it again before the count lands. The first recount was of the + majhūl plan. It lands, is not
    the draft's plan, and is dropped. The second, of the first-open plan, lands and is shown: 1,400 words.
  - The order they land in doesn't matter. A plan always gives the same count.
- **Alternatives.**
  - (a) `Task.isCancelled`, read after the `await`. Also right, because the cancel and the check both run on the main
    actor. But it drops a count that is right again after a tap and a tap back, and a settings change cancels nothing.
  - (b) A number on the model that goes up with each change, handed to each recount. A second fact for what the plan
    already says.
  - (c) The plan, on the count. **Built.** The fact sits on the object that has it, and it also catches a settings
    change (decision 12).

### 7 · What the bar shows while a recount runs, and before the first

- **JS.** The count of the draw just made. There is never an older one.
- **Spec.** "The bar must show the previous count until the new one lands rather than blocking scrolling"
  (`platform.md:63`). The spec has no "counting" state.
- **Built.** The last count that landed, as it is: no spinner, no dimming. There is always one. The model makes the
  first count at once, in its `init`, on the main thread, at launch, beside the lexicon's load. The first-open plan
  walks in about 3 ms (7 ms in a debug build). So `counted` is never absent, and the bar has no empty state to draw.
  - Tap majhūl on the widest pool: the bar keeps its old number for about 100 ms, then shows the new one.
- **Alternatives.**
  - (a) Dim the count while it is not the draft's; the model can tell (decision 6). Most plans count in a few
    milliseconds, so the dim would flicker on each tap.
  - (b) A spinner in place of the number. The same flicker, and the line changes width.
  - (c) The last count, as it is. **Built.**
  - **Before the first count:** (d) `counted: CountedSetup?`, nil until the first lands. The design's `SetupBar` has
    no state for "no count yet". S5.4–5.5 would need a new one, or `""` as the count, which the checklist forbids.

### 8 · Start while a recount runs

- **JS.** No race. Start walks again and alerts "No questions possible for this selection" on an empty pool
  (`practice.js:30–54`). Start is disabled while the count is zero (`practice-classic.js:163`).
- **Spec.** Start is disabled whenever the count is zero, so the alert can't be reached (`03-practice.md:147`).
  Disabled, it keeps its size (`:76`).
- **Built.** Start looks as the count shown says. A tap calls `currentCount()`: the count shown if it is the draft's,
  else the running one once it lands. If that is empty, nothing starts, and the bar now shows it empty. Otherwise its
  pool is played.
  - Untick every tense and tap Start within 100 ms. The bar still says ≈ 1,400 words. Start waits for the new count,
    `.words(0)`, and starts nothing. The bar now says "Nothing — widen the selection", and Start is disabled.
- **Alternatives.**
  - (a) Disable Start while a recount runs. It would flicker on every tap.
  - (b) Play the count shown, even when it is not the draft's. The quiz would run a plan the student had just
    changed.
  - (c) Wait for the draft's count. **Built.**

### 9 · How tests drive it

- **JS.** Nothing tests the screen's count but smoke's structural checks.
- **Plan.** Tests run headless where the code allows (`CHECKLIST.md` 24), and every deliberate break fails a test
  (gate 2).
- **Built.**
  - The counter, in SarfQuiz: plain tests. A plan always gives the same count, so S5.2–5.3 checks `count` against
    `plan-pools.json`, and `recount` against `count`.
  - The model, in the app: it takes its recount as a function, as `TablesModel` takes `playableTypes`. The app hands
    it the counter's `recount`. A test hands it a `HeldRecount`: an `actor` that holds each recount on a
    `CheckedContinuation` until the test lets its plan through, notes whether it was cancelled, then counts with
    `count(_:)`. The test taps, lets the newer count through first, then the older, and awaits each recount through
    `HeldRecount.ended(_:within:)`, which gives up after five seconds.
  - A held recount stands for a walk already under way. It never stops for a cancel, so the older count does land
    late, and only the plan check (decision 6) drops it. It notes the cancel, so the test also checks that the newer
    change cancelled the older recount (decision 5).
  - Scratch-tested with a model of the same shape: two changes, the newer let through first. The newer was shown, and
    the older, landing after it, was dropped. With the plan check deleted, the same test failed: the older count was
    shown. With a held recount that called `recount(_:)` instead, the test passed with the check deleted, because the
    older task was cancelled before it started. A tap, a tap back and a tap again held two recounts of one plan, and
    both ended.
  - Then with the held recount noting cancels, and `HeldRecount.ended(_:within:)`. With the cancel deleted from the
    model, the two-tap test failed: the older recount was not cancelled. With the plan check deleted, it still failed.
    With one continuation per plan, the three-tap test failed after five seconds, where before it hung.
  - Then with the guard's own test: a recount never let through had not ended after 100 ms, and had once let
    through. With the guard's timer answering true, that test failed. The three-tap test did not, even with one
    continuation per plan as well.
- **Alternatives.**
  - (a) Real recounts only, awaiting the task after each tap. The last count is checked, but never an older count
    landing late.
  - (b) A protocol, `SetupCounting`, for the counter and a test's stand-in. One more type, for a seam a function type
    already gives.
  - (c) A function value, held by an actor in tests. **Built.**
  - (d) Sleeps in the tests. Slow, and they fail on a busy machine.

### 10 · Every change recounts, the length too

- **JS.** The length row redraws like every chip, and the redraw walks again (`practice-classic.js:130`, `:133`).
- **Spec.** "The length … changes nothing about the pool" (`03-practice.md:75`).
- **Built.** A length tap recounts. The count comes back the same, and its plan has the new length. Start plays
  `counted.pool`, and *Same setup again* stores the pool's plan, so that plan must have the length the student picked.
  - First open, then tap 20: `counted.plan.length` becomes `.fixed(20)`, and the count stays `.words(1400)`.
- **Alternatives.**
  - (a) No recount on a length tap. The counted pool's plan then keeps the old length, and Start would play it.
  - (b) Start takes the draft's plan and the counted pool separately. A session's plan and its pool's plan could then
    differ.
  - (c) Recount. **Built.** The cost is one walk the student never sees.

### 11 · A setup that gives no question: read off the count

- **JS.** Start is disabled when `possibleQuestions` is 0 (`practice-classic.js:163`). Write the word and Match the
  meaning are always live, so Write the word with no tense ticked prints "✓ Write the word" above "No questions
  possible — widen the selection above" (`:137`, `:160`).
- **Spec.** "An empty axis admits nothing — count 0, *Nothing — widen the selection*, Start disabled, consistently for
  every axis" (`03-practice.md:133` a).
- **Built.** `isEmpty` is true when the count is zero, whatever is live. The bar then says "Nothing — widen the
  selection" in place of the ticks, and Start is disabled.
  - Write the word, no tense ticked: `.questionKinds(live: [produce])` and `.questions(0)`. Empty.
- **Alternatives.**
  - (a) Empty when nothing is live. The setup above would then show a tick and an enabled Start, with no word to write.
  - (b) As the JS: the tick, and a zero count. The design's `SetupBar` enables Start from its asks line alone
    (`SetupBarAsks.canStart`), so S5.4–5.5 would pass `.nothing` anyway.
  - (c) Empty when the count is zero. **Built.**
- **This changes an answer D6 settled. It is under *Needs the owner* on the card.** The pool skeleton's question 21,
  "Is nothing live?", is answered by `liveCategories.isEmpty`, and that is what fed the "Nothing — widen the
  selection" line there (`practice-classic.js:136–138`). Here the line follows `isEmpty` instead. The two agree
  whenever nothing is live, because the count is then zero. They differ only for a setup with a live kind and no word:
  Write the word with no tense ticked. The JS prints "✓ Write the word" and a zero count there. This page prints
  "Nothing — widen the selection", with no tick. `liveCategories.isEmpty` itself is unchanged; only which fact the
  line reads is. Until you decide, S5.4–5.5 builds (c), because the spec disables Start at zero (`03-practice.md:147`)
  and the design's `SetupBar` would enable it from a ticked line.

### 12 · A setting that changes what is playable

- **JS.** `playableTypes()` is a function, read on every draw, "because a dev lever can flip between renders"
  (`state.js:66–67`).
- **Spec.** Silent for Practice. Tables' model takes the playable types as a function for the same reason
  (`TablesModel.playableTypes`).
- **Built.** The Practice model takes them as a function too. A setting that holds a picked type back changes the
  draft's plan with no tap, so the count shown is no longer the draft's. The screen calls `recountIfOutOfDate()` each
  time it appears, and that recounts only then.
  - Release mahmūz in More, pick it in Practice, hold it back again in More, and go back to Practice. The count shown
    still has mahmūz in it. On appearing, the screen recounts without it.
- **Alternatives.**
  - (a) The app model recounts Practice whenever a content setting changes. Then `AppModel` knows what Practice
    shows.
  - (b) The screen recounts each time it appears, whether or not anything changed. One walk per visit to the tab.
  - (c) Recount on appearing, only when the count shown isn't the draft's. **Built.**

### Other decisions

### 13 · The names

- **JS.** Nothing names the count as a whole, because nothing keeps it. The screen calls `relevance(pool)` for
  `{ live, dead }` and `possibleQuestions(pool)` for `possible`, printed with a `unit` (`practice-classic.js:134`,
  `:156–157`). The wizard keeps the last as `lastCount` and `lastLive` (`practice-wizard.js:156–157`).
  - First open: `possible` is `1400`, `unit` is `'words'`, `live` is the form, tense and doer rules.
- **Spec.** Names the bar's parts, not a type: "This setup asks" with `≈ 1,400 words` beside it, the ticks, and the
  reasons (`03-practice.md:58–61`); "the live count" (`:133`).
- **Built.** `CountedSetup`: one count of a setup. `SetupCounter`, with `count(_:)` for the first count, made at once,
  and `recount(_:)` for every later one, off the main actor. `questionCount`, after its type. On the model:
  `counted`, `runningRecount`, `recount`.
  - First open: `practice.counted.questionCount` is `.words(1400)`, and `practice.counted.relevance.liveCategories`
    is `[.form, .tense, .doer]`.
- **Instead.** `RecountResult`, which names the act and not the thing. One `count` with an `async` twin of the same
  name: Swift would pick one by context, and a reader couldn't see which.

### 14 · The memberwise init is internal

- **JS.** There is no constructor. The count is two plain values, made where they are printed
  (`practice-classic.js:134`, `:156`), so nothing can pair one pool's count with another pool's ticks.
- **Spec.** Silent.
- **Built.** As `WordPool`'s is. The counter makes counts, and SarfQuiz's tests make one by hand. The app's tests make
  one with the real counter, since S5.4–5.5 starts after S5.2–5.3.
  - In SarfQuiz's tests: `CountedSetup(pool:relevance:questionCount:)`, typed out. In the app's tests:
    `counter.count(plan)`.
- **Instead.** Public. A preview could then pair one pool with another pool's relevance: the first-open pool, say,
  with the derived-noun kinds ticked.

### 15 · The first count runs on the main thread

- **JS.** The first draw walks the pool inline, as every draw does, on the page's one thread
  (`practice-classic.js:133`).
  - First open: the screen draws once, with `≈ 1,400 words`, and there is never a frame without a count.
- **Spec.** "The walk must run **off the main actor**" (`platform.md:63`). This decision departs from that line, for
  the first count only. The draft lasts for the app session (`03-practice.md:138`, `platform.md:56`).
- **Built.** Once, in the model's `init`, at launch: about 3 ms on the Mac in a release build, 7 ms in a debug one,
  for the first-open plan. Because the draft lasts while the app is open, it is never counted at once again.
  - Launch, then open Practice: the bar already says `≈ 1,400 words`. Every tap after that counts off the main actor.
- **Instead.** Decision 7 (d): the first count off the main actor too, as the spec's line says, and a bar with no
  count for its first frames.

---

## Not in this skeleton, and whose it is

- **The Practice model, the sections and their wording** are S5.2–5.3's and S5.4–5.5's. Section e gives their
  signatures and files.
- **Start opening the quiz** is S5.6's and the quiz cover skeleton's. Start gets its pool from `currentCount()`.
- **The count on a real phone** is not measured. The first Practice build should time a tap on the widest pool. If the
  count lags, a fix unit adds the walk that stops part way (decision 5 a).
- **Whether Voice disables with no tense ticked.** The JS disables it (`practice-classic.js:68`). The spec names only
  the amr-only case (`03-practice.md:116`). S5.4–5.5 ports the JS, and you decide.
- **The doer's label** is the glossary's (the pool skeleton's decision 4).
- **The Home drills' "any words?"** is S4.9's. A drill's pool is made once, not live.
- **The wizard's delta line and sample question** were dropped by the spec (`03-practice.md:17`, `:74`).
