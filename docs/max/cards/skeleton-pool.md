# skeleton-pool · the pool, axes and rules skeleton

*Branch `u/skeleton-pool` · base `c812716` · kind: Skeleton · merged at `<commit>` (filled in at merge)*

## Needs the owner

- **Read the page's ten decisions** before S3.1 starts. Decisions 3 (rows are values, not closures), 4 (the setup
  bar's one shape: a category and a reason) and 9 (dropping a row for the session) shape the most code after them.
- **Decision 1(c).** The derived nouns a verb makes would sit most truly in SarfCore, beside `derivedNoun`. The default
  puts them on `ConjugationService` from SarfQuiz, because this unit can't add a SarfCore file. Say if you want SarfCore.
- **S3.2 needs `PronounSlot.mudariEndingClass` public** (its `FUTURE FIX` in `SharedGrammar.swift`, a shared file) for
  the iʿrāb row's mabnī answer.
- **The Home drills never ask Voice.** Their charts are maʿrūf only (`drills.js:52`), so Voice retires in every drill.
  `drills.js:91–93` and `questions.md:188–190` say drills flip half their words to the majhūl. Which is right?
- **Decision 15.** The iʿrāb row counts the pool's moods, not mabnī, so the first-open plan retires it though its
  words are marfūʿ or mabnī. Ported as the JS and the spec's table have it.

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
| `Tests/…/WordPoolTests`, `DrawnWordTests`, `DerivedNounTests` | every pool field by name; `Sendable` | |
| `Tests/…/ParseAxisRuleTests`, `QuestionRuleTests` | every row, against the JS | |
| `Tests/…/RelevanceTests` | one shape for both kinds of session; `Sendable` | |
| `docs/max/skeletons/pool-axes-and-rules.md` | the reading page | you, S3.1–3.3 |

## Read these first

1. **The page, section f**: ten decisions, then ten smaller ones in a table.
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
| The label is the glossary's, by `JudgementCategory`; the reason is the rule's | both on the row, as the JS; both in the glossary | yes — S3.3, S4.1, S5.5, S6.1, S7.4 | `LiveRule`, `Relevance` |
| Relevance decides only; dispatch picks the builder in a switch | a builder on each rule, as the JS; a table of builders | yes — S4.6 | `QuestionRule` |
| The pool is a `Sendable` value made by a plain synchronous init, with no playable types | an actor; an `async` build that can be cancelled; `playableTypes`, as the JS | yes — S3.1, S5.2 | `WordPool`, decision 6 |
| The seeded source is SplitMix64, public in SarfQuiz; every set is read in case order | a test-only source; GameplayKit | yes — S3.1, every test that draws | page §e, decision 7 |
| The fixture: six plans × four quiz types, the JS's own names, with the roots hash | six parse plans only; also the widest pool | yes — S3.1 | decision 8 |
| The draw takes its requirements as a list; relevance takes the rows dropped for the session | the run filters rows itself; the draw reports each refusal | yes — S3.1, S3.3, S4.7 | `DrawRequirement`, `RetirementReason` |
| The count carries its unit | an `Int`, with the bar reading the quiz type, as the JS | yes — S3.3, S5.5 | `QuestionCount` |
| Decisions 11–20 in the page's table: the service on the pool, charts off the plan, no `fromCharts`, no `parse` rule, iʿrāb doesn't count mabnī, no `RootInForm` init, the derived builders draw their own verb, case order, `conjugationSpec`, an internal init | as each row says | yes — S3.1–3.3, S4.4 | page §f |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **112 tests in 20 suites pass** (86 in 14 at the base;
  26 new). No warnings.
- Each commit tested alone, its tree exported to scratch: `dfad31b` 97 · `5c62b41` 106 · `83a0e8e` 112 · `6c7f9ab`
  112. `138822a` is the page only.
- Files: every one the unit changed is new, in `Pool/`, `Rules/`, the package's test folder or `docs/max/skeletons/`,
  plus this card. `git diff c812716..HEAD -- web-prototype` is empty too.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**. SarfCore is
  untouched: `git diff c812716..HEAD -- ios/Packages/SarfCore` is empty.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **110 tests in 9 suites pass**,
  `TEST SUCCEEDED`, at `83a0e8e` and again at `6c7f9ab`. The only warnings are the App Intents metadata tool's, and,
  on the cold first run, one already in `ChartPickersSection.swift:43` (not this unit's).
- JS untouched. Run anyway: `smoke.mjs` **502 passed, 0 failed**; `export-content.mjs --check` **up to date**.
- The page's numbers come from scratch runs of the JS, in `$TMPDIR/sprint-skeleton-pool/` (`pools.mjs`,
  `widest.mjs`, `drills.mjs`): the six plans match the spec's table (1,400 · 2,548 · 700 · 2,100 · 300 · 5,396); the
  derived walk gives 141 nouns for each; the widest pool is 537 verbs, 50,978 cells, 137 ms a walk in Node, and 64% of
  its drawn cells meet both requirements.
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

**Not checked:** no logic exists, so nothing walks, draws, decides or counts. The fixture is a shape on the page: no
dump script and no `plan-pools.json` are written. The walk's cost in Swift is not measured. The 7% miss rate in
decision 9 is arithmetic, not a run. The setup bar's labels don't exist yet (S4.1). The JS numbers are Node on this
Mac, from scratch scripts.

## Checker found

*Written by the checker.*

## Wiring

None. New folders under `Sources/SarfQuiz` are picked up by the package as they are.

## Leaves for later

- **S3.1:** the walk, the draw and `DrawRequirement.isMet`, `derivedNouns(of:)`, the two random sources, the dump
  script with `plan-pools.json` and its test; and the widest pool's build time on the agents' simulator, on its card.
- **S3.2:** `ParseAxisRule.row(for:in:using:)`, and its property tests (page, last section). It needs
  `PronounSlot.mudariEndingClass` public first.
- **S3.3:** `Relevance(of:droppedForSession:)` and `possibleQuestions(in:relevance:)`.
- **The quiz run's skeleton:** when to give up on a draw, and which row to drop (default in decision 9); the quiz
  bar's words for `.noWordFitsEveryRow`.
- **The live recount's skeleton:** whether a replaced walk stops early, from S3.1's number.
- **S4.1:** a label for every `JudgementCategory`; the doer's is "Who the doer can be" in the spec and "Who the doer
  is" in the JS and `01-home.md:67`.
- **S4.9:** the drills' Voice, above, once you decide.
- **S3's exit:** the walkthrough of relevance, the pool and dispatch beside their Swift (`IOS_PORT_PLAN.md:401`).
- No `FUTURE FIX` added.
