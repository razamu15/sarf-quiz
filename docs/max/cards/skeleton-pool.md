# skeleton-pool · the pool, axes and rules skeleton

*Branch `u/skeleton-pool` · base `c812716` · kind: Skeleton · merged at `<commit>` (filled in at merge)*

## Needs the owner

- **Read the page's twenty decisions** before S3.1 starts. Decisions 3 (rows are values, not closures), 4 (the setup
  bar's one shape: a category and a reason) and 9 (dropping a row for the session) shape the most code after them.
- **Decision 1(c).** The derived nouns a verb makes would sit most truly in SarfCore, beside `derivedNoun`. The default
  puts them on `ConjugationService` from SarfQuiz, because this unit can't add a SarfCore file. Say if you want SarfCore.
- **S3.2 needs `PronounSlot.mudariEndingClass` public** (its `FUTURE FIX` in `SharedGrammar.swift`, a shared file) for
  the iʿrāb row's mabnī answer.
- **The Home drills never ask Voice.** Their charts are maʿrūf only (`drills.js:52`), so Voice retires in every drill.
  `drills.js:91–93` and `questions.md:188–190` say drills flip half their words to the majhūl. Which is right?
- **Decision 15.** The iʿrāb row counts the pool's moods, not mabnī, so the first-open plan retires it though its
  words are marfūʿ (يَنْصُرُ) or mabnī (نَصَرَ). Ported as the JS and the spec's table have it. The page says what
  counting mabnī would change.
- **Decision 18.** Chips in case order change one thing a student sees: the mazīd drill's Form row shows II to X,
  where the JS shows II III IV VI VIII X V VII.
- **How many Form chips.** The spec caps the Form row at four (`questions.md:32`); the JS shows every form in the pool,
  eight in the mazīd drill. The page tells S3.2 to port the JS until you decide.

## What it is

The shape of the pool, the parse rows as rules, and relevance, as Swift types with doc comments and no logic.
**The page to read is [`docs/max/skeletons/pool-axes-and-rules.md`](../skeletons/pool-axes-and-rules.md)**: what asks
these types, the picture, every field traced to a question, the signatures S3.1–3.3 fill, and the decisions.

## Picture

```
 WordPool ── plan · candidates · contents: PoolContents · conjugation      (charts, wordCount read off them)
               .chartCells(ChartCellSummary) · .derivedNouns(DerivedNounSummary)
   ├─ draw(meeting: [DrawRequirement]) ─▶ DrawnWord   conjugationSpec · slot · word ─▶ wordSpec
   └─ conjugation.derivedNouns(of:) ───▶ [DerivedNoun]

 ParseAxisRule.all · QuestionRule.all   rows of values, each with a LiveRule and a judgementCategory
 Relevance  .parseCard(live, retired) · .questionKinds(live, retired)
              liveCategories · retired: [RetiredRule]  ─▶ the setup bar, the quiz bar
 QuestionCount  .words(n) · .questions(n)
```

## Builds on

`QuizPlan`, `WordSpec`, `WordPosition` (S2.1). `ParseAxis`, `QuestionCategory`, `JudgementCategory`, `SelectionRule`,
`RandomSource`, and `AxisRow` in a signature (the Question and Answer skeleton). From SarfCore: `ConjugationSpec`,
`ChartShape`, `Root`, `RootInForm`, `LexiconService`, `ConjugationService`, and the vocabulary enums.

## Files

| file | owns | used by |
|---|---|---|
| `Pool/WordPool.swift` | the words a plan admits | relevance, the builders, the live recount, the drills |
| `Pool/PoolContents.swift` | chart cells, or derived nouns | WordPool, relevance, the parse rows |
| `Pool/ChartCellSummary.swift` | how many cells, and each fact's values | relevance, the parse rows |
| `Pool/DerivedNounSummary.swift` | how many derived nouns, their kinds and forms | relevance |
| `Pool/DrawnWord.swift` | one drawn cell, its word, its `WordSpec` | the draw, three builders |
| `Pool/DrawRequirement.swift` | what a word must have for a row to be asked | the parse rows, the draw, the quiz run |
| `Pool/DerivedNoun.swift` | one derived noun: type and word | the walk, the derived builders |
| `Rules/ChartCellFact.swift`, `DerivedNounFact.swift` | which fact a rule counts | LiveRule, relevance |
| `Rules/LiveRule.swift` | always, or live while a fact varies, with its reason | both rule types |
| `Rules/ParseAxisRule.swift` | the five parse rows, as values | relevance, the parse builder |
| `Rules/QuestionRule.swift` | the five other kinds, as values | relevance, dispatch |
| `Rules/Relevance.swift` | live and retired; the setup bar's one shape | dispatch, the setup bar, the quiz run |
| `Rules/RetiredRule.swift`, `RetirementReason.swift` | what is not asked, and why | the setup bar, the quiz bar |
| `Rules/QuestionCount.swift` | words or questions, and how many | the setup bar |
| `Tests/…/WordPoolTests`, `ChartCellSummaryTests`, `DerivedNounSummaryTests`, `DrawnWordTests`, `DerivedNounTests` | every pool field by name, the service included | |
| `Tests/…/ParseAxisRuleTests`, `QuestionRuleTests` | every row, against the JS; each kind counts its own pool's facts; a rule for parse stops | |
| `Tests/…/RelevanceTests`, `QuestionCountTests` | one shape for both kinds of session; a count's unit | |
| `Tests/…/SendableTests` | every pool and rule value is `Sendable` | |
| `docs/max/skeletons/pool-axes-and-rules.md` | the reading page | you, S3.1–3.3 |

## Read these first

1. **The page, section f**: ten decisions, then ten shorter ones, each with the JS, the spec and an example.
2. **`ParseAxisRule.all`**: the five rows as plain values. Check them against `questions.md:30–36`.
3. **`Relevance.liveCategories` and `retired`**: how the setup bar prints a parse card and the other kinds alike.
4. **`PoolContents`**: one case per kind of word, so a derived pool has no tenses to ask for.
5. **`DrawRequirement`**: the draw's contract, and what lets the run drop a row for the session.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A drawn word is its `ConjugationSpec`, slot and word, with `wordSpec` read off it | a `WordSpec` and the word; `spec`, as the JS | yes — S3.1, S4.2, S4.3, S4.5 | `DrawnWord` |
| A verb's derived nouns: `ConjugationService.derivedNouns(of:)`, written in SarfQuiz, a list in type order | on the pool, as the JS; in SarfCore; no function | yes — S3.1, S4.4 | page §e, decision 1 |
| A pool's contents: one case per kind of word, each with typed sets | one object of seven sets, as the JS | yes — S3.1–3.3, S4.5 | `PoolContents` |
| Registry rows are values; their readers switch | closures on the rows, as the JS and `PORT_INVENTORY` §1.5 | yes — S3.2, S3.3 | `ParseAxisRule`, `QuestionRule` |
| The label is the glossary's, by `JudgementCategory`, in one table the card's rows read too, through `JudgementCategory(axis)`; the reason is the rule's | both on the row, as the JS; both in the glossary; a second table by `ParseAxis` | yes — S3.3, S4.1, S5.5, S6.1, S7.4 | `LiveRule`, `Relevance`, page decision 4 |
| Relevance decides only; dispatch picks the builder in a switch | a builder on each rule, as the JS; a table of builders | yes — S4.6 | `QuestionRule` |
| The pool is a `Sendable` value made by a plain synchronous init, with no playable types | an actor; an `async` build that can be cancelled; `playableTypes`, as the JS | yes — S3.1, S5.2 | `WordPool`, decision 6 |
| The seeded source is SplitMix64, public in SarfQuiz, in `Models/` beside `RandomSource` with the app's; every set is read in case order, which reorders the mazīd drill's Form row | a test-only source; GameplayKit; in `Pool/`; the order met, as the JS | yes — S3.1, every test that draws | page §e, decisions 7 and 18 |
| The fixture: six plans × four quiz types, the JS's own names, with the roots hash | six parse plans only; also the widest pool | yes — S3.1 | decision 8 |
| The draw takes its requirements as a list; relevance takes the rows dropped for the session | the run filters rows itself; the draw reports each refusal | yes — S3.1, S3.3, S4.7 | `DrawRequirement`, `RetirementReason` |
| The count carries its unit, and takes the pool alone: `QuestionCount(of: pool)` | an `Int`, with the bar reading the quiz type, as the JS; a function of a pool and a relevance | yes — S3.3, S5.5 | `QuestionCount`, page §e |
| A rule, a pool and its plan that disagree fail loudly; a question rule for `parse` traps when its category is read; each stop has an exit test, which runs on the Mac only | count an empty set and retire the kind, as the JS; a failable init; no test, with the stop under *Not checked* | yes — S3.3 | page §e, `QuestionRule.judgementCategory`, `QuestionRuleTests.aParseRuleStopsWhenItsCategoryIsRead` |
| The pool's and the rules' `Sendable` checks are one file with one helper; `RandomSourceTests` keeps its own copy | one internal helper for both, which needs a change to `RandomSourceTests` | no | `SendableTests`, its `FUTURE FIX` |
| Decisions 11–20 on the page: the service on the pool, charts off the plan, no `fromCharts`, no `parse` rule, iʿrāb doesn't count mabnī, no `RootInForm` init, the derived builders draw their own verb, case order, `conjugationSpec`, an internal init | as each row says | yes — S3.1–3.3, S4.4 | page §f |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **116 tests in 24 suites pass** (86 in 14 at the base;
  30 new). No warnings. The one known issue is the base's `FixtureTests`.
- Each commit tested alone, its tree exported to scratch: `dfad31b` 97 · `5c62b41` 106 · `83a0e8e` 112 · `6c7f9ab`
  112; after the check, `1fdb5d5` 113 · `2da0b0a` 113 · `0338d73` 114 · `49c5bd9` 115 · `430de0f` 115 (24 suites);
  after the second check, `6277e60` 116 (24 suites). `138822a`, `35023ec` and `ce2099e` are the page only.
- The exit test on the iOS simulator, built and not run: `xcodebuild build-for-testing -scheme SarfQuiz -destination
  'generic/platform=iOS Simulator'` in the package, into scratch, gives `TEST BUILD SUCCEEDED`. With the `#if
  os(macOS)` around the test removed, the build fails: "Exit tests are not available on this platform".
- Files: `unit-files.sh <worktree> c812716` lists 28, every one new, in `Pool/`, `Rules/`, the package's test folder
  or `docs/max/skeletons/`, plus this card. No `wiring:` commit. `git diff c812716..HEAD -- web-prototype ios/Awzan` is
  empty too.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**, with the base's one
  known issue. SarfCore is untouched: `git diff c812716..HEAD -- ios/Packages/SarfCore` is empty.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **110 tests in 9 suites pass**,
  `TEST SUCCEEDED`, at `83a0e8e`, `6c7f9ab`, `35023ec` and again at `ce2099e`. The only warnings are the App Intents
  metadata tool's, and, on the cold first run, one already in `ChartPickersSection.swift:43` (not this unit's). The
  run at `ce2099e` printed no `warning:` line.
- JS untouched. Run anyway: `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**.
- The page's numbers come from scratch runs of the JS, in `$TMPDIR/sprint-skeleton-pool/` (`pools.mjs`,
  `widest.mjs`, `drills.mjs`): the six plans match the spec's table (1,400 · 2,548 · 700 · 2,100 · 300 · 5,396); the
  derived walk gives 141 nouns for each; the widest pool is 537 verbs, 50,978 cells, 137 ms a walk in Node, and 64% of
  its drawn cells meet both requirements. After the check, `round2.mjs` there: the first four verbs of the first-open
  plan are كتب I, كتب II, كتب X, نصر I; the mazīd drill meets its forms as II III IV VI VIII X V VII.
- My own breaks, one at a time, each put back (the checker's gate 2 is separate):

  | break | caught by |
  |---|---|
  | the Voice row takes one chip | `eachRowsSelectionRule` |
  | the doer's reason reworded | `eachRowIsLiveWhileItsOwnFactVaries` |
  | Voice asks nothing of the draw | `eachRowsDrawRequirement` |
  | the iʿrāb row counts voices | `eachRowIsLiveWhileItsOwnFactVaries` |
  | "which form" counts noun kinds | `eachKindIsLiveWhileItsFactVaries` |
  | the meaning rule dropped | `oneRuleForEachKindButTheParseCard`, `everyOtherQuizTypeHasAKind`, `eachKindIsLive…` |
  | other sessions tick nothing | `otherSessionsTickTheirLiveKinds` |
  | a parse card retires nothing | `bothListWhatIsRetiredTheSameWay`, `aRowDroppedForTheSessionSaysSo` |
  | a drawn word's `wordSpec` loses its slot | `itsWordSpecIsTheCellAsKeys` |
  | a derived pool counts its forms as words | `aDerivedNounPoolCountsItsNouns` |
  | a pool's charts are all nine, not the plan's | `itsChartsAreItsPlans` |
  | every row counts as the doer | `aRowCountsAsItsAxis`, `aParseCardTicksItsLiveRows`, `aRowDroppedForTheSessionSaysSo` |
  | *after the check:* `WordPool.conjugation` renamed `service`, the init's label kept | `WordPoolTests` stops building |
  | `RetiredRule.judgementCategory` renamed back to `category` | `RelevanceTests` stops building |
  | `derivedKind` counts chart tenses | `eachKindCountsItsOwnPoolsFacts`, `eachKindIsLiveWhileItsFactVaries` |
  | `QuestionCount` not `Sendable` | `SendableTests` stops building |
  | `DerivedNounSummary.forms` renamed | `WordPoolTests`, `DerivedNounSummaryTests` stop building |
  | *after the second check:* the parse trap returns `.form` instead of stopping | `aParseRuleStopsWhenItsCategoryIsRead` (".failure → .exitCode(0)"), and nothing else |

**Not checked:** no logic exists, so nothing walks, draws, decides or counts. The fixture is a shape on the page: no
dump script and no `plan-pools.json` are written. The walk's cost in Swift is not measured. The 7% miss rate in
decision 9 is arithmetic, not a run. What counting mabnī would do to the six plans (decision 15) is reasoned from the
rule, not run. The setup bar's labels don't exist yet (S4.1). The JS numbers are Node on this Mac, from scratch
scripts. The exit test runs only under `swift test` on the Mac: the iOS simulator has no exit tests, so there it is
compiled out, and the app's scheme doesn't run the package's tests anyway.

## Checker found

*By the checker: first pass at `0be45e6`, second pass at `950deae`, third pass at `b63b901`. The checker changed no
code. Everything below is reported, not fixed.*

### Third pass, at `b63b901`: the final state

`git status --short` was empty before the first break and is empty after the last. Findings 1–9 were closed in the
second pass and stay closed. `6277e60` adds one test and `ce2099e` and `b63b901` change only the page and the card,
so nothing else could have changed.

| # | finding | final state | what I checked |
|---|---|---|---|
| 10 | the parse trap is not pinned | **fixed** | `6277e60` adds `QuestionRuleTests.aParseRuleStopsWhenItsCategoryIsRead`, an exit test inside `#if os(macOS)`. I re-made break 34 (the trap returns `.form`), and this test fails with ".failure → .exitCode(0)". No other test fails. I also tried two more breaks to the same stop (35, 36 below). The page's section e and the card's S3.3 line now tell S3.3 to give each of its three stops an exit test like this one. |
| 11 | *new:* the page says an exit test's closure "can't capture anything" | **open**, low | Below. |
| 12 | *new:* the gates run the tests in debug, so a stop weakened to an assertion passes them | **open**, low, for the owner | Below. |

**11. Low, new: the page overstates what an exit test can't do.** Section e says "The closure can't capture
anything, so it makes its rule or pool itself." On this Swift (6.3.3), an exit test can capture a value that is
`Sendable` and `Codable` through a capture list that names its type. In a scratch copy, `{ [category = category as
QuestionCategory] in _ = QuestionRule(category: category, liveRule: .always).judgementCategory }` builds. It passes
with `.parse` captured and fails with `.produce` captured, so the value really reaches the child process. A bare
`[category]` does not build ("Type of captured value 'category' is ambiguous"). The advice still holds for S3.3,
because `QuestionRule`, `LiveRule`, `WordPool` and `PoolContents` are not `Codable`, so the closure must make them
itself. Only the reason is wrong. One clause would fix it: "it can capture only values that are `Sendable` and
`Codable`, and rules and pools are neither."

**12. Low, new, for the owner: a stop weakened to an assertion passes the gate (break 36).** If
`preconditionFailure(…)` becomes `assertionFailure(…); return .form`, all 116 tests still pass under `swift test`,
because debug builds still trap on an assertion. A release build drops the assertion, so the shipped app would read
a parse rule as Form without stopping. `aParseRuleStopsWhenItsCategoryIsRead` does catch this break in release: in a
scratch copy, `swift test -c release -Xswiftc -enable-testing` fails it with ".failure → .exitCode(0)", and the tip
passes 116 there. So no test is missing. The gap is that `BRIEF.md`'s command runs the tests in debug only, and
that file is a sprint tool, not this unit's. S3.3's three stops have the same exposure. Either the page tells S3.3 to
stop with `preconditionFailure` or `fatalError` and never an assertion, or the gates add a release run.

**Third-pass breaks: 3, one at a time, each put back with `git checkout`.** All three fail a test: 34′ and 35 in the
gate's debug run, and 36 only in a release run (finding 12).

| # | break | caught by |
|---|---|---|
| 34′ | the parse trap returns `.form` instead of stopping (re-made) | `aParseRuleStopsWhenItsCategoryIsRead` (".failure → .exitCode(0)"), and nothing else |
| 35 | the trap also stops for `fromMeaning` | the run stops with the trap's message at `QuestionRule.swift:26` (signal 5) as soon as a test reads `fromMeaning`'s category; `swift test` exits 1 |
| 36 | the trap becomes `assertionFailure(…); return .form` | debug: **nothing**, 116 pass. Release, in a scratch copy: `aParseRuleStopsWhenItsCategoryIsRead` (finding 12) |

**Gates, re-run at `b63b901`**

- SarfQuiz: **116 tests in 24 suites pass**, with the base's one known issue in `FixtureTests`. `6277e60` exported
  to scratch and tested alone from a clean build: 116 in 24 suites, no `warning:` lines. A release run of the same
  tree also passes 116.
- SarfCore: **250 tests in 51 suites pass**, with the base's one known issue.
- App tests with `agent-app-test.sh`, on the agents' simulator: **110 tests in 9 suites, `TEST SUCCEEDED`**, and no
  `warning:` lines.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**.
- `unit-files.sh <worktree> c812716` lists 28 files, all new, as in the second pass. There is no `wiring:` commit.
  `SarfCore`, `web-prototype` and `ios/Awzan` have no diff.
- The card's iOS claim holds. Built in scratch with `xcodebuild build-for-testing -scheme SarfQuiz -destination
  'generic/platform=iOS Simulator'`, the package gives `TEST BUILD SUCCEEDED`. With the `#if os(macOS)` lines
  removed, the build fails: "Exit tests are not available on this platform". The guard is needed, and *Not checked*
  says plainly that the test runs only on the Mac.
- The card's numbers match mine: 116 in 24 suites, 30 new, and the writer's own break row for the trap.

**Checklist items checked on the fix diff:** 2, 17, 18, 19, 20, 21, 22, 24, 25, 27, 28, 29.

**Final verdict.** Finding 10 is fixed: the trap now has a test, and S3.3 is told to write one for each of its
stops. Two low findings are new, and neither blocks. Finding 11 is one wrong reason on the page. Finding 12 is about
how the gates build the tests, which is the owner's call. Every break in this pass fails a test, and break 36 fails
it only in release. Nothing high or medium is open, so the skeleton is ready for the owner's read and to merge.

### Second pass, at `950deae`

`git status --short` was empty before the first break and is empty after the last.

| # | finding | final state | what I checked |
|---|---|---|---|
| 1 | `WordPool.conjugation` not pinned | **fixed** | `1fdb5d5`: `aPoolKeepsTheServiceItsWordsCameFrom` writes تَنْصُرُ through `made.conjugation`. I re-made break 2 (property renamed `service`, init label kept): `WordPoolTests` stops building. |
| 2 | `RetiredRule.category` | **fixed** | `2da0b0a`: now `RetiredRule.judgementCategory`. The page's picture and section d follow it. Renamed back, `RelevanceTests` stops building. |
| 3 | the نصر Form II doc example | **fixed** | `0338d73`: كتب I, كتب II, كتب X, نصر I. `itsVerbsAreInLexiconOrder` checks them against the real lexicon. |
| 4 | rule, pool and plan can disagree | **fixed** | `49c5bd9`: the parse trap has its `CHOICE:` comment, and `eachKindCountsItsOwnPoolsFacts` checks each kind's fact against its quiz type. Section e's S3.3 paragraph now fails loudly in each of the three cases, and the card has a choice row for it. The trap itself has no test yet: see finding 10. |
| 5 | one row, two glossary keys | **fixed** | Decision 4 now has S4.1 write one table by `JudgementCategory`, which the card reads through `JudgementCategory(axis)`. That init exists (`JudgementCategory.swift:24`). The page says no switch exists yet, and the S4.1 line under *Leaves for later* matches. This doesn't change the Question and Answer skeleton: there the row label is still "the glossary, by `axis`", and the key still follows from the axis. |
| 6 | case order changes what a student sees | **fixed** | Decisions 7 and 18 say so, and so does *Needs the owner*. |
| 7 | where the planned files go | **fixed** | Both random sources are planned for `Models/`, in two files. The count is `QuestionCount(of: pool)` in `Rules/QuestionCount+Pool.swift`. It takes the pool alone, as `possibleQuestions(pool)` does (`relevance.js:143`). The S3.1 line says its brief must name `Models/`. |
| 8 | decisions 11–20 have no examples | **fixed** | Each now has its JS, its spec, what is built and what else could be, each with an example. Decision 15 shows يَنْصُرُ as marfūʿ and نَصَرَ and يَنْصُرْنَ as mabnī. Decision 3 shows the JS Voice row. I checked every new citation against the JS and the spec, and all are right: `relevance.js:41, 67, 75, 107, 125, 143`, `word-pool.js:20, 21, 73, 74, 139, 145–148, 155`, `parse-axes.js:45, 73, 84, 103, 106, 123, 133–162`, `derived.js:42, 52, 73, 114, 128–136`, `parse.js:40`, `from-meaning.js:37`, `results.js:18`, `practice-wizard.js:215`, `questions.md:32, 34`, `03-practice.md:92`. |
| 9 | how the tests are grouped | **fixed**, and the leftover helper copy **answered** | `430de0f` gives the two summaries and the count their own test files, and puts the Sendable checks in `SendableTests` with one helper. `RandomSourceTests` keeps its private copy. To check the writer's reason, I made `SendableTests`' helper internal in a scratch copy and got "invalid redeclaration of 'requireSendable'" at `RandomSourceTests.swift:22`. One shared helper therefore needs a change to that file, which is not this unit's. It is logged as a `FUTURE FIX` in the code and under *Leaves for later*. |
| 10 | *new:* the parse trap is not pinned | **open** | Below. |

**10. Low, new: nothing tests that the parse trap stops (gate 2, checklist 2).** I replaced the
`preconditionFailure(…)` in `QuestionRule.judgementCategory` with `return .form`, a silent default, and all 115 tests
still pass. `oneRuleForEachKindButTheParseCard` keeps a parse rule out of the table. But no test checks that such a
rule stops, and stopping is what this unit's new `CHOICE:` comment promises. An exit test would pin it. I tried one
in a scratch copy (Swift 6.3.3): `await #expect(processExitsWith: .failure) { _ = QuestionRule(category: .parse,
liveRule: .always).judgementCategory }`. It passes on the code and fails on the break. S3.3's three fail-loudly cases
will need the same kind of test, and the page's S3.3 paragraph could say so.

**Second-pass breaks: 11, one at a time, each put back with `git checkout`.** 10 failed a test. One did not.

| # | break | caught by |
|---|---|---|
| 2′ | `WordPool.conjugation` renamed `service`, the init's label kept (re-made) | `WordPoolTests` stops building (`aPoolKeepsTheServiceItsWordsCameFrom`) |
| 27 | `derivedKind` counts chart tenses | `eachKindCountsItsOwnPoolsFacts`, `eachKindIsLiveWhileItsFactVaries` |
| 28 | `produce` counts derived-noun forms | `eachKindCountsItsOwnPoolsFacts`, `eachKindIsLiveWhileItsFactVaries` |
| 29 | `RetiredRule.judgementCategory` renamed back to `category` | `RelevanceTests` stops building |
| 30 | `Relevance` not `Sendable` | `SendableTests` stops building |
| 31 | `DerivedNounSummary.derivedNounTypes` renamed `nounTypes` | `DerivedNounSummaryTests` and `WordPoolTests` stop building |
| 32 | the pool keeps its candidates reversed | `aPoolKeepsWhatItWasMadeWith`, `itsVerbsAreInLexiconOrder` |
| 33 | `QuestionCount.words` renamed `cells` | `QuestionCountTests` stops building |
| 34 | the parse trap returns `.form` instead of stopping | **nothing**: finding 10 |

**Gates, re-run at `950deae`**

- SarfQuiz: **115 tests in 24 suites pass**, no warnings. The one known issue is the base's, in `FixtureTests`.
- Each fix commit exported to scratch and tested alone: `1fdb5d5` 113 (20 suites), `2da0b0a` 113 (20), `0338d73`
  114 (20), `49c5bd9` 115 (20), `430de0f` 115 (24). These match the card. `35023ec` and `950deae` change only docs.
- SarfCore: **250 tests in 51 suites pass**.
- App tests with `agent-app-test.sh`, on the agents' simulator: **110 tests in 9 suites, `TEST SUCCEEDED`**, and no
  `warning:` lines.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**.
- `unit-files.sh <worktree> c812716` lists 28 files, all new. Every one is in `Pool/`, `Rules/`, the package's test
  folder or `docs/max/skeletons/`, or is this card. There is no `wiring:` commit. `SarfCore`, `web-prototype` and
  `ios/Awzan` have no diff.
- Every source file's line count matches the page's table.

**Checklist items re-checked on the fix diff:** 2, 11, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28.

**Final verdict.** The skeleton is sound. Findings 1–9 are fixed, and the leftover helper copy in finding 9 is
answered with a `FUTURE FIX`. One small gate-2 gap is still open: no test checks that the parse trap stops (finding
10). One exit test closes it, and I have shown in scratch that such a test works. Nothing here blocks the owner's
read of the page.

### First pass, at `0be45e6`

**Gates, re-run by the checker**

- SarfQuiz: **112 tests in 20 suites pass**, no warnings. The one known issue is `FixtureTests`' own, from the base.
- Each code commit, exported to scratch and tested alone: `dfad31b` 97 (17 suites) · `5c62b41` 106 (19) · `83a0e8e`
  112 (20) · `6c7f9ab` 112 (20). They match the card.
- SarfCore: **250 tests in 51 suites pass**. `git diff c812716..HEAD -- ios/Packages/SarfCore web-prototype ios/Awzan`
  is empty.
- `agent-app-test.sh` on the agents' simulator: **110 tests in 9 suites, `TEST SUCCEEDED`**, no `warning:` lines.
- `smoke.mjs` **502 passed, 0 failed**. `export-content.mjs --check` **up to date**.
- Gate 6 files: `unit-files.sh <worktree> c812716` lists 24 files. All are new, and all sit in `Pool/`, `Rules/`, the
  package's test folder, `docs/max/skeletons/` or this card. There is no `wiring:` commit, and none is needed. This
  matches the brief.
- The page's numbers, re-run with my own scratch scripts on `word-pool.js`, `relevance.js` and `drills.js`:
  - All 24 pools (six plans × four quiz types) give the cells, live and dead rows and possible questions the page
    says. Each derived pool gives 141 nouns and 423 questions.
  - The widest pool is 537 verbs and 50,978 cells. It took 201 ms here and 137 ms on the card; Node's timing varies.
  - The three drills give 1,484 · 2,184 · 11,312 cells, all maʿrūf, so Voice is dead in each. The drills point
    under *Needs the owner* is right.
- Against the JS, item by item: both registries' order, every `select`, every reason string
  (`parse-axes.js:80, 92, 102, 135, 167`, `relevance.js:47, 53, 59`), and which rows constrain the draw
  (`requiresDraw` is on voice and doer only). All match. The page's line counts match every file. I spot-checked
  about 40 citations to the JS, the spec and the plan, and they are right.

**Gate 2: 26 breaks, one at a time, each put back with `git checkout`.** 25 failed a test. One did not. Nothing in
the unit is `Codable` or has a raw value, so there were no saved keys or raw values to break.

| # | break | caught by |
|---|---|---|
| 1 | `ChartCellSummary.pronounSlots` renamed `slots` | `WordPoolTests` stops building |
| 2 | `WordPool.conjugation` renamed `service`, the init's label kept | **nothing**: finding 1 |
| 3 | `RetirementReason.noWordFitsEveryRow` dropped | `RelevanceTests` stops building |
| 4 | the Voice row moved above Iʿrāb | `theFiveRowsInCardOrder`, `eachRowIsLiveWhileItsOwnFactVaries`, `eachRowsDrawRequirement` |
| 5 | Tense takes many | `eachRowsSelectionRule` |
| 6 | Iʿrāb takes one | `eachRowsSelectionRule` |
| 7 | the doer's reason reworded | `eachRowIsLiveWhileItsOwnFactVaries` |
| 8 | Iʿrāb counts tenses | `eachRowIsLiveWhileItsOwnFactVaries` |
| 9 | Voice and the doer swap draw requirements | `eachRowsDrawRequirement` |
| 10 | every row counts as Tense | `aRowCountsAsItsAxis`, `aParseCardTicksItsLiveRows`, `aRowDroppedForTheSessionSaysSo` |
| 11 | `derivedForm` counts noun kinds | `eachKindIsLiveWhileItsFactVaries` |
| 12 | `produce` is live only while forms vary | `eachKindIsLiveWhileItsFactVaries` |
| 13 | the `derivedKind` rule dropped | `oneRuleForEachKindButTheParseCard`, `eachKindIsLiveWhileItsFactVaries`, `otherSessionsTickTheirLiveKinds`, `bothListWhatIsRetiredTheSameWay` |
| 14 | every kind counts as `produce` | `aKindCountsAsItsCategory`, `otherSessionsTickTheirLiveKinds` |
| 15 | a derived pool counts its forms | `aDerivedNounPoolCountsItsNouns` |
| 16 | a chart pool counts its pronoun slots | `aChartCellPoolCountsItsCells` |
| 17 | `charts` drops the plan's last chart | `itsChartsAreItsPlans` |
| 18 | `wordSpec` is always Form II | `itsWordSpecIsTheCellAsKeys` |
| 19 | `DrawnWord.conjugationSpec` renamed `spec` | `DrawnWordTests` stops building |
| 20 | `DerivedNoun.derivedNounType` renamed `nounType` | `DerivedNounTests` stops building |
| 21 | `RetiredRule.category` renamed | `RelevanceTests` stops building |
| 22 | `Relevance.parseCard`'s `retired:` label renamed `dead:` | `RelevanceTests` stops building |
| 23 | a parse card ticks Form for every live row | `aParseCardTicksItsLiveRows`, `aRowDroppedForTheSessionSaysSo` |
| 24 | another session loses its first retired kind | `bothListWhatIsRetiredTheSameWay` |
| 25 | `QuestionCount` not `Sendable` | `everyRuleValueCanBeHandedToAnotherThread` stops building |
| 26 | `DrawnWord` not `Sendable` | `everyPoolValueCanBeHandedToAnotherThread` stops building |

**Findings, most important first**

1. **Medium: one stored field is not pinned (gate 2).** Break 2 renamed `WordPool.conjugation` and kept the init's
   label, and all 112 tests still pass. Section c of the page says the tests read every stored field by name, and
   section d traces this field to questions 1, 5 and 7. No test reads `pool.conjugation`. One line in
   `aPoolKeepsWhatItWasMadeWith` would pin it, for example conjugating the drawn sample through `made.conjugation`.
2. **Medium: `RetiredRule.category` is a `JudgementCategory` (checklist 16).** Beside it, `QuestionRule.category` and
   `Question.category` are `QuestionCategory`, and both rule types call their `JudgementCategory` `judgementCategory`.
   So `retired.map(\.category)` and `QuestionRule.all.map(\.category)` give two different types under one name.
   `RetiredRule.judgementCategory` would follow its type. Nothing is saved, so it is a rename now and a sweep later.
3. **Low: a wrong doc example.** `WordPool.swift:12` says "50 verbs: نصر in Form I, نصر in Form II, …". نصر has no
   Form II in the lexicon; its forms are I, III, VI, VIII and X. The first candidates are كتب I, كتب II, كتب X, نصر I.
4. **Low: three facts must agree, and S3.3 is not told what to do when they don't.** They are `plan.quizType`, the
   `PoolContents` case, and the family of each rule's `LiveRule`.
   - The types allow `QuestionRule(category: .derivedKind, liveRule: .whileChartCellsVary(.tenses, …))`. Break 12
     put a chart-cell rule on `produce`, and it compiled.
   - The internal init allows a derived plan with `.chartCells` contents.
   - Decision 2 says asking a derived pool for its tenses "can't be written". At the rule level it can. The JS answers
     0, so the kind is dead.
   - `QuestionRule(category: .parse, …)` is the same kind of case. It builds, and traps only when `judgementCategory`
     is read. That trap has no `CHOICE:` comment and no row on the card.
   - S3.3's paragraph should say which way each goes. I would fail loudly. Today's rows are pinned exactly, so nothing
     is wrong yet.
5. **Low: one row, two glossary keys.** The Question and Answer skeleton keys the card's row label by `ParseAxis` (its
   section d: "row `label` … the glossary, by `axis`"). This page keys the setup bar's, Results' and Home's labels by
   `JudgementCategory`. Decision 4's "a row has one label on all three screens" holds only if S4.1 writes one table
   and reads the other through `JudgementCategory(axis)`. The S4.1 line under *Leaves for later* should say so. Also,
   decision 4 says the glossary "names `JudgementCategory` in a `switch` with no default" as if that switch exists. It
   does not yet.
6. **Low: case order changes what a student sees (decisions 7 and 18).** The page says the JS's met order is case
   order for the six standard plans. That is true, but the orders differ elsewhere. The JS's mazīd drill meets its
   forms as II III IV VI VIII X V VII, and its Form row shows them in that order. Swift's will show II to X. That is
   probably better, but it is a change a student sees, not only a fix for seeding. The fixture compares sets, so it
   won't catch it. Decision 18 could say this in one line.
7. **Low: where the planned files go (checklist 11, and "shared data gets its own home").**
   - Section e puts `SeededRandomSource` in `Pool/`, and puts `extension SystemRandomNumberGenerator: RandomSource {}`
     in the same file. Both serve every builder, shuffle and preview, and `RandomSource` itself is in `Models/`.
   - `possibleQuestions(in:relevance:)` is a free function in `Relevance+Decide.swift`. It takes a pool and a
     relevance that must come from the same pool. The JS works out the relevance inside.
8. **Low: decisions 11–20 have no examples.** The brief asks for each decision's JS way and spec way, with an example
   of each. The table gives *Built · Instead · Why* only. Decision 15 is under *Needs the owner* and needs an example
   most. In the first-open plan, يَنْصُرُ is marfūʿ and نَصَرَ is mabnī: two answers in one pool, yet Iʿrāb retires.
   Decision 3's JS side shows no row either.
9. **Low: tests (checklists 8 and 24).** `ChartCellSummary`, `DerivedNounSummary` and `QuestionCount` are tested
   inside `WordPoolTests` and `RelevanceTests`, not in files of their own. `requireSendable` is now written three
   times: in `RandomSourceTests`, `WordPoolTests` and `RelevanceTests`. The Question and Answer unit grouped its tests
   the same way.

**Confirmed, not findings.** The drills' Voice point and decision 15 under *Needs the owner* are both real. The
comment at `drills.js:51` ("both always have a voice pair to flip to") is stale in the JS too. Decision 9's 7% is
(30/31)^80 = 7.3%.

**Checklist items checked:** 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27,
28, 29, 30, 31. Items 9, 13 and 15 don't apply: the unit has no grammar file, no view and no Practice screen.

**First-pass verdict.** Nothing blocks the owner's read of the page. Before anyone builds on it, finding 1 needs a test (gate 2),
and finding 2 is a rename to make while it is still cheap.

## Wiring

None. New folders under `Sources/SarfQuiz` are picked up by the package as they are.

## Leaves for later

- **S3.1:** the walk, the draw and `DrawRequirement.isMet`, `derivedNouns(of:)`, the two random sources (in `Models/`,
  beside `RandomSource`, so S3.1's brief must name that folder too), the dump script with `plan-pools.json` and its
  test; and the widest pool's build time on the agents' simulator, on its card.
- **S3.2:** `ParseAxisRule.row(for:in:using:)`, and its property tests (page, last section). It needs
  `PronounSlot.mudariEndingClass` public first. The Form row shows every form in the pool, as the JS, until you decide
  on the spec's cap of four.
- **S3.3:** `Relevance(of:droppedForSession:)` and `QuestionCount(of:)`. A rule, a pool and its plan that disagree
  stop with a `preconditionFailure` (page §e lists the three cases). Each stop gets an exit test, written as
  `aParseRuleStopsWhenItsCategoryIsRead` is. The first needs a way to hand relevance a wrong rule, since
  `QuestionRule.all` is fixed.
- **The quiz run's skeleton:** when to give up on a draw, and which row to drop (default in decision 9); the quiz
  bar's words for `.noWordFitsEveryRow`.
- **The live recount's skeleton:** whether a replaced walk stops early, from S3.1's number.
- **S4.1:** one label table, a `switch` over every `JudgementCategory` with no default. The parse card's row labels
  read it through `JudgementCategory(axis)`, so a row has one label on every screen. The doer's is "Who the doer can
  be" in the spec and "Who the doer is" in the JS and `01-home.md:67`.
- **S4.9:** the drills' Voice, above, once you decide.
- **S3's exit:** the walkthrough of relevance, the pool and dispatch beside their Swift (`IOS_PORT_PLAN.md:401`).
- **`FUTURE FIX, one requireSendable`** in `SendableTests.swift`: `RandomSourceTests` has its own private copy. Make
  one internal and drop the other, in one change to both files. `RandomSourceTests` is not this unit's.
