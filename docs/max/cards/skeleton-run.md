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
  The cost of the default: تَنْصُرُ as she and later as you (m) is the same card twice, in 0.64% of endless parse
  cards, and in 0.10–0.33% of five-word drills, where the JS drill never repeats a word. Alternative (c) keys a card
  that shows a word on that word, and keeps the drills' rule. Say which.
- **Decision 3: a Home drill is a plan, drawn by the same stream as Practice.** So Same setup again is one call
  whatever came before; a second round saves `replay` (ledger D6), which doesn't say which drill. The drill gives up
  its own "no spelling twice" loop (`drills.js:95–108`), which decision 6's numbers price.
- **Decision 7: when a row is dropped.** Where the JS gives up: 250 failures in a row, all of them "no word fits every
  live row". No new number. Today's pools never reach it.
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
| `Tests/…/QuizRunTests`, `QuestionSourceTests`, `QuestionStreamTests`, `RecentQuestionTests`, `QuizScoreTests`, `SessionRecorderTests` | every stored field by name; what is read off them; the two numbers; what is `Sendable` | |
| `Tests/…/QuizRunSamples` | the plan, pool, clock, random source, logging recorder and answers they share | |
| `ios/Packages/SarfQuiz/Package.swift` | *wiring:* `.macOS(.v14)` | `swift test` |

## Read these first

1. **The page, section f**: ten decisions, then ten shorter ones, each with the JS, the spec and an example.
2. **`QuizRun`**: the ten fields and the eight things read off them. The doc comment's example is one moment of a
   first-open session.
3. **`QuestionSource`**: why the case, not the plan, says a run is endless (Drill these again after an endless run).
4. **`RecentQuestion`**: the repeat key, its `ACCEPTED TRADE-OFF`, and decision 6.
5. **`SessionRecorder`**: the three calls S7.2 hooks into, and why none throws.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `QuizRun` is `@MainActor @Observable` in SarfQuiz; SarfQuiz's package names macOS 14 | in the app; a plain struct observed through the Quiz model; `@available` on the class | yes — S4.6–4.7, S4.10, S6.1 | `QuizRun`, decision 1, the wiring |
| Dispatch is `QuestionDispatch.question(from:asking:using:)`, relevance handed in, a `switch` over the category | work out relevance itself, as the JS; a table of builders | yes — S4.6 | page §e, decision 2 |
| Two starts, a pool handed in: drawing (with a kind) and asking (always `drillTheMisses`); a Home drill is a plan drawn by the stream | each starter draws, as the JS; the run walks the pool | yes — S4.7, S4.9, S5.3, S6.1 | page §e, decision 3 |
| The source is one of three cases, and its case says whether the run is endless | stream fields on the run; endless read off the plan | yes — S4.7, S4.10 | `QuestionSource`, decision 4 |
| A set length is drawn at the start; endless draws the next in `check()`; `hasNext` only reads | draw each when reached; draw at `advance()` | yes — S4.7, S4.10 | decision 5 |
| A repeat is the same kind about the same cell | the JS key (ends *Write the word* at 14); the word a card shows | yes — S4.7 | `RecentQuestion`, decision 6 |
| A row is dropped where the JS gives up, the first in card order whose requirement left out lets a word through; a set length draws again without it | at the first failed draw; after 3 | yes — S4.7, S4.10 | `QuestionStream`, decision 7 |
| `SessionRecorder`: three `@MainActor` calls that don't throw | closures; throwing calls; the run holds the history service | yes — S4.7, S7.2 | `SessionRecorder`, decision 8 |
| The stream keeps the random source as `any RandomSource`; a given run has none | a generic `QuizRun<Random>`; `inout` on each intent | yes — S4.7 | `QuestionStream.random`, decision 9 |
| The walk is off the main thread before a run; the run draws on the main actor | draw ahead on a background task; an actor | yes — S4.7, S5.3 | decision 10 |
| Decisions 11–20 on the page: picks as one `Submission` on the run, a clock handed once, the pool kept and the plan read off it, the score in words, `end()` once, every miss in order, 30 and 250 as data, `nil` from an empty start, no `startedAt`, a public `NoHistoryRecorder` | as each row says | yes — S4.7, S4.10, S6.1 | page §f |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **203 tests in 36 suites pass** (176 in 30 at the
  base; 27 new). No warnings. The one known issue is the base's `FixtureTests`.
- Each commit's tree alone, exported to scratch: `7fafe23` 178 · `d0039a3` 193 · `27a6627` **does not build** on the
  Mac ("'Observable()' is only available in macOS 14.0 or newer"): the run needs the `wiring:` commit after it, as
  the brief orders them · `eafc6d2` 203. `7f5a418` and `fa11c34` are the page only.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **362 tests in 75 suites pass**, with the base's one
  known issue. SarfCore is untouched.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **437 tests in 63 suites pass**,
  `TEST SUCCEEDED`, at `fa11c34`. So the app builds with SarfQuiz's new platform line, and the observed run
  compiles for iOS. The one warning that is not the App Intents tool's is the known one in
  `ChartPickersSection.swift:43`, not this unit's.
- JS untouched (`git diff 7266046..HEAD -- web-prototype ios/Packages/SarfCore ios/Awzan` is empty). Run anyway:
  `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**.
- `ios/tools/unit-files.sh <worktree> 7266046`: 15 files in the unit's own commits, every one new, in `Run/`, the
  package's test folder or `docs/max/skeletons/`; `Package.swift` in the `wiring:` commit; and this card.
- The page's numbers, from scratch runs of the JS in `$TMPDIR/sprint-skeleton-run/`: `stream.mjs` (an endless
  *Write the word* session ends after 14; parse, meaning and derived go past 500), `repeats.mjs` (a spelling twice
  in a drill: 0.23% · 0.33% · 0.10% of 4,000 each through the stream, 0% through `buildDrill`; 128 of 20,000 endless
  first-open cards repeat a word from the 29 before), `timing.mjs` (widest pool: 142–164 ms a walk; a parse card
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
did not read. The JS numbers are Node on this Mac.

## Checker found

*Written by the checker.*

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
- **FUTURE FIX, seeded source in the run tests** (`QuizRunSamples.swift`): use `SeededRandomSource` once S3.1 adds it.
