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
- **Decision 11 changes an answer D6 settled.** The pool skeleton's question 21 drives "Nothing — widen the
  selection" from `liveCategories.isEmpty`. This page drives it from `CountedSetup.isEmpty`, which is also true when
  something is live and the count is zero. They differ only for Write the word with no tense ticked: the JS prints
  "✓ Write the word" over a zero count, and this page prints "Nothing — widen the selection". The page tells S5.4–5.5
  to build `isEmpty` until you decide, because the spec disables Start at zero (`03-practice.md:147`) and the design's
  `SetupBar` would enable Start from a ticked line.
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
| `SarfQuiz/Tests/SarfQuizTests/CountedSetupTests.swift` | 11 tests: every field by name, and a count of questions keeps its unit; the plan read off the pool, in every field and with the length picked; empty or not, in both units, not empty at one question or one word, and empty with words that ask nothing; crossing to another task | gates 1, 2 |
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
| The model takes its recount as a function; tests hand it a `HeldRecount` actor that holds every recount of a plan until the test lets it through, notes whether it was cancelled, then counts with `count(_:)` and never stops for a cancel. So only the plan check drops a late count, and the test still sees the cancel | real recounts only; a protocol; sleeps; a held recount that calls `recount(_:)`; one that never reads `Task.isCancelled` | yes — S5.2–5.3 | page decision 9, section e |
| The model's tests await a recount through `HeldRecount.ended(_:within:)`, which gives up after five seconds, so a lost continuation fails the test instead of hanging it. The guard has its own test: a recount never let through has not ended after 100 ms | await `runningRecount?.value` directly; `@Test(.timeLimit)`, which can't end the hang; a guard with no test of its own | yes — S5.2–5.3 | page section e |
| Every change recounts, the length too, so the counted pool's plan has the length Start runs | skip the walk on a length tap | yes — S5.2–5.3 | page decision 10 |
| `isEmpty` is read off the count, not the live kinds, and the bar's "Nothing" line follows it, not the pool skeleton's `liveCategories.isEmpty` | empty when nothing is live, as the pool skeleton's question 21; the JS's tick over a zero count | yes — S5.4–5.5, S5.6 | `CountedSetup.isEmpty`, decision 11 |
| A setting that changes what is playable is caught on the screen's appearing, by `recountIfOutOfDate()` | `AppModel` recounts Practice; recount on every appearing | yes — S5.2–5.3, S5.6 | page decision 12 |
| The names `CountedSetup`, `SetupCounter`, `count`, `recount`, `counted`, `runningRecount` | `RecountResult`; one `count` with an `async` twin | yes | page decision 13 |
| `CountedSetup`'s memberwise init is internal | public | yes — the app's tests use the real counter | `CountedSetup.init`, decision 14 |
| `runningRecount` is the last recount started, kept after it ends; nil only before the first change | cleared when it ends, while it is still the latest | yes — S5.2–5.3 | page section e |

## Proof

- **SarfQuiz:** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **211 tests in 34 suites passed** (197
  in 32 at the base; 14 new in 2), with the base's one known issue (`FixtureTests`). No warnings. After fix round 3;
  it was 210 after round 2, 208 after round 1, and 206 before it.
- **Each commit alone**, its tree exported to scratch: `9321bd5` 203 tests in 33 suites; `d79c32a` 206 in 34;
  `830d759` 207 in 34; `2c8e4c4` 208 in 34; `2ebdf18` 209 in 34; `95bb026` 210 in 34; `5cfe079` 210 in 34;
  `f85bb10` 210 in 34; `d6376ef` 211 in 34, the full run above. `16c7282`, `9307aba`, `08dd29b`, `ac7bfe8`,
  `bfe63cd` and `2cfefd1` are the page only.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue. Untouched.
- **App:** `ios/tools/agent-app-test.sh`: **437 tests in 63 suites passed**, `** TEST SUCCEEDED **`, re-run after
  fix round 3 with no `warning:` lines, and again at `2cfefd1`. Unchanged, because the app doesn't use these types
  yet. Logs: `$TMPDIR/sprint-skeleton-recount/round3/app-test.log` and `round3-retry/app-test.log`.
- **JS untouched.** Run anyway: `smoke.mjs` 502 passed, 0 failed; `export-content.mjs --check` up to date. No engine or
  JS change, so no parity snapshot.
- **Files:** `unit-files.sh <worktree> d7e102e` lists the page, the two types and their two test files, then this card.
  No `wiring:` commit.
- **The concurrency, scratch-tested** in `$TMPDIR/sprint-skeleton-recount/probe-round1/`: a package with the same
  Swift 6 settings, holding a counter and a `@MainActor @Observable` model of the page's shape. The model and the
  tests are built with `NonisolatedNonsendingByDefault` on, as the app would be under approachable concurrency; the
  counter is built without it, as SarfQuiz is. Six tests pass:
  - the `@concurrent` recount, stored in the model's function type, runs off the main thread, and the first count on
    it;
  - a plain `async` function runs off the main actor when its own module lacks the setting, and on the caller's
    actor when its module has it; `@concurrent` leaves the main actor either way;
  - a recount cancelled before it starts throws `CancellationError`;
  - with the page's held recount, which counts with `count(_:)`: the newer count, let through first, is shown, and
    the older, landing after it, is dropped. **With the plan check deleted, that test fails** (the older is shown);
  - with the first probe's held recount, which calls `recount(_:)`, the same test passes with the check deleted, as
    the checker found. That is why the page's held recount never stops for a cancel;
  - a tap, a tap back and a tap again hold two recounts of one plan, and both end.
  The first probe is kept in `$TMPDIR/sprint-skeleton-recount/probe/`.
- **The held recount after fix round 2, scratch-tested** in `$TMPDIR/sprint-skeleton-recount/probe-round2/`, a copy
  of `probe-round1` whose held recount notes `Task.isCancelled` once let through, and whose tests await each recount
  through a static `ended(_:within:)` built on an `AsyncStream`. The same six tests pass, with the one known issue the
  probe builds in. Four breaks, each in a copy (`probe-round2-breaks/`, put back and compared with `diff -r`), run by
  `round2/probe-breaks.py`:

  | break | caught by |
  |---|---|
  | P1: the model's plan check deleted | `olderLandingLateIsDropped(checksPlan: true)`: the older count is shown |
  | P2: the model no longer cancels the older recount | `olderLandingLateIsDropped`, both cases: `cancelledRecounts(of:)` is 0, not 1 |
  | P3: the held recount keeps one continuation per plan | `twoRecountsOfOnePlanBothEnd` fails after 5.3 s, `ended(first)` false. It hung before |
  | P4: the held recount throws when cancelled | `olderLandingLateIsDropped(checksPlan: false)`: "Known issue was not recorded" |
- **The hang guard's own test, after fix round 3, scratch-tested** in `$TMPDIR/sprint-skeleton-recount/probe-round3/`,
  a copy of `probe-round2` with one more test, `aRecountNeverLetThroughHasNotEnded`. A recount never let through
  has not ended within 100 ms, and has once it is let through. Seven tests pass, with the one known issue. Every
  break, each in a copy (`probe-round3-breaks/`, compared with `probe-round3` by `diff -r` after), run by
  `round3/probe-breaks.py`:

  | break | caught by |
  |---|---|
  | P1, P2, P3, P4 again | as above, each by the same test |
  | P5: the guard's timer answers true | `aRecountNeverLetThroughHasNotEnded` |
  | P5 with P3 | `aRecountNeverLetThroughHasNotEnded`. `twoRecountsOfOnePlanBothEnd` passes, as the checker found |
- **The timings**, from S3.1's walk in a scratch copy of its branch (`$TMPDIR/sprint-skeleton-recount/s3-1-copy/`, the
  test `RecountTimingProbe`), five walks each on the Mac: first open 2.8–2.9 ms release, 6.9–7.2 ms debug; sound
  verbs in every chart 10.6–10.8 ms and 25.3–25.7 ms; the widest pool, 54,566 cells, 82.3–83.4 ms and 268.5–282.4 ms.
- **Sixteen breaks of my own.** The first five in a scratch copy (`$TMPDIR/sprint-skeleton-recount/breaks/`), put
  back and checked with `cmp`. The rest in the worktree, after their tests were written, each put back from a copy:
  the checker's B8 and B9 in round 1, with `git status` clean after; N1–N4 and three more of N1's kind in round 2, by
  `round2/breaks/run.py`; N5, N6 and N2 again in round 3, by `round3/breaks/run.py`, each against every SarfQuiz test.
  Both runners check the file with `filecmp`. The checker's gate 2 is separate.

  | break | caught by |
  |---|---|
  | `isEmpty` is `count < 0` | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive`, `aCountOfNoWordsIsEmpty` |
  | `isEmpty` is never true for `.questions` | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
  | `isEmpty` is read off the live kinds | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
  | `plan` loses its length | `itsPlanIsItsPools`, `aCountComesBackFromAnotherTask` |
  | the init stores `.words(0)` | `aCountKeepsWhatItWasMadeWith`, `aCountWithWordsIsNotEmpty`, `aCountComesBackFromAnotherTask` |
  | `isEmpty` is `pool.wordCount == 0` (B8) | `aCountOfWordsThatAsksNothingIsEmpty` |
  | `plan`'s length is always `.fixed(10)` (B9) | `itsPlanKeepsTheLengthPicked`, both cases |
  | `plan`'s quiz type is always `.identify` (N1) | `itsPlanIsItsPoolsInEveryField` |
  | `isEmpty` is `count < 2` (N2) | `aCountOfOneQuestionIsNotEmpty`; after round 3, `aCountOfOneWordIsNotEmpty` too |
  | `plan`'s moods are always `[.raf]` (N3) | `itsPlanIsItsPoolsInEveryField` |
  | `plan`'s tenses are always `[.madi, .mudari]` (N4) | `itsPlanIsItsPoolsInEveryField` |
  | `plan`'s voices, forms or verb types are always the first-open plan's (three breaks) | `itsPlanIsItsPoolsInEveryField`, each |
  | `isEmpty` is `count < 2` for `.words` only (N5) | `aCountOfOneWordIsNotEmpty` |
  | the init stores a `.questions(n)` count as `.words(n)` (N6) | `aCountWithWordsIsNotEmpty` |

**Not checked:** The probe ran on the Mac only, not the iOS simulator. I compiled the section e signatures only as
the probe's stand-ins of the same shape, `cancelledRecounts(of:)` and `ended(_:within:)` included. So the planned
tests, the guard's own test among them, have run only in the probe; their app copies are S5.2–5.3's to write. The
checker compiled the round-1 signatures against the real types in a scratch copy, with stand-in bodies. That
`@Test(.timeLimit)` doesn't end a hung recount is the checker's measurement; I did not run it again. No count was
timed on the simulator or a phone; the simulator numbers on the page are S3.1's.
**Access levels** (the checker's B13, B14): a `public` member made internal passes every SarfQuiz test, because each
test file uses `@testable import`. A headless check needs a test target that imports SarfQuiz plainly, which is a
change to `Package.swift`, a shared file. The app is the first plain client, so S5.2–5.3's first build is the first
check. This gap is the whole package's, not only this unit's.
**Named by the checker after the last round (ledger D4).** Three breaks pass every test. N8: the init drops a
`.questionKinds` relevance's retired rules, because no test reads a retired kind back (finding 18). N10: `isEmpty`
reads the pool's word count for a count of questions, because no test has words and zero questions; no setup reaches
that today (finding 19). P8, in the probe: the guard's timer ignores its limit, and the guard's own test passes five seconds
slower, with the right answer (finding 20).
Findings 18 and 19 each have a one-test fix, tested in scratch, under *Checker found*.

## Checker found

*By the checker. First pass at `53d2fe6`; round 1 recheck at `06e70c5`; round 2 recheck at `eadcaf3`; round 3
recheck, the last (ledger D4), at `34ad852`, 2026-11-07. I changed no code. Everything below is reported, not fixed.*

### Round 3 recheck, the last, at `34ad852`

**Status before the first break:** `git status --short` was empty. It was empty after every break, and before this
commit.

**Verdict: ready to merge.** Findings 14 to 17 are fixed. Nothing high or medium is open. Three new breaks, each one
part over from a fixed one, pass every test: N8, N10 and P8. They are two lows and a nit. This is the last round, so
under ledger D4 I named each under *Not checked*, with its reason, and the unit merges. **Still open:** findings 18,
19 and 20, and B13 and B14 as before (named under *Not checked* by the writer).

| # | severity | finding | final state |
|---|---|---|---|
| 1–13 | | the earlier findings | as in the round 2 table below: 1–7 and 9–13 **fixed**, 8 **answered** (the owner's) |
| 14 | low | gate 2: a count of one word is never tested; N5 passes | **fixed**: `aCountOfOneWordIsNotEmpty` catches N5 |
| 15 | low | gate 2: a count's unit is read back only as `.words`; N6 passes | **fixed**: `aCountWithWordsIsNotEmpty` reads `.questions(423)` back, and catches N6 |
| 16 | low | the page's hang guard is untested itself; P5 passes | **fixed**: the page plans the guard's own test. In the writer's `probe-round3` it catches P5, and P5 with P3 |
| 17 | nit | `aCountOfOneQuestionIsNotEmpty`'s doc says "one verb" | **fixed**: "the summary holds one cell" |
| 18 | low (new) | gate 2: a count's retired kinds are never read back; N8 passes | **open**, named under *Not checked* |
| 19 | low (new) | gate 2: `isEmpty`'s second half is tested in the words unit only; N10 passes | **open**, named under *Not checked* |
| 20 | nit (new) | the guard's limit is not pinned; P8 passes, five seconds slower | **open**, named under *Not checked* |

**18. Low, gate 2: a count's retired kinds are never read back.** `aCountKeepsWhatItWasMadeWith` reads the whole
relevance back, but only the first-open parse card's. Every `.questionKinds` relevance in the tests has `retired: []`,
and is read back only through `liveCategories`. With the init dropping a `.questionKinds` relevance's retired rules
(N8), all 211 tests pass. A real setup reaches it: sound verbs in Form I, as derived nouns, retire "Which form it is
from". `word-pool.js` and `relevance.js` find 63 nouns, two kinds live and 126 questions. The setup bar would lose its
"only one form selected" line. This is finding 15's gap in the next field. The fix, tested in a scratch copy of
`34ad852`: make that count, and expect `counted.relevance` to equal the relevance it was made with. It passes clean (213
tests, with finding 19's) and fails with N8.

**19. Low, gate 2: a count of questions with words and nothing to ask is never tested.** Finding 1's test,
`aCountOfWordsThatAsksNothingIsEmpty`, counts in words. With `isEmpty` reading `pool.wordCount == 0` for `.questions`
only (N10), all 211 tests pass. It costs nothing today. I ran all 68 one-form, one-type derived pools through
`word-pool.js`: each has at least two noun types, so each asks something, and Write the word and meaning never retire.
But the doc says "or nothing in it is worth asking" for both units. The fix, tested in the same copy: 63 nouns, every
kind retired, `.questions(0)`, expected empty. It fails with N10.

**20. Nit: the guard's limit is not pinned.** In a copy of the writer's `probe-round3`, I made the guard's timer sleep
five seconds whatever limit it is given (P8). All seven tests pass. The guard's own test takes 5.06 s instead of
0.11 s, and still answers false. So the cost is test time, never a lost recount. I ask for no test.

**Gate 2, round 3, one break at a time.** The N breaks were made in the worktree, tested with `swift test` on
SarfQuiz, and put back with `git checkout --`, each checked against a copy with `filecmp`. The P breaks were made in
copies of the writer's `probe-round3`, each with an outer bound of 240 s. The runners and every log are in
`/private/tmp/claude-501/-Users-saad-Desktop-sarf-quiz-app/9607a014-bca3-4a76-9b6a-f35fff3915d8/scratchpad/skeleton-recount/round3/`
(`breaks.py`, `probe-breaks.py`, `fix-check.py`, `pool-derived-i.mjs`, `derived-min-kinds.mjs`, one `.log` per
break). The app tests had finished before the first break.

| # | break | caught by |
|---|---|---|
| N5 again | `isEmpty` is `count < 2` for `.words` only | `aCountOfOneWordIsNotEmpty` |
| N6 again | the init stores a `.questions(n)` count as `.words(n)` | `aCountWithWordsIsNotEmpty`: "`.words(423)` == `.questions(423)`" |
| N2 again | `isEmpty` is `count < 2` | `aCountOfOneQuestionIsNotEmpty`, `aCountOfOneWordIsNotEmpty` |
| P5 again | `ended(_:within:)` answers true when its limit runs out | `aRecountNeverLetThroughHasNotEnded` |
| P5 with P3 | that, and one continuation per plan | `aRecountNeverLetThroughHasNotEnded`. `twoRecountsOfOnePlanBothEnd` still passes, after 5.3 s |
| P3 again | one continuation per plan | `twoRecountsOfOnePlanBothEnd` fails after 5.3 s: `ended(first)` is false |
| N8, new | the init drops a `.questionKinds` relevance's retired rules | **nothing**: finding 18 |
| N9, new | the init stores a `.words(n)` count as `.questions(n)` | `aCountKeepsWhatItWasMadeWith`, `aCountComesBackFromAnotherTask` |
| N10, new | `isEmpty` for `.questions` is `pool.wordCount == 0` | **nothing**: finding 19 |
| P9, new | `letThrough` no longer marks its plan let through, so a recount that starts after it waits forever | `olderLandingLateIsDropped`, both cases, and `twoRecountsOfOnePlanBothEnd`: each fails after 5.2 s (`ended(newer)`, `ended(back)` false). The guard catches a second kind of lost recount |
| P8, new | the guard's timer sleeps five seconds whatever limit it is given | **nothing**: finding 20 |

**Gates, re-run by the checker at `34ad852`:**

- **SarfQuiz:** 211 tests in 34 suites passed, with the base's one known issue (`FixtureTests`). No `warning:` lines.
  `5cfe079` alone, exported to scratch and built cold: 210 tests in 34 suites. Both match the card.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue. No `warning:` lines.
- **App:** `agent-app-test.sh`: 437 tests in 63 suites passed, `** TEST SUCCEEDED **`, no `warning:` lines. The log is
  `app-test.log` in the round 3 scratch folder above.
- **JS:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date. No JS changed.
- **Gate 6:** `unit-files.sh <worktree> d7e102e` lists the same six files, and there is no `wiring:` commit. The
  round's five commits touch only `CountedSetupTests.swift` (`5cfe079`, `f85bb10`, `d6376ef`), the page (`2cfefd1`)
  and the card. Each is one idea, in reading order, with the trailer.
- **The probe:** the writer's `probe-round3`, copied to scratch, passes its seven tests with the one known issue it
  builds in. Only the guard's own test waits for its sleep (0.11 s; the rest 0.001 s), as section e says. The page's
  section e, its planned tests and decision 9 match the probe.
- **The card matches the diff:** 11 and 3 tests, 197 + 14 = 211; sixteen breaks of the writer's own, each in its
  table; the round 3 probe table as I ran it.
- **Checklist, on this round's diff:** 19 (the new test's doc; `firstOpenCells`' `Used by:` names it), 20 (no plan or
  decision ids), 21 (finding 17; each "made by hand" note is one line), 24, 25 (findings 18–20), 27 and 28 (files
  staged by name, each commit its own file). The rest are as in the first pass.

### Round 2 recheck, at `eadcaf3`

**Status before the first break:** `git status --short` was empty. It was empty after every break, and before this
commit.

**Verdict: one more fix round, the third and last (ledger D4).** Findings 10 to 13 are fixed. Nothing high or medium
is open. But three new breaks, each one part over from a fixed one, pass every test, and the card doesn't name them
under *Not checked*. All three are low. Each fix is one or two lines, and I tested each in scratch. Naming any of them
under *Not checked*, with the reason, would also do.

| # | severity | finding | final state |
|---|---|---|---|
| 1–9 | | the first pass's findings | as in the round 1 table below: 1–7 and 9 **fixed**, 8 **answered** (the owner's) |
| 10 | medium | gate 2: `plan` is pinned only on its length | **fixed**: `itsPlanIsItsPoolsInEveryField` catches N1, N3 and N4, and the new N7 |
| 11 | low | gate 2: `isEmpty` is never tested at a count of one | **fixed** for `.questions`: `aCountOfOneQuestionIsNotEmpty` catches N2. The words unit: finding 14 |
| 12 | low | the page's planned tests don't pin decision 5's cancel | **fixed**: the held recount notes each cancel, and the two-tap test expects the older recount cancelled and the newer not. P2 fails it, in both cases. P1 still fails it |
| 13 | low | a held recount that loses a continuation hangs the test | **fixed**: section e warns of it, and plans `HeldRecount.ended(_:within:)`. P3 now fails in 5.3 s. How a break of the guard shows: finding 16 |
| 14 | low (new) | gate 2: a count of one word is never tested; N5 passes | **open** |
| 15 | low (new) | gate 2: a count's unit is read back only as `.words`; N6 passes | **open** |
| 16 | low (new) | the page's hang guard is untested itself; P5 passes, and P5 with P3 passes too | **open** |
| 17 | nit (new) | `aCountOfOneQuestionIsNotEmpty`'s doc says "one verb" | **open** |

B13 and B14 still pass every test. They are named under *Not checked*, with the reason, so they need nothing more.

**14. Low, gate 2: one word to parse is never tested.** Finding 11 asked for a `.questions(1)` count that is not
empty, and the fix added that. With `isEmpty` as `count < 2` for `.words` only and `count == 0` for `.questions` (N5),
all 210 tests pass. The words unit is tested only at 0 and 1,400. The fix: a `.words(1)` count that is not empty,
beside `aCountOfOneQuestionIsNotEmpty`. In a scratch copy of `eadcaf3`, that test passes (211 tests) and fails with N5.

**15. Low, gate 2: a count's unit is read back only as words.** `aCountKeepsWhatItWasMadeWith` reads `questionCount`
back from the first-open count, which is `.words(1400)`. No test reads a `.questions` count back. With the init
storing a `.questions(n)` count as `.words(n)` (N6), all 210 tests pass, because `isEmpty` reads the number and not
the unit. Then the setup bar would say "≈ 423 words" for a Write the word or derived-noun session. This is finding 10's
gap in another field: a field pinned only at the first-open value. The fix is one line in `aCountWithWordsIsNotEmpty`:
`#expect(counted.questionCount == .questions(423))`. In scratch, it fails with N6 ("`.words(423)` == `.questions(423)`")
and passes without it.

**16. Low: nothing checks that the hang guard answers false.** Finding 13's fix depends on `ended(_:within:)` answering
false when its limit runs out. In a copy of the writer's `probe-round2`, I made its timer answer true (P5). All six
probe tests pass. With P3 as well, so that one continuation is kept per plan, `twoRecountsOfOnePlanBothEnd` passes
after 5.3 s. The lost recount is never noticed, and the only trace is a `SWIFT TASK CONTINUATION MISUSE` line in the
log. If S5.2–5.3 writes the guard the wrong way round, its tests pass with a lost recount. The fix is one more planned
test on the page: a recount that is never let through has not ended when the limit runs out. Then let it through, and
it has. In a probe copy, `#expect(await Held.ended(model.runningRecount, within: .milliseconds(100)) == false)` and
then, after `letThrough`, `#expect(await Held.ended(model.runningRecount))`: 7 tests pass clean, and this one fails
with P5.

**17. Nit, checklist 21: "one verb".** `aCountOfOneQuestionIsNotEmpty` says "one verb, one cell". Its pool's
candidates are every sound Form I verb, 25 of them, and only the hand-made summary has one cell. "One cell, made by
hand" would be right.

**Gate 2, round 2, one break at a time.** The N and R breaks were made in the worktree, tested with `swift test` on
SarfQuiz, and put back with `git checkout --`. The P breaks were made in copies of the writer's `probe-round2`, each
with an outer bound of 240 s. The runners and every log are in
`/private/tmp/claude-501/-Users-saad-Desktop-sarf-quiz-app/9607a014-bca3-4a76-9b6a-f35fff3915d8/scratchpad/skeleton-recount/round2/`
(`breaks.py`, `probe-breaks.py`, `fix-check.py`, `guard-check.py`, one `.log` per break). The app tests had finished
before the first break.

| # | break | caught by |
|---|---|---|
| N1 again | `plan`'s quiz type is always `.identify` | `itsPlanIsItsPoolsInEveryField` |
| N2 again | `isEmpty` is `count < 2` | `aCountOfOneQuestionIsNotEmpty` |
| N3 again | `plan`'s moods are always `[.raf]` | `itsPlanIsItsPoolsInEveryField` |
| N4 again | `plan`'s tenses are always `[.madi, .mudari]` | `itsPlanIsItsPoolsInEveryField` |
| B13 again | `SetupCounter.init` made internal | nothing; named under *Not checked* |
| B14 again | `CountedSetup.isEmpty` made internal | nothing; named under *Not checked* |
| P1 again | the probe model's plan check deleted | `olderLandingLateIsDropped(checksPlan: true)`: the older count is shown |
| P2 again | the probe model no longer cancels the older recount | `olderLandingLateIsDropped`, both cases: `cancelledRecounts(of: Plan(n: 1))` is 0, not 1 |
| P3 again | the held recount keeps one continuation per plan | `twoRecountsOfOnePlanBothEnd` fails after 5.3 s: `ended(first)` is false |
| N5, new | `isEmpty` is `count < 2` for `.words` only | **nothing**: finding 14 |
| N6, new | the init stores a `.questions(n)` count as `.words(n)` | **nothing**: finding 15 |
| N7, new | `plan`'s verb types widened to their group's (`ajwafWaw` becomes `ajwafWaw`, `ajwafYa`) | `itsPlanIsItsPoolsInEveryField` |
| P5, new | `ended(_:within:)` answers true when its limit runs out | **nothing**: finding 16 |
| P5 with P3 | that, and one continuation per plan | **nothing**: `twoRecountsOfOnePlanBothEnd` passes after 5.3 s |
| P6, new | `letThrough` resumes only the first waiting recount of a plan | `twoRecountsOfOnePlanBothEnd` fails after 5.3 s: `ended(again)` is false |
| P7, new | the model cancels the newer recount, not the older (the cancel moved below the new task) | `olderLandingLateIsDropped`, both cases (`cancelledRecounts(of: Plan(n: 2))` is 1); `recountRunsOffMainThroughTheAppsFunctionType` |

**Gates, re-run by the checker at `eadcaf3`:**

- **SarfQuiz:** 210 tests in 34 suites passed, with the base's one known issue (`FixtureTests`). No `warning:` lines.
  `2ebdf18` alone, exported to scratch and built cold: 209 tests in 34 suites. Both match the card.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue.
- **App:** `agent-app-test.sh`: 437 tests in 63 suites passed, `** TEST SUCCEEDED **`, no `warning:` lines. The log is
  `app-test.log` in the round 2 scratch folder above.
- **JS:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date. No JS changed.
- **Gate 6:** `unit-files.sh <worktree> d7e102e` lists the same six files, and there is no `wiring:` commit. The
  round's five commits touch only `CountedSetupTests.swift` (`2ebdf18`, `95bb026`), the page (`ac7bfe8`, `bfe63cd`) and
  the card. Each is one idea, in reading order, with the trailer.
- **The 448 cells** in `itsPlanIsItsPoolsInEveryField` are what `word-pool.js` finds for that plan: 448 cells, 8
  verbs, 14 doers. I ran it.
- **The probe:** the writer's `probe-round2`, copied to scratch, passes its six tests with the one known issue it
  builds in. The page's section e, decision 9 and the planned tests match it. No line still awaits
  `runningRecount?.value` directly.
- **Checklist, on this round's diff:** 1 and 2 (no defaults in the new tests), 19 (the new tests' doc comments;
  `firstOpenCells`' `Used by:` is still true), 20 (`word-pool.js` named as the source of 448, which rule 20 allows; no
  plan ids), 21 (finding 17), 24, 25 (findings 14–16), 27 and 28 (files staged by name, each commit its own files).
  The rest are as in the first pass.

### Round 1 recheck, at `06e70c5`

**Status before the first break:** `git status --short` was empty. It was empty after every break, and before this
commit.

**Verdict: one more fix round.** All nine first-pass findings are fixed or answered. But one new finding is medium:
the fix pinned the plan's length, and the plan's other fields are still unpinned. Three new breaks of that kind pass
every test. My first pass asked only for the length, so this is the same gap one field over. Three new findings are
low. Nothing is high.

| # | severity | finding | state |
|---|---|---|---|
| 1 | medium | gate 2: B8 passes every test (`isEmpty` read off the pool's word count) | **fixed**: `aCountOfWordsThatAsksNothingIsEmpty` catches B8 |
| 2 | medium | gate 2: B9 passes every test (the plan's length is always `.fixed(10)`) | **fixed**: `itsPlanKeepsTheLengthPicked` catches B9, in both cases. The other fields: finding 10 |
| 3 | medium | the planned `HeldRecount` test doesn't test decision 6, and the probe didn't either | **fixed**: section e and decision 9 say the held recount counts with `count(_:)` and never looks at cancellation. I made the break again in the probe, and it is caught |
| 4 | low | decisions 13–15 have no JS way and no spec way | **fixed**: each has both, with an example. 15 quotes `platform.md:63` and says it departs from it |
| 5 | low | the approachable-concurrency line in section e names the wrong module | **fixed**: it names SarfQuiz's `Package.swift`, and the probe's `whereAPlainAsyncFunctionRunsIsItsOwnModulesSetting` backs it |
| 6 | low | `runningRecount`'s doc says "or nil", but the body never clears it | **fixed**: "the last recount started, or nil before the first change", with a card row |
| 7 | low | "one `CheckedContinuation` per plan" can't hold two recounts of one plan | **fixed**: a list for each plan, and a planned test. How a break of it shows: finding 13 |
| 8 | low, for the owner | decision 11 re-answers the pool skeleton's question 21, which D6 settled | **answered**: decision 11 says so, and *Needs the owner* lists it. It is the owner's to decide |
| 9 | low | three citations are off by a line | **fixed**: `:74`, `:84`, `:138` and `platform.md:56` are right |
| 10 | medium | gate 2: `plan` is pinned only on its length; N1, N3 and N4 pass every test | **open** |
| 11 | low | gate 2: `isEmpty` is tested at zero and in the hundreds, never at one; N2 passes | **open** |
| 12 | low | the page's planned tests don't pin decision 5's cancel (P2) | **open** |
| 13 | low | a held recount that loses a continuation makes the test hang, not fail, and a time limit doesn't end it | **open** |

The access-level breaks, B13 and B14, are named under *Not checked*, with the reason. I made them again, and they still
pass every test, as the card says.

**10. Medium, gate 2: the plan's other fields are still unpinned.** Each of these breaks passes all 208 tests:
`plan` rebuilt with `quizType: .identify` (N1), with `moods: [.raf]` (N3), or with `tenses: [.madi, .mudari]` (N4).
Every test that reads `counted.plan` uses the first-open plan's quiz type, tenses, voices, moods, forms and verb
types. The fix changed only the length. Holding the verb types at `[.salim]` would pass too: B12 was caught only
because it emptied them. The cost: say a count of Write the word claimed to be a parse count. Its plan would never
equal the draft's, so decision 6 would drop every recount of it, and the bar would keep an older count. One test
would fix it: a plan that differs from the first-open plan in every field, for example Write the word · muḍāriʿ · maʿlūm and
majhūl · naṣb and jazm · Form IV · `ajwafWaw` · 5, expecting `counted.plan` to equal it.

**11. Low, gate 2: nothing tests a count of one.** With `isEmpty` as `count < 2` (N2), all 208 tests pass. The
tests count 0, 141, 423 and 1,400, never 1. In Practice a setup with one question is hard to reach, so this is low.
But the doc says "no question at all". A `.questions(1)` that is not empty, in `aCountWithWordsIsNotEmpty`, would pin
it.

**12. Low: the planned tests don't check that a newer change cancels the older recount.** In a copy of the writer's
probe I deleted `runningRecount?.cancel()` from the model (P2). Only `olderIsDroppedEvenWithThePlanCheckDeleted`
failed. That test runs with the plan check deleted, so no real suite can have it. None of the eight
`PracticeModelRecountTests` on the page would fail, because the held recount never looks at cancellation and the plan
check drops the late count anyway. So the cost is extra walks, not a wrong count, and this is low. A fix that keeps
finding 3's: the held recount notes `Task.isCancelled` when it is let through, and does nothing with it. Then the
two-tap test expects the older plan's recount to have been cancelled. In scratch, this test fails with the cancel
deleted and passes with it kept. Deleting the plan check is still caught.

**13. Low: a lost continuation hangs the test.** In a copy of the probe I gave the held recount one continuation
per plan again (P3). `twoRecountsOfOnePlanBothEnd` never ended, and I stopped it at 240 s. With
`@Test(.timeLimit(.minutes(1)))` it still had not ended at 190 s. The time limit cancels the test, but a held
continuation doesn't respond to cancellation. In the app's tests a hang would hold the agents' simulator lock, since
`agent-app-test.sh` has no time bound, and every other agent waits up to 25 minutes for that lock. A line in section
e or under *Leaves for later* would warn S5.2–5.3. I ask for no change to the code.

**Gate 2, round 1, one break at a time.** The B and N breaks were made in the worktree, tested with `swift test` on
SarfQuiz, and put back with `git checkout --`. The P breaks were made in scratch copies of the writer's
`probe-round1`. The runners and every log are in
`/private/tmp/claude-501/-Users-saad-Desktop-sarf-quiz-app/9607a014-bca3-4a76-9b6a-f35fff3915d8/scratchpad/skeleton-recount/round1/`
(`breaks.py`, `probe-breaks.py`, one `.log` per break).

| # | break | caught by |
|---|---|---|
| B8 again | `isEmpty` is `pool.wordCount == 0` | `aCountOfWordsThatAsksNothingIsEmpty` |
| B9 again | `plan`'s length is always `.fixed(10)` | `itsPlanKeepsTheLengthPicked`, both cases |
| B13 again | `SetupCounter.init` made internal | nothing; named under *Not checked* |
| B14 again | `CountedSetup.isEmpty` made internal | nothing; named under *Not checked* |
| P1, finding 3 again | the probe model's plan check deleted, with the page's held recount | `olderLandingLateIsDropped(checksPlan: true)` |
| N1, new | `plan`'s quiz type is always `.identify` | **nothing**: finding 10 |
| N2, new | `isEmpty` is `count < 2` | **nothing**: finding 11 |
| N3, new | `plan`'s moods are always `[.raf]` | **nothing**: finding 10 |
| N4, new | `plan`'s tenses are always `[.madi, .mudari]` | **nothing**: finding 10 |
| P2, new | the probe model no longer cancels the older recount | only `olderIsDroppedEvenWithThePlanCheckDeleted`, which runs with the plan check deleted: finding 12 |
| P3, new | the probe's held recount keeps one continuation per plan | `twoRecountsOfOnePlanBothEnd` hangs; it does not fail: finding 13 |
| P4, new | the probe's held recount throws if cancelled, after it is let through | `olderLandingLateIsDropped(checksPlan: false)`: "Known issue was not recorded" |

**Gates, re-run by the checker at `06e70c5`:**

- **SarfQuiz:** 208 tests in 34 suites passed, with the base's one known issue (`FixtureTests`). No `warning:` lines.
  `830d759` alone, exported to scratch and built cold: 207 tests in 34 suites. Both match the card.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue.
- **App:** `agent-app-test.sh`: 437 tests in 63 suites passed, `** TEST SUCCEEDED **`, no `warning:` lines. It
  finished before the first break. The log is `$TMPDIR/sprint-skeleton-recount-checker/round1/app-test.log`.
- **JS:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date.
- **Gate 6:** `unit-files.sh <worktree> d7e102e` lists the same six new files, and there is no `wiring:` commit. The
  round's commits touch only `CountedSetupTests.swift`, the page and the card. Each is one idea, in reading order.
- **The probe:** the writer's `probe-round1`, copied to scratch, passes its six tests with one known issue: the
  plan-check break it builds in, which it catches.
- **The new citations** are right: `practice-classic.js:133`, `:134`, `:136–138`, `:156–157`;
  `practice-wizard.js:156–157`; `03-practice.md:58–61`, `:133`, `:138`, `:147`; `platform.md:56`, `:63`.
- **The new tests, against the checklist:** 19 (`Used by:` updated on `firstOpenCells`), 20 (no plan ids; "Made by
  hand" says where the narrow count came from), 24. Their retired-row reasons are `ParseAxisRule`'s own strings.

### First pass, at `53d2fe6`

**Verdict then: one fix round.** Three findings were medium: two breaks no test caught, and a test plan on the page
that would not pin decision 6. Six were low. Nothing was high. Their states are in the table above. `git status
--short` was empty before the first break and after each one.

**1. Medium, gate 2: nothing tests the second half of `isEmpty`.** The doc says a setup is empty when "its pool has no
word, or nothing in it is worth asking". If `isEmpty` becomes `pool.wordCount == 0`, all 206 tests still pass. Every
empty count in the tests also has an empty pool, so only the first half is tested. Add a count with words and a zero
count, for example the first-open cells (1,400), `.parseCard(live: [], retired: …)` and `.words(0)`, and expect it to be
empty. Today's rules seldom reach that case: the doer row varies in every real chart. But the doc names it, and
decision 11 rests on it.

**2. Medium, gate 2: nothing tests that `plan` keeps the pool's length.** If `plan` builds the pool's plan with
`length: .fixed(10)`, all 206 tests still pass. Every plan in both test files has length `.fixed(10)`, so
`itsPlanIsItsPools` can't tell the pool's length from a default. Decision 10, Start and *Same setup again* all need the
count's plan to carry the length the student picked. A count made from a plan of `.endless` or `.fixed(20)` would
catch it. The writer's own length break was caught only because it changed the length to something other than 10.

**3. Medium: the planned held-recount test would pass without decision 6's check.** Section e has `HeldRecount.recount`
wait "until the test lets this plan through, then count it". The writer's probe does that with `try await
counter.recount(plan)`. I copied the probe to my scratch folder and deleted the line `guard landed.plan == self.plan
else { return }`. `olderLandingLateIsDropped` still passed. The older task was cancelled by the second change, so once
it was let through, `recount` saw that and threw. The older count never landed, and the cancellation dropped it, not
the plan check. Then I made `Held` count with `counter.count(plan)` after it is let through. With the guard deleted, the
test fails ("(model.counted.plan → Plan(n: 1)) == Plan(n: 2)"). With the guard put back, it passes. A held recount
must not look at cancellation at all, not even once on the way in. The test's two taps run one after the other on the
main actor, so the older task is cancelled before it starts. A check on the way in throws there too, and with the
guard deleted the test still passed. In the app, a walk that has started runs to its end (decision 5), so the plan
check is the only thing that drops it. Section e and decision 9 should say a held recount stands for a walk already
under way: it waits, then counts with `count(_:)`, and never looks at cancellation. `SetupCounterCountTests` already
tests a recount cancelled before it starts. The card's Proof line "the older, landing after it, is dropped" and
decision 9's last bullet say more than the probe showed. Without this change, S5.2–5.3's gate 2 break "drop the plan
check" will pass every test.

**4. Low: decisions 13–15 have no JS way and no spec way.** The brief asks for both in each decision. 13 could show
the JS names (`relevance(pool)`, `possibleQuestions`, `lastCount`). 14 could say the JS has no init. 15 could quote
`platform.md:63`, "The walk must run **off the main actor**". Decision 15 departs from that line for the first count,
and the decision should quote it. *Needs the owner* already raises it. The pool skeleton's checker raised the same
gap for its decisions 11–20, and the writer filled them in.

**5. Low: the approachable-concurrency line names the wrong module.** Section e says `@concurrent` "keeps it so if the
app ever turns on Xcode's *approachable concurrency*". A function runs where the settings of the module that declares
it say. `recount` is declared in SarfQuiz, so the app's setting can't change it. Only SarfQuiz's `Package.swift`
turning on `NonisolatedNonsendingByDefault` would. The app's setting would change the app's own parts: the model's
`recount` function type and `HeldRecount.recount`. Neither breaks anything, because the `@concurrent` function they
wrap still leaves the main actor. Both projects are Swift 6.0 with neither setting today (`project.pbxproj`,
`Package.swift`).

**6. Low, checklist 1: `runningRecount` is never set back to nil.** Its doc says "The recount running now, or nil".
The `recountDraft()` body on the page never clears it. After a count lands it holds a finished task, so nil means only
"nothing has changed yet". Either the task clears it when it ends, but only while it is still the model's latest task,
or the doc says "the last recount started".

**7. Low: one continuation per plan.** The page's `HeldRecount` holds "one `CheckedContinuation` per plan". Tap majhūl,
tap it again, then tap it a third time before any recount is let through. That holds two recounts of the + majhūl plan
at once. The second overwrites the first continuation, the first task never ends, and `await runningRecount?.value`
hangs. None of the listed tests does this. One line in section e would warn S5.2–5.3.

**8. Low, for the owner: decision 11 re-answers a question D6 settled.** The pool skeleton's question 21 answers "Is
nothing live?" with `liveCategories.isEmpty`, for "Nothing — widen the selection" (`03-practice.md:76`, `:174`). D6 says
that skeleton stands as written. Here the line follows `isEmpty`, which is true when the count is zero. The two agree
whenever nothing is live. They differ for Write the word with no tense ticked. The JS prints "✓ Write the word" and a
zero count there, and this skeleton prints "Nothing — widen the selection" and no tick. The case in decision 11 is
good, because the design's `SetupBarAsks.canStart` would otherwise enable Start. But the page should say that it
changes the pool skeleton's answer, and *Needs the owner* should list it.

**9. Low: three citations are off by a line.** Decision 15 cites `platform.md:57` for the draft lasting while the app is
open, but that line is `:56`. Question 14 cites `practice-classic.js:137` for the "Nothing" line, but that line is
`:138`. Question 1's `:73` and `:83` are the toggles, and their `onChange` is on the next line. Every other citation I
checked is right: `practice-classic.js:52–163`, `practice.js:30–54`, `practice-summary.js:46–55`,
`practice-wizard.js:156–157`, `state.js:53`, `:66–72`, `dom.js:26`, `relevance.js:107`, `:143–147`, `quiz-run.js:59–60`,
`03-practice.md:58–94`, `:113`, `:116`, `:127`, `:133`, `:143`, `:147`, `:170–178`, `platform.md:63`,
`IOS_PORT_PLAN.md:159`, `:279`, `MAX_UTILISATION_PLAN.md:334–335`, and the pool skeleton's questions 21 and 31.

**Gate 2: 14 breaks, one at a time.** Each was made in the worktree, tested with `swift test` on SarfQuiz, and put back
with `git checkout --`. The runner and every log are in
`/private/tmp/claude-501/-Users-saad-Desktop-sarf-quiz-app/9607a014-bca3-4a76-9b6a-f35fff3915d8/scratchpad/skeleton-recount/`
(`breaks.py`, `B1.log` … `B14.log`). The app tests had finished before the first break, so no break reached the app
build. Ten of the 14 fail a test.

| # | break | caught by |
|---|---|---|
| B1 | `CountedSetup.pool` renamed `wordPool`, the init's label kept | `CountedSetupTests` stops building |
| B2 | `CountedSetup.relevance` renamed `poolRelevance` | `CountedSetupTests` stops building |
| B3 | `CountedSetup.questionCount` renamed `count` | `CountedSetupTests` stops building |
| B4 | `SetupCounter.lexicon` renamed `lexiconService` | `SetupCounterTests` stops building |
| B5 | `SetupCounter.conjugation` renamed `service` | `SetupCounterTests` stops building |
| B6 | `CountedSetup` not `Sendable` | `CountedSetupTests` stops building (`aCountComesBackFromAnotherTask`) |
| B7 | `SetupCounter` not `Sendable` | `SetupCounterTests` stops building (`aCounterCanBeHandedToAnotherTask`) |
| B8 | `isEmpty` is `pool.wordCount == 0` | **nothing**: finding 1 |
| B9 | `plan`'s length is always `.fixed(10)` | **nothing**: finding 2 |
| B10 | the init drops the relevance it is handed | `aCountKeepsWhatItWasMadeWith`, `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
| B11 | `isEmpty` is never true for `.questions` | `aCountOfNoQuestionsIsEmptyThoughAKindIsLive` |
| B12 | `plan` loses its verb types | `itsPlanIsItsPools`, `aCountComesBackFromAnotherTask` |
| B13 | `SetupCounter.init` made internal | **nothing**: every SarfQuiz test uses `@testable import`. The app is the first client that needs it public, so S5.2–5.3 finds out at its first build. Every SarfQuiz type has the same gap, so I ask no fix here. |
| B14 | `CountedSetup.isEmpty` made internal | **nothing**, as B13 |

There is no raw value, `Codable` key or enum case in this unit, so the skeleton breaks the brief names come down to
the five renames, B1 to B5.

**Gates, re-run by the checker at `53d2fe6`:**

- **SarfQuiz:** 206 tests in 34 suites passed, with the base's one known issue (`FixtureTests`). No `warning:` lines.
  `9321bd5` alone, exported to scratch and built cold: 203 tests in 33 suites. Both match the card.
- **SarfCore:** 362 tests in 75 suites passed, with the base's one known issue.
- **App:** `agent-app-test.sh`: 437 tests in 63 suites passed, `** TEST SUCCEEDED **`, no `warning:` lines. The log is
  `app-test.log` in `$TMPDIR/sprint-skeleton-recount-checker/`.
- **JS:** `smoke.mjs` 502 passed, 0 failed. `export-content.mjs --check` says up to date. No JS changed.
- **Gate 6:** `unit-files.sh <worktree> d7e102e` lists the page, the two types, their two test files and this card. All
  six are new files, and there is no `wiring:` commit. They are the brief's files: one type per file in
  `SarfQuiz/Recount/`, tests beside them, the page in `docs/max/skeletons/`, and the card.
- **The section e signatures against the real types.** The card says these were not checked. I added
  `SetupCounter+Count.swift` with stand-in bodies to a scratch copy of the packages, plus a test file holding the
  page's `PracticeModel` and `HeldRecount`. The only other change was a macOS platform, so that `@Observable` builds on
  the Mac. It builds with no warnings under Swift 6.3.3 and the package's tools version 6.0. `@concurrent`,
  `throws(CancellationError)`, `recount: counter.recount` and `recount: held.recount` all compile, and two tests pass.
- **The timings.** I re-ran the writer's `RecountTimingProbe` on a copy of S3.1's walk. First open: 2.8–2.9 ms release,
  6.7–7.2 ms debug. Every chart: 10.9–12.7 and 25.3–25.7 ms. The widest: 84.7–90.3 and 299.7–460.5 ms. These are
  close to the page's numbers. The debug widest range is wider than the page's because other agents shared the Mac.
  No default depends on it.

**Checklist, item by item, on the diff:** 1 (finding 6), 2, 3, 4 (`plan` and `isEmpty` are read off the object that
has them), 5, 6 and 7 (nothing authored, no walkers), 11 (one type per file, 55 and 31 lines), 12 (no SwiftUI; the
section in section e takes the count, not a service), 15 (the model only calls `draft.plan(playableTypes:)`), 16
(`counted` for a `CountedSetup` doesn't follow its type's name, but `AppModel.tables` doesn't either, so I ask no
change), 17 (every stored name is pinned: B1–B5), 18, 19 and 21 (each file's first line, `Used by:` on both types and on
`plan` and `isEmpty`), 20 (no plan or decision ids in the Swift; the tests name `word-pool.js` and `relevance.js` as the
source of their values, which rule 20 allows), 22 (each `CHOICE:` and the `ACCEPTED TRADE-OFF` match a card row), 23
(no `FUTURE FIX` needed), 24, 25 (findings 1 and 2), 27 and 28 (four commits, each with only its own files), 29, 30, 31.
Items 8, 9, 10, 13, 14 and 32 don't apply: there are no tables, no views and no engine.

**Against the spec and the JS.** Section a covers the brief's three consumers. Section f covers the five decisions
the brief names: what a recount takes and gives (1–3), cancellation and staleness (5, 6), where it lives and on which
actor (4), what the bar shows (7) and how the tests drive it (9). The concurrency table says which Swift feature each
part uses. The page follows the spec on running the walk off the main actor (`03-practice.md:170`), keeping the old
count until the new one lands (`platform.md:63`), and disabling Start at zero (`:147`). It departs from the JS in
three places, each a decision with the JS way given: Start plays the counted pool and doesn't walk again (2), the
first count runs at once (7, 15), and Write the word with no words is empty (11). The card matches the diff: its file
table, its 9 new tests, its own breaks, and the fifteen decisions.

## Wiring

None.

## Leaves for later

- **S5.2–5.3** fills `SetupCounter.count(_:)` and `recount(_:)` in SarfQuiz, and writes the Practice model, its tests
  and the `HeldRecount` actor in the app, with a `wiring:` commit for `AppModel.swift`. Section e names every file.
  Its held recount counts with `count(_:)`, keeps every waiting recount of a plan, and notes each cancel, so that its
  gate 2 breaks "drop the plan check" and "drop the cancel" each fail a test. Its tests await recounts through
  `HeldRecount.ended(_:within:)`, so a lost continuation fails in five seconds and doesn't hold the agents'
  simulator, and the guard has its own test, so a guard that answers true fails too. Its first build is also the
  first check that this unit's `public` members are public.
- **`agent-app-test.sh` has no time bound**, so any app test that hangs holds the agents' simulator until someone
  stops it. The script is a sprint tool, so a bound there is the owner's.
- **S5.4–5.5** writes `PlanDraft+Applies.swift` and the sections. Its setup bar section reads `isEmpty` for the
  "Nothing — widen the selection" line, and says what it does with a `noWordFitsEveryRow` reason, which Practice
  never makes.
- **S5.6** calls `recountIfOutOfDate()` when the screen appears, and `currentCount()` on Start.
- **The first Practice build should time a tap on the widest pool on a phone.** If the count lags, a fix unit adds a
  walk that stops part way (the page's decision 5 a).
- **No `FUTURE FIX` was added.** One `ACCEPTED TRADE-OFF`, on `SetupCounter`: a replaced walk runs to its end.
