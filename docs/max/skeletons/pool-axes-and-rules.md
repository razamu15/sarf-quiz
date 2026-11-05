# Skeleton · Pool, axes and rules

*The words a plan admits, the rows of the parse card, and the rules that decide what a session asks. It is the random
core of the quiz, and it runs off the main thread. Nothing here is saved.*
*The Swift is in `ios/Packages/SarfQuiz/Sources/SarfQuiz/Pool/` and `Rules/`. It holds no logic. S3.1–3.3 fill it.*

**How to read it.** Section f, the decisions, is what needs you. Decisions 3, 4 and 9 shape the most code after
them. Sections a and d are the proof that every field is needed. Paths below are short: `parse-axes.js` is
`web-prototype/js/quiz/parse-axes.js`, `parse.js` is `web-prototype/js/quiz/builders/parse.js`, `03-practice.md` is
`product-spec/screens/03-practice.md`, and so on.

---

## a · What asks these types

Every question a consumer asks of the pool or the rules. **have**: the JS answers it today. **new**: the spec or the
plan asks and the JS does not. Section d traces each field back to these numbers.

### The four builders

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Draw one word at random: its chart, its slot, the word. | have | `word-pool.js:139`, `produce.js:36`, `relevance.js:67`, `:75` | `WordPool.draw(meeting:using:)` → `DrawnWord` |
| 2 | Which word was drawn, as keys, for the question? | have | `produce.js:40`, `from-meaning.js:87`, `parse.js:69` | `DrawnWord.wordSpec` |
| 3 | The drawn word's root and form, for its gloss and citation. | have | `produce.js:37`, `parse.js:76`, `:110` | `DrawnWord.conjugationSpec` |
| 4 | Which charts can wrong options come from? | have | `from-meaning.js:50`, `:61`, `relevance.js:76` | `WordPool.charts` |
| 5 | Conjugate another cell of the same verb: a wrong option, or the drawn cell in another voice or mood. | have | `from-meaning.js:64`, `parse-axes.js:127`, `:147` | `WordPool.conjugation` |
| 6 | Which verbs can a derived-noun question come from? | have | `derived.js:130` | `WordPool.candidates` |
| 7 | Which derived nouns does this verb make? | have | `derived.js:39`, `:71`, `:92` | `ConjugationService.derivedNouns(of:)` → `[DerivedNoun]` |
| 8 | Which rows does the card ask, in order, and does each take one chip or many? | have | `parse.js:52–58`, `parse-axes.js:79–166` | `Relevance.parseCard(live:)`, `ParseAxisRule.selectionRule` |
| 9 | What must the drawn word have, so that every live row can be asked of it? | have | `parse.js:39–40`, `parse-axes.js:158`, `:198` | `ParseAxisRule.drawRequirement`, `DrawRequirement` |
| 10 | Which forms, tenses, moods and voices does the pool hold, for the chips? | have | `parse-axes.js:84`, `:94`, `:106`, `:137` | `ChartCellSummary` |
| 11 | Which moods can be right: only the ones the pool holds. | have | `parse-axes.js:126` | `ChartCellSummary.moods` |
| 12 | Where do the random picks come from? | new | `IOS_PORT_PLAN.md:246` | `RandomSource` (the Question and Answer skeleton); the app's and a seeded one, beside it, in section e |

### Dispatch

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 13 | Is this a parse session? | have | `relevance.js:82` | `WordPool.plan.quizType`, and which case `Relevance` is |
| 14 | Which kinds of question are live, to pick one at random? | have | `relevance.js:96`, `:125` | `Relevance.questionKinds(live:)` |
| 15 | Which builder makes a live kind? | have, on the rule | `relevance.js:48`, `:67`, `:74` | dispatch's own `switch` over `QuestionRule.category`; not here |
| | | new, decide only | `IOS_PORT_PLAN.md:248` | |

### The setup bar and the live recount

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 16 | How many words, or questions, does this setup give? | have | `relevance.js:143–147`, `03-practice.md:58`, `:78–82` | `QuestionCount(of: pool)` |
| 17 | Say *words* for a parse session, *questions* otherwise. | have, by the screen | `practice-classic.js:157`, `03-practice.md:84–86` | `QuestionCount.words` or `.questions` |
| 18 | Which rows or kinds are asked: the ticks. | have | `practice-classic.js:137`, `03-practice.md:59` | `Relevance.liveCategories` |
| 19 | Which are retired, and why: one line each. | have | `practice-classic.js:139`, `03-practice.md:60–61` | `Relevance.retired` → `RetiredRule` |
| 20 | What does each one say? | have, the row's `label` and `reason` | `practice-classic.js:137–139`, `03-practice.md:72` | the label: the glossary, by `JudgementCategory`. The reason: its `LiveRule`'s own sentence |
| 21 | Is nothing live? | have | `practice-classic.js:138`, `03-practice.md:76`, `:174` | `liveCategories.isEmpty` |
| 22 | Make the pool off the main thread, on every chip tap. | new | `03-practice.md:170`, `platform.md:63` | `WordPool` is `Sendable`; its build is a plain synchronous init |

### The drills

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 23 | Can this preset give any words? | have | `drills.js:76–77` | `WordPool.wordCount` |
| 24 | Five words, one card each, from one pool. | have | `drills.js:95–108` | dispatch, from a pool made once |

### Results and Home: the rule labels

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 25 | What is each category called in *By question*? | have | `results.js:17–19`, `05-results.md:49`, `:55` | the glossary, by `JudgementCategory`; not the rules |
| 26 | What is the weakest question called? | have | `01-home.md:67` | the same |
| 27 | Is it the label the setup bar prints for that row? | have, both read the registries | `results.js:17`, `practice-wizard.js:215` | yes: one key, `ParseAxisRule.judgementCategory` and `QuestionRule.judgementCategory` |

### The quiz run

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 28 | The joint draw found no word: draw again without one row's requirement. | new | `parse.js:41–48`, `PARSE_CARD_PLAN_v1.md:293` | the draw takes its requirements as a list |
| 29 | Which row imposed which requirement? | have | `parse.js:39` | `ParseAxisRule.drawRequirement` |
| 30 | Drop that row for the rest of the session, and say so. | new | `PARSE_CARD_PLAN_v1.md:293`, `questions.md:80–81`, `MAX_UTILISATION_PLAN.md` Appendix B | `Relevance(of:droppedForSession:)`, `RetirementReason.noWordFitsEveryRow` |
| 31 | Which plan is this session running, for *Same setup again*? | have | `relevance.js:96`, `quiz-run.js:59` | `WordPool.plan` |

### The parity gate

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 32 | For the six standard plans: how many words, which values, which rows live and retired? | new | `IOS_PORT_PLAN.md:398–399`, sprint gate 3 | `wordCount`, `PoolContents`, `Relevance`, against the fixture in decision 8 |

---

## b · The types, and how they connect

```
 QuizPlan ──▶ WordPool(plan:lexicon:conjugation:)                  one walk, off the main thread
              ├ plan          QuizPlan
              ├ candidates    [RootInForm]          LexiconService.candidates, Form IX left out
              ├ contents      PoolContents
              │   ├ .chartCells(ChartCellSummary)        identify · produce · fromMeaning
              │   │       count · forms · tenses · moods · voices · pronounSlots
              │   └ .derivedNouns(DerivedNounSummary)    derived
              │           count · derivedNounTypes · forms
              ├ conjugation   ConjugationService    the one every word came from     (internal)
              ├ charts        (read off the plan)
              └ wordCount     (read off the contents)
                  │
                  ├─ draw(meeting: [DrawRequirement], using:) ──▶ DrawnWord
                  │      oppositeVoiceExists · anotherSlotIsSpeltDifferently      conjugationSpec · slot · word
                  │                                                                 └ wordSpec ─▶ Question.wordSpec
                  └─ conjugation.derivedNouns(of: RootInForm) ──▶ [DerivedNoun]   derivedNounType · word

 The rules                                            rows of values, no closures
   ParseAxisRule.all   axis · selectionRule · liveRule · drawRequirement?     five rows, card order
   QuestionRule.all    category · liveRule                                     five rows, no parse
       LiveRule   .always
                  .whileChartCellsVary(ChartCellFact, reason)       forms · tenses · moods · voices · pronounSlots
                  .whileDerivedNounsVary(DerivedNounFact, reason)   derivedNounTypes · forms
       each row's judgementCategory ─▶ JudgementCategory           the one key for every label

 Relevance(of: pool, droppedForSession:)              decides, builds nothing
   ├ .parseCard(live: [ParseAxisRule], retired: [RetiredRule])
   └ .questionKinds(live: [QuestionRule], retired: [RetiredRule])
        liveCategories ─▶ [JudgementCategory]          the setup bar's ticks
        retired        ─▶ RetiredRule   judgementCategory · reason: RetirementReason
                                          .fewerThanTwoAnswers(sentence) · .noWordFitsEveryRow
 QuestionCount(of: pool)                              .words(n) · .questions(n)   works out relevance itself

 Who calls whom
   setup bar      ─▶ WordPool(…) off the main thread ─▶ Relevance ─▶ liveCategories, retired, QuestionCount
   dispatch       ─▶ Relevance: .parseCard → the parse builder · .questionKinds → one kind at random → its builder
   parse builder  ─▶ live rows' drawRequirement ─▶ pool.draw(meeting:) ─▶ each row's row(for:in:using:) ─▶ AxisRow
   quiz run       ─▶ pool.draw with one requirement left out ─▶ Relevance(of:droppedForSession:)
   Results, Home  ─▶ the glossary, by JudgementCategory
```

The first-open Practice plan, as these types hold it. Sound verbs, forms I, II and X, māḍī and muḍāriʿ, maʿrūf,
marfūʿ, parsed:

```
 WordPool
   candidates  50 verbs
   contents    .chartCells(count: 1400, forms: I II X, tenses: madi mudari, moods: raf,
                           voices: malum, pronounSlots: all 14)
 Relevance.parseCard
   live        form · tense · doer
   retired     mood   .fewerThanTwoAnswers("iʿrāb needs the muḍāriʿ in more than one state")
               voice  .fewerThanTwoAnswers("only one voice reachable")
 QuestionCount .words(1400)                       "≈ 1,400 words"
```

---

## c · The files

One type per file. Lines are the file's whole length.

| file | owns | lines |
|---|---|---|
| `Pool/WordPool.swift` | the words a plan admits: plan, verbs, contents, the service; charts and word count read off them | 61 |
| `Pool/PoolContents.swift` | chart cells, or derived nouns | 15 |
| `Pool/ChartCellSummary.swift` | how many real cells, and every value each fact takes | 28 |
| `Pool/DerivedNounSummary.swift` | how many derived nouns, which kinds, which forms | 23 |
| `Pool/DrawnWord.swift` | one drawn cell and its word; its `WordSpec` | 28 |
| `Pool/DrawRequirement.swift` | what a drawn word must have for a row to be asked | 21 |
| `Pool/DerivedNoun.swift` | one derived noun: its type and its word | 15 |
| `Rules/ChartCellFact.swift` | which chart-cell fact a rule counts | 11 |
| `Rules/DerivedNounFact.swift` | which derived-noun fact a rule counts | 11 |
| `Rules/LiveRule.swift` | always, or live while a fact varies, with the reason | 23 |
| `Rules/ParseAxisRule.swift` | the five parse rows, as values, in card order | 66 |
| `Rules/QuestionRule.swift` | the five other kinds, as values | 52 |
| `Rules/Relevance.swift` | live and retired, one case per kind of session; the setup bar's one shape | 46 |
| `Rules/RetiredRule.swift` | one retired row or kind: its category and why | 13 |
| `Rules/RetirementReason.swift` | the pool's reason, or the session's | 18 |
| `Rules/QuestionCount.swift` | words or questions, and how many | 16 |

Tests, in `Tests/SarfQuizTests/`. Nothing in these folders is saved, so there is no raw value or saved key to pin.
Instead the tests make every type by its memberwise init and read each stored field by name, so a rename stops them
building, and they pin every row of both registries against the JS:

- `WordPoolTests`: a pool keeps what it was made with, its service included; its verbs are in lexicon order; its
  charts are its plan's; its word count is its cells' or its nouns'.
- `ChartCellSummaryTests`, `DerivedNounSummaryTests`: each summary's fields.
- `DrawnWordTests`: a drawn word's fields; the sample is a real cell; its `wordSpec` is the cell as keys, bāb included.
- `DerivedNounTests`: a noun's type and word, checked against the service.
- `ParseAxisRuleTests`: the five rows in card order; each one's selection rule, live rule with its reason word for
  word, and draw requirement; each counts as its own axis.
- `QuestionRuleTests`: one rule per kind but parse; each one's live rule and reason; each counts only its own pool's
  facts; each counts as its own category; a rule for parse stops when its category is read (an exit test, so it runs
  under `swift test` on the Mac only).
- `RelevanceTests`: a parse card and another session tick and retire in the same shape; a row dropped for the session
  says so.
- `QuestionCountTests`: a count carries its unit.
- `SendableTests`: every pool value and every rule value is `Sendable`.

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `WordPool` | `plan` | 13, 31 |
| | `candidates` | 6 |
| | `contents` | 10, 11, 32 |
| | `conjugation` | 1, 5, 7 |
| | `charts` *(read off the plan)* | 4 |
| | `wordCount` *(read off the contents)* | 16, 23, 32 |
| `PoolContents` | `.chartCells` | 10, 11, 18 |
| | `.derivedNouns` | 14, 18 |
| `ChartCellSummary` | `count` | 16, 23 |
| | `forms` · `tenses` · `voices` | 10, 18, 19 |
| | `moods` | 10, 11, 18, 19 |
| | `pronounSlots` | 18, 19 |
| `DerivedNounSummary` | `count` | 16 |
| | `derivedNounTypes` · `forms` | 14, 18, 19 |
| `DrawnWord` | `conjugationSpec` | 3, 5 |
| | `slot` · `word` | 1 |
| | `wordSpec` *(read off the cell)* | 2 |
| `DrawRequirement` | each case | 9, 28 |
| `DerivedNoun` | `derivedNounType` · `word` | 7 |
| `ChartCellFact` · `DerivedNounFact` | each case | 18, 19 |
| `LiveRule` | `.always` | 14, 18 |
| | `.whileChartCellsVary(_, reason:)` · `.whileDerivedNounsVary(_, reason:)` | 18, 19, 20 |
| `ParseAxisRule` | `axis` | 8 |
| | `selectionRule` | 8 |
| | `liveRule` | 18, 19, 20 |
| | `drawRequirement` | 9, 29 |
| | `judgementCategory` *(read off the axis)* | 18, 20, 27 |
| `QuestionRule` | `category` | 14, 15 |
| | `liveRule` | 18, 19, 20 |
| | `judgementCategory` *(read off the category)* | 18, 20, 27 |
| `Relevance` | `.parseCard(live:)` | 8, 13 |
| | `.questionKinds(live:)` | 13, 14 |
| | `retired` | 19, 30 |
| | `liveCategories` *(read off the live rows)* | 18, 21 |
| `RetiredRule` | `judgementCategory` | 19, 25 |
| | `reason` | 19, 30 |
| `RetirementReason` | `.fewerThanTwoAnswers` | 19, 20 |
| | `.noWordFitsEveryRow` | 30 |
| `QuestionCount` | `.words` · `.questions` | 16, 17 |

**What the JS has that is not here**, because no question above needs it:

| JS | why it went | the question it served now reads |
|---|---|---|
| `pool.cells` | it counts derived nouns in a derived pool | 16, 23: `wordCount` |
| `varies`, seven sets in one object | each kind of pool has its own facts | 10: `PoolContents` |
| `varies.slots`, `derivedKinds`, `derivedForms` | named after their types; each summary has its own `forms` | 10, 18 |
| `pool.charts`, stored | read off the plan | 4: `charts` |
| `draw(fromCharts, …)` | no caller narrows the charts | 1: the pool's charts |
| `draw`'s `requires` closure | a list of named requirements | 9, 28: `DrawRequirement` |
| `wordPool(plan, playableTypes)` | the plan already holds playable types, and an empty axis admits nothing | 22: decision 6 |
| an axis's or a rule's `label` | the glossary names every category | 20, 25: by `JudgementCategory` |
| an axis's `options` and `correctKeys` | S3.2's `row(for:in:using:)`, one case per axis | 8, 10, 11 |
| an axis's or a rule's `distinctAnswers` | a fact named by the row, counted by relevance | 18, 19: `LiveRule` |
| a rule's `build` | dispatch picks the builder | 15 |
| a rule's `quizType` | read off its category | 14: `QuestionCategory.quizType` |
| the `parse` rule, `always: true` | relevance never reads it; a parse session's rows are the axes | 13 |
| `PARSE_AXIS_IDS`, `axisById` | `ParseAxis.allCases`; `ParseAxisRule.all` is in card order | 8 |

---

## e · What the next units fill

Signatures only. Each line says which unit writes it.

**S3.1 · the pool.**

```swift
// Pool/WordPool+Walk.swift
extension WordPool {
    /// Every word a plan admits, found in one walk: the real chart cells, or for the
    /// derived-noun quiz the derived nouns, with how many and which values they take.
    /// Used by: the live recount, starting a quiz, the drills.
    public init(plan: QuizPlan, lexicon: LexiconService, conjugation: ConjugationService)
}
```
The verbs are `lexicon.candidates(types: plan.verbTypes, forms: plan.forms)`, less any form that does not conjugate.
For `.derived`, each verb's `derivedNouns(of:)` adds to the count, the kinds and, if it has any, its form. For every
other quiz type, each verb × each of `plan.charts` × each slot of the chart's tense adds a cell when the service
writes a word there. A literal port of `word-pool.js:73–117`.

```swift
// Pool/WordPool+Draw.swift
extension WordPool {
    /// One real chart cell at random that meets every requirement, or nil when 80 tries find none.
    /// A try picks a verb, then a chart, then a slot.
    /// Used by: the produce, from-meaning and parse builders; the quiz run, when it draws again.
    func draw(meeting requirements: [DrawRequirement], using random: inout some RandomSource) -> DrawnWord?
}

// Pool/DrawRequirement+Check.swift
extension DrawRequirement {
    /// Whether the drawn word meets it. نَصَرَ meets oppositeVoiceExists: نُصِرَ exists. خَرَجَ does not.
    /// Used by: WordPool.draw.
    func isMet(by drawn: DrawnWord, conjugation: ConjugationService) -> Bool
}
```
An amr has no opposite voice: `ChartShape` refuses a passive command, so the check is false.

```swift
// Pool/ConjugationService+DerivedNouns.swift
extension ConjugationService {
    /// Every derived noun this verb makes, in type order.  كتب, Form I → كَاتِب · مَكْتُوب · كِتَابَة
    /// Used by: the pool's walk for the derived-noun quiz, the three derived-noun builders.
    func derivedNouns(of verb: RootInForm) -> [DerivedNoun]
}

// Models/SystemRandomNumberGenerator+RandomSource.swift
extension SystemRandomNumberGenerator: RandomSource {}      // the app's source

// Models/SeededRandomSource.swift
/// The same numbers for the same seed, every run.  Used by: tests, SwiftUI previews.
public struct SeededRandomSource: RandomSource {
    public init(seed: UInt64)
    public mutating func next() -> UInt64                    // SplitMix64
}
```
The two sources sit in `Models/` beside `RandomSource`, not in `Pool/`: every builder, shuffle and preview takes one,
not only the draw. S3.1 also writes the dump script and `plan-pools.json` (decision 8), and the test that reads it.

**S3.2 · the parse rows.**

```swift
// Rules/ParseAxisRule+Row.swift
extension ParseAxisRule {
    /// This row asked of one drawn word: its chips in order, each right or not.
    /// Used by: the parse builder, once for each live row.
    func row(for drawn: DrawnWord, in pool: WordPool, using random: inout some RandomSource) -> AxisRow
}
```
One case per axis, as `parse-axes.js:79–202`: Form and Tense offer the pool's values; Iʿrāb offers the pool's moods
and mabnī, and is mabnī for a māḍī, an amr and nūn al-niswa; Voice offers the pool's voices; the doer offers every
slot spelt like the word, and enough others to make four, at least one. Every set is read in case order (decision
7). The iʿrāb row needs `PronounSlot.mudariEndingClass`, which is internal to SarfCore today.

**S3.3 · relevance.**

```swift
// Rules/Relevance+Decide.swift
extension Relevance {
    /// What this pool is worth asking: its parse rows or kinds of question, live or retired.
    /// A row in `droppedForSession` is retired with noWordFitsEveryRow.
    /// Used by: the live recount (the setup bar), dispatch, the quiz run.
    public init(of pool: WordPool, droppedForSession: Set<ParseAxis>)
}

// Rules/QuestionCount+Pool.swift
extension QuestionCount {
    /// How many questions this pool can give: its words for a parse session, its words × live kinds otherwise.
    /// It works out the pool's relevance itself, with nothing dropped.
    /// Used by: the live recount (the setup bar's count, and whether Start is enabled).
    public init(of pool: WordPool)
}
```
A rule is live when it is `.always`, or when the fact it names has two or more values in the pool
(`relevance.js:107`). A parse session reads `ParseAxisRule.all`; any other reads the `QuestionRule.all` of its quiz
type. Zero live means zero questions (`relevance.js:145`). The count takes the pool alone, as `possibleQuestions(pool)`
does (`relevance.js:143`), so it can't be handed one pool's relevance and another pool's words.

Three facts must agree, and nothing in the types makes them: the plan's quiz type, the `PoolContents` case, and the
kind of fact each rule counts. S3.3 fails loudly when they don't, with a `preconditionFailure` naming the rule or the
pool. None of these is a student's mistake. Each is a mistake in the code.

- **A rule counts a fact its pool doesn't hold:** `QuestionRule(category: .derivedKind, liveRule:
  .whileChartCellsVary(.tenses, …))`, asked of a derived pool. The JS counts an empty set and retires the kind, so a
  wrong table row reads as a pool with nothing to ask. `QuestionRuleTests.eachKindCountsItsOwnPoolsFacts` keeps
  today's table right.
- **A pool's contents don't fit its plan:** a `.derived` plan holding `.chartCells`. Only the internal init can make
  one; the walk can't.
- **A question rule for `parse`:** it already stops when its `judgementCategory` is read. `QuestionRule.all` has none,
  and `oneRuleForEachKindButTheParseCard` keeps it so. `aParseRuleStopsWhenItsCategoryIsRead` checks that it stops.

Each stop needs an exit test of its own, written like that one: `await #expect(processExitsWith: .failure) { … }`,
inside `#if os(macOS)`, because the iOS simulator has no exit tests. Without one, a silent default in place of the
stop passes every other test. The closure can't capture anything, so it makes its rule or pool itself. The first case
needs a way to hand relevance a wrong rule, because `QuestionRule.all` is fixed; S3.3 decides how.

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built. Nothing here is saved, so each is a
rename or a reshape, never a migration. But S3.1–3.3, the four builders and dispatch are all written against them.

### 1 · A drawn word, and who owns the derived nouns a verb makes

- **JS.** A drawn word is `{ spec, slot, word }`, with `spec = { root, formId, tense, voice, mood }`
  (`word-pool.js:145–148`). `derivativesOf(root, formId)` gives `{ ismFail: 'كَاتِب', ismMaful: 'مَكْتُوب', masdar:
  'كِتَابَة' }`. It sits in `word-pool.js:33` because the pool counts the nouns, the derived builders ask for them,
  and "they must agree on what exists".
- **Spec.** Nothing on the shape. What exists is already the service's: Form I's maṣdar is stored per root, and an
  ism mafʿūl needs a verb that takes an object (`questions.md:102`).
- **Built.** `DrawnWord(conjugationSpec:slot:word:)`, with `wordSpec` read off it.
  `DrawnWord(conjugationSpec: نصر · I · present active marfūʿ, slot: .p3fs, word: "تَنْصُرُ")` has the `wordSpec`
  `نصر · I · salim · au · chartCell(present active marfūʿ, 3fs)`.
  The derived nouns: `conjugation.derivedNouns(of: verb) -> [DerivedNoun]`, in type order. It is an extension on
  `ConjugationService` that S3.1 writes in `Pool/`. كتب in Form I gives `[ismFail كَاتِب, ismMaful مَكْتُوب, masdar
  كِتَابَة]`; خرج in Form I gives `[ismFail خَارِج, masdar خُرُوج]`.
- **Why a list.** A Swift dictionary's order changes from run to run. A seeded "pick a kind at random" would pick a
  different kind on each run.
- **Alternatives for the drawn word.**
  - (a) A `WordSpec` and the word. A builder would then look the root up again to conjugate the other voice.
  - (b) The spec, the slot and the word. **Built.**
- **Alternatives for the derived nouns' home.**
  - (a) On the pool, as the JS has it: `pool.derivedNouns(of:)`. The pool then owns a fact of morphology because two
    of its users need it.
  - (b) On the service, written in SarfQuiz. **Built.** The service knows which nouns exist; the walk and the three
    builders all ask it.
  - (c) In SarfCore, beside `derivedNoun(_:form:type:)`. The truest home, but a SarfCore file, which this unit can't
    add. Say if you want it there, and S3.1's brief names the file.
  - (d) No function. Each of the four callers loops over the three types, and they agree only by being written alike.

### 2 · The pool's facts: one case per kind of word

- **JS.** One `varies` of seven sets (`word-pool.js:77–80`). A chart walk fills five, a derived walk fills two
  (`:83–117`). `cells` counts chart cells, or in a derived pool the derived nouns (`:90`). The first-open verbs, asked
  as derived nouns, give `cells: 141` and `varies.tenses: []`.
- **Spec.** "Each kind declares the answer space it discriminates" (`questions.md:110`). Nothing on the pool's shape.
- **Built.** `PoolContents` is `.chartCells(ChartCellSummary)` or `.derivedNouns(DerivedNounSummary)`, each with its
  own count and typed sets.
  - The first-open plan: `.chartCells(count: 1400, forms: I II X, tenses: madi mudari, moods: raf, voices: malum,
    pronounSlots: all 14)`.
  - The same verbs as derived nouns: `.derivedNouns(count: 141, derivedNounTypes: ismFail ismMaful masdar, forms:
    I II X)`.
  - `wordCount` reads either count. `slots` is `pronounSlots`, `derivedKinds` is `derivedNounTypes`, and each summary
    has its own `forms`: each is named after its type.
- **Alternatives.**
  - (a) One struct of six or seven sets, as the JS has it. Fewer types. A derived pool's `tenses` is then an empty
    set, which reads the same as a plan with no tense ticked.
  - (b) One case per kind of word. **Built.** Asking a derived pool for its tenses can't be written.
  - (c) Keep every cell the walk found, and work out each fact when asked. The widest pool holds 50,978 cells, and the
    setup bar would count them again on every read.
- **Kept as the JS has it.** A set holds what occurs, not what was ticked. A plan with majhūl whose verbs are all
  intransitive has one voice, so Voice retires. That is why relevance takes a pool and not a plan
  (`relevance.js:10–13`).

### 3 · The registry: rows of values, or rows of closures

- **JS.** Each axis row carries four closures: `distinctAnswers`, `options`, `correctKeys`, `requiresDraw`
  (`parse-axes.js:76–203`). Each rule row carries `distinctAnswers` and `build` (`relevance.js:35–79`).
  `PORT_INVENTORY` §1.5 says to keep the closures, make them `@Sendable`, and type `distinctAnswers` as
  `(WordPool) -> Int`. The Voice row, cut short (`parse-axes.js:133–162`):
  ```js
  { id: 'voice', label: 'Voice', select: 'many', reason: 'only one voice reachable',
    distinctAnswers: (pool) => pool.varies.voices.size,
    options: (pool) => [...pool.varies.voices].map(…),
    correctKeys: (pool, drawn) => ['malum', 'majhul'].filter(…),
    requiresDraw: (drawn) => !!conjugate({ ...drawn.spec, voice: the other one }, drawn.slot) }
  ```
- **Spec.** "Adding an axis is one registry row (`id`, label, `select`, answer-space, reason, options, the draw
  precondition it imposes); nothing else changes" (`questions.md:116`).
- **Built.** Values only.
  ```swift
  ParseAxisRule(axis: .voice, selectionRule: .many,
                liveRule: .whileChartCellsVary(.voices, reason: "only one voice reachable"),
                drawRequirement: .oppositeVoiceExists)
  QuestionRule(category: .produce, liveRule: .always)
  ```
  The code that reads a row is a `switch` in the code that needs it. Relevance counts the named fact. The draw checks
  the named requirement. S3.2's `row(for:in:using:)` makes each row's chips, one case per axis.
- **Where it departs from the spec.** A new axis is one row, one case in S3.2's chip switch, and a new fact or
  requirement if it counts something new. The compiler names each place. "Nothing else changes" no longer holds word
  for word.
- **Alternatives.**
  - (a) Closures, as the JS and `PORT_INVENTORY` have it. One row is the whole axis. But a row can't be compared, so
    a test can't say `live == [form, tense, doer]` without mapping to ids. A stored closure can't take `inout some
    RandomSource`; it would take one concrete source, or `any`. And the doer's chip sampling becomes a fifteen-line
    closure inside a table.
  - (b) Values. **Built.** Rows are `Hashable`, the tests compare them, and the table reads like the spec's table.
  - (c) One type per axis behind a protocol. Each axis's code stays together. Five types for five rows, and a list of
    `any` that can't be compared.

### 4 · One shape for the setup bar: a category, and a reason

- **JS.** Both registries' rows are `{ id, label, reason, distinctAnswers }`. Relevance hands back the rows, and the
  setup bar prints `k.label`, or `k.label — k.reason` (`practice-classic.js:137–139`). Results makes one id → label
  map from both registries (`results.js:17–19`).
- **Spec.** "Labels and reasons are the rule registry's own `label` and `reason`, printed verbatim. The view cannot
  reword them, and a new question kind names itself here by existing" (`03-practice.md:72`). And for Results:
  "Labels are the registry's own" (`05-results.md:55`).
- **Built.** Two row types that share `LiveRule`, each with a `judgementCategory`. `Relevance` gives the bar one
  shape, whatever the quiz type: `liveCategories: [JudgementCategory]` for the ticks, and `retired: [RetiredRule]`, a
  category and a reason, for the lines.
  - The first-open plan: `liveCategories == [.form, .tense, .doer]`, printed "✓ Form ✓ Tense ✓ Who the doer can be".
    `retired` holds mood with "iʿrāb needs the muḍāriʿ in more than one state", and voice with "only one voice
    reachable".
  - The **label** is the glossary's, by `JudgementCategory`. Results' *By question* and Home's weakest row group by
    the same key. The card's own row label is keyed by `ParseAxis` in the Question and Answer skeleton, so S4.1
    writes one table, by `JudgementCategory`, and the card reads its row's label as `JudgementCategory(axis)`'s.
    Then a row has one label on the card, the setup bar, Results and Home.
  - The **reason** is the rule's own sentence, on its `LiveRule`, beside the fact it explains. Change what a rule
    counts, and its sentence is on the same line.
- **Where it departs from the spec.** The label is not on the row. The Question and Answer skeleton already gave
  every row label to the glossary. The spec's point still holds once S4.1 writes the glossary's labels as a `switch`
  over `JudgementCategory` with no default: a new kind can't build without a label. No such switch exists yet.
- **Alternatives.**
  - (a) Label and reason on each row, as the JS has it. The card's row label (the glossary's) and the setup bar's (the
    row's) are then two strings for one row.
  - (b) Both in the glossary, by category. One home for every word shown. But the reason sits apart from the rule it
    explains.
  - (c) The label in the glossary, the reason on the rule. **Built.**
- **For the glossary.** The doer's label differs. "Who the doer can be" in `03-practice.md:59`, `05-results.md:55`,
  `02-quiz.md:89` and `questions.md:36`; "Who the doer is" in `parse-axes.js:166` and `01-home.md:67`. S4.1 settles it.

### 5 · Relevance decides, and builds nothing

- **JS.** A rule carries its builder: `{ id: 'produce', always: true, build: (pool) => … produceQuestion(d) }`
  (`relevance.js:63–67`). `buildFor` routes in the same file (`:122–126`).
- **Plan.** "Only *decides*; it builds nothing" (`IOS_PORT_PLAN.md:248`). Its follow-ups say `relevance.js` does two
  jobs, and Swift splits them between 3.3 and 4.6.
- **Built.** `QuestionRule(category: .produce, liveRule: .always)` holds no builder. Dispatch (S4.6) reads
  `Relevance` and maps a live kind to its builder in a `switch` over `QuestionCategory`.
- **Why.** Relevance lands in Wave 2 and the builders in Wave 3. With no builder on a rule, relevance is complete, and
  checked against the JS dump, before any builder exists.
- **Alternatives.**
  - (a) A builder closure on each rule, as the JS has it.
  - (b) A table from category to builder, `[QuestionCategory: any QuestionBuilder]`. A missing builder is found when it
    is first asked for, not by the compiler.
  - (c) A `switch` in dispatch. **Built.** A new kind with no builder doesn't compile.

### 6 · The pool is made off the main thread, and what it costs

- **JS.** `wordPool(plan, playableTypes)` runs on the page's one thread, on every chip tap
  (`practice-classic.js:133`). Measured today in Node on this Mac: **137 ms** for the widest pool (8 verb types, 537
  verbs, forms I–VIII and X, all nine charts, **50,978 cells**). The six standard plans walk 50 verbs each.
- **Spec.** "Tapping any chip updates the count, the ticks and the reasons without blocking scrolling (the pool walk
  conjugates every candidate cell — run it off the main actor)" (`03-practice.md:170`). The bar shows the previous
  count until the new one lands (`platform.md:63`).
- **Built.** `WordPool` is a `Sendable` value. Its build is a plain synchronous `init`, tied to no actor, and it reads
  nothing global: the plan, the lexicon and the service are handed in. The live recount can run it on a background
  task and hand the result back. It holds the verbs (537 for the widest pool today) and the facts, not the cells.
- **The cost in Swift is not yet known.** S3.1 measures the widest pool's build on the agents' simulator and puts the
  number on its card. From that number, the live recount's skeleton decides whether a walk must stop early when a
  newer tap replaces it.
- **Alternatives.**
  - (a) An actor that owns the pool. Every builder would then reach it with `await`.
  - (b) An `async` build that checks for cancellation between verbs. A replaced walk stops early, but every caller
    (the drills, starting a quiz) must `try await`. It can be added later as a second way in.
  - (c) A plain value, made synchronously. **Built.**
- **The pool takes no playable types.** The JS needs them only because an empty plan axis means "all" there
  (`word-pool.js:49–61`, with its own `FUTURE FIX`). A `QuizPlan` names its engine types, and an empty axis admits
  nothing (`03-practice.md:133`, Q-13). Every maker of a plan narrows to the playable types first: the draft, the
  drills, `restore(from:playableTypes:)`.

### 7 · The random sources: the app's, and a seeded one

- **JS.** `Math.random()`, in two copies of `rand` (`question.js:52`, `word-pool.js:24`) and in `shuffle`
  (`question.js:43–50`). Nothing can be seeded.
- **Plan.** An injectable source, so tests are deterministic (`IOS_PORT_PLAN.md:246`). The Question and Answer
  skeleton made `RandomSource` and left its two sources to the pool.
- **Built, as signatures** (section e). The app passes `SystemRandomNumberGenerator`. Tests and previews pass
  `SeededRandomSource(seed:)`, SplitMix64. It is public in SarfQuiz, so the app's model tests and SwiftUI previews can
  draw the same quiz every time. With `var random = SeededRandomSource(seed: 7)`, `pool.draw(meeting: [], using:
  &random)` gives the same word on every run.
- **A seed is not enough on its own.** A Swift `Set` or dictionary iterates in a different order on each run. So every
  set is read in its type's case order before a pick or a chip row is made from it, and the derived nouns come as a
  list. The JS reads a set in the order the walk met each value (`parse-axes.js:84`). For the six standard plans that
  is case order too, but not everywhere, and a student will see the difference (decision 18).
- **Alternatives.**
  - (a) The seeded source in the test target only. The app's tests and previews can't reach it, and would each write
    their own.
  - (b) GameplayKit's Mersenne Twister. A class, not `Sendable`, and a framework import.
  - (c) SplitMix64 in SarfQuiz. **Built.** A few lines, and one number of state.
- **Carried over.** Pin a draw's properties, not its exact order: the standard shuffle may change between Swift
  versions.

### 8 · The pool-parity fixture: the JS's own answers for the six standard plans

- **JS.** Nothing yet. The six counts are in the spec (`03-practice.md:90–97`), measured by hand.
- **Plan.** "For the 6 canonical plans … dump JS's `{cells, varies.*, live/dead axes}` and assert Swift matches"
  (`IOS_PORT_PLAN.md:398–399`). It is the sprint's gate 3.
- **Built, as a shape for S3.1.** One file, `Tests/SarfQuizTests/Fixtures/plan-pools.json`, written by a new script in
  `web-prototype/tools/`. Each of the six plans is dumped as all four quiz types: 24 pools. Each entry is the JS's own
  output, under its own names. The first one, re-run on today's lexicon:
  ```json
  { "name": "first open",
    "plan": { "quizType": "identify", "tenses": ["madi", "mudari"], "voices": ["malum"], "moods": ["raf"],
              "forms": ["I", "II", "X"], "types": ["salim"], "count": 10 },
    "candidates": 50, "cells": 1400,
    "varies": { "tenses": ["madi", "mudari"], "voices": ["malum"], "moods": ["raf"],
                "slots": ["3ms", "3md", "…", "1p"], "forms": ["I", "II", "X"],
                "derivedKinds": [], "derivedForms": [] },
    "live": ["form", "tense", "doer"],
    "dead": [ { "id": "mood", "reason": "iʿrāb needs the muḍāriʿ in more than one state" },
              { "id": "voice", "reason": "only one voice reachable" } ],
    "possibleQuestions": 1400 }
  ```
  The file also holds `rootsHash`, the hash `golden-corpus.json` carries. The test checks it first, so an edited
  lexicon fails as "regenerate the fixture", not as 24 wrong counts.
- **Today's numbers**, from a scratch run of `word-pool.js` and `relevance.js`. They match the spec's table.

  | plan: sound verbs, forms I, II, X | parse cells | live rows | derived nouns |
  |---|---:|---|---:|
  | first open: māḍī + muḍāriʿ · maʿrūf · marfūʿ | 1,400 | form tense doer | 141 |
  | + majhūl | 2,548 | form tense voice doer | 141 |
  | drop the māḍī | 700 | form doer | 141 |
  | muḍāriʿ only, all three moods | 2,100 | form mood doer | 141 |
  | amr only | 300 | form doer | 141 |
  | every tense, both voices, all moods | 5,396 | all five | 141 |

  The derived walk ignores the charts, so its six entries agree: 141 nouns, all three kinds live, 423 questions.
  Write and meaning take the parse walk's cells and never retire.
- **Why the JS's own names.** The script then copies and translates nothing. The Swift test decodes the file into a
  test-only shape and builds each `QuizPlan` itself, so any mapping sits beside the assertion.
- **Alternatives.**
  - (a) The six plans as parse sessions only, as the plan says. The derived walk and the kinds that never retire then
    have no JS twin.
  - (b) Six plans × four quiz types. **Built.**
  - (c) Also the widest pool. It covers every verb type, Form VIII and Form IX's absence, which sound verbs in I, II
    and X never touch. But it changes with every lexicon edit, of any type.

### 9 · Dropping a row for the session: what the quiz run needs from here

- **JS.** Nothing. When the joint draw fails the card is `null` (`parse.js:49`). The stream tries again, up to 250
  times, then ends without a word (`quiz-run.js:35`). The `FUTURE FIX` at `parse.js:41–48` says to retire the axis for
  the session and say so.
- **Spec.** A live axis must never vanish from one card (`questions.md:80–81`). When the draw over-constrains,
  "retire the axis for the session and say so" (`PARSE_CARD_PLAN_v1.md:293`). The sprint plan gives this to the quiz
  run, and the quiz bar says so (`MAX_UTILISATION_PLAN.md`, Appendix B).
- **When it bites.** A draw makes 80 tries, each picking a verb, a chart and a slot. In a pool where one verb in 31
  takes an object and Voice is live, a try meets the Voice requirement about one time in 31, so all 80 miss about 7%
  of the time. On the widest pool, 12,826 of 20,000 cells drawn in a scratch run met both requirements: 64%.
- **Built.** Two things, so the run can do it:
  - The draw takes its requirements as a list: `pool.draw(meeting: [.oppositeVoiceExists,
    .anotherSlotIsSpeltDifferently], using: &random)`. The run can draw again with one left out, and see which was
    failing.
  - `Relevance(of: pool, droppedForSession: [.voice])` lists Voice as retired, `.noWordFitsEveryRow`. The quiz bar
    prints it as the setup bar prints the others. Relevance stays the one owner of what is asked.
- **Left to the quiz run's skeleton:** when to give up, and which row to drop. The default it should take: after a
  draw fails, draw again leaving out one requirement at a time, in card order, and drop the first row whose absence
  lets a word through.
- **Alternatives.**
  - (a) The run filters the live rows itself. Then two places decide what a card asks.
  - (b) The draw reports which requirement turned each try away. More for every draw to carry, for a choice the run
    makes rarely.
  - (c) A list of requirements in the draw, and the dropped rows handed to relevance. **Built.**

### 10 · The count says what it counts

- **JS.** A number. The screen picks the unit: `d.quizType === 'identify' ? 'words' : 'possible questions'`
  (`practice-classic.js:156–157`).
- **Spec.** "Say *words*, not *questions*, so the drop reads as a change of unit" (`03-practice.md:84–86`, and the
  acceptance line `:175`).
- **Built.** `QuestionCount.words(1400)` for a parse session; `.questions(423)` otherwise. The sum and its unit are
  written in one place, `QuestionCount(of: pool)` (section e), which works out the pool's relevance itself.
- **Alternative.** An `Int`, with the setup bar reading the quiz type. "A parse session counts words" is then written
  twice: once as a sum, once as wording.

### 11 · The pool keeps the service its words came from

- **JS.** There is no service to keep. Every file imports the one `conjugate` (`word-pool.js:21`,
  `from-meaning.js:37`, `parse-axes.js:45`).
- **Spec.** Silent.
- **Built.** `WordPool.conjugation`, internal. The draw's Voice requirement writes the drawn نَصَرَ in the other voice
  with `pool.conjugation`, and gets نُصِرَ from the same service that wrote نَصَرَ.
- **Instead.** Dispatch hands a service to each builder beside the pool. The drawn word and its other voice could then
  come from two services.

### 12 · A pool's charts are read off its plan

- **JS.** Stored beside the plan: `charts = planCharts(plan)`, handed out with it (`word-pool.js:74`, `:155`).
- **Spec.** Silent. `QuizPlan.charts` already gives them.
- **Built.** `pool.charts` is `plan.charts`. The first-open plan's are `[.madiMalum, .mudariMalumRaf]`.
- **Instead.** Store them, as the JS does. A pool made by hand could then hold charts its plan doesn't name.

### 13 · The draw always draws from the pool's charts

- **JS.** `draw(fromCharts = charts, requires = null)` (`word-pool.js:139`). Every caller passes the pool's own:
  `pool.draw()` (`relevance.js:67`, `:75`) and `pool.draw(pool.charts, …)` (`parse.js:40`).
- **Spec.** Silent.
- **Built.** `pool.draw(meeting: [.oppositeVoiceExists], using: &random)`, with no charts argument.
- **Instead.** Keep `fromCharts`. Nothing has narrowed it since the parse card replaced the voice and iʿrāb
  questions.

### 14 · No question rule for `parse`

- **JS.** `{ id: 'parse', quizType: 'identify', label: 'Parse the word', always: true }` (`relevance.js:41`).
  `buildFor` sends a parse session to the axes instead (`:125`), so only the label maps read it (`results.js:18`,
  `practice-wizard.js:215`).
- **Spec.** Silent. "Parse the word" is the label of the quiz type, `identify`.
- **Built.** `QuestionRule.all` has five rows and no `parse`. A parse session reads `ParseAxisRule.all`. A rule for
  `parse` stops when its category is read (section e).
- **Instead.** A sixth row, `.always`, which relevance would have to skip for every parse session.

### 15 · The iʿrāb row counts the pool's moods, not mabnī

- **JS.** The row is live while the pool holds two moods: `distinctAnswers: (pool) => pool.varies.moods.size`
  (`parse-axes.js:103`). Yet it always offers mabnī (`:106`), and mabnī is the answer for a māḍī, an amr and nūn
  al-niswa (`:73`, `:123`).
- **Spec.** The same. The row's chips include "mabnī — no iʿrāb", and it retires with "iʿrāb needs the muḍāriʿ in more
  than one state" (`questions.md:34`). The measured table retires Iʿrāb for the first-open plan (`03-practice.md:92`).
- **Example.** The first-open plan holds يَنْصُرُ, which is marfūʿ, and نَصَرَ and يَنْصُرْنَ, which are mabnī. Two
  answers occur in one pool, but it has one mood, so Iʿrāb retires.
- **Built.** As the JS and the spec have it: `.whileChartCellsVary(.moods, …)`.
- **The other way.** Count mabnī as an answer whenever the pool holds a māḍī, an amr or a nūn al-niswa cell. Then
  Iʿrāb asks "marfūʿ or mabnī?" in the first-open plan, and in every plan with a muḍāriʿ, since nūn al-niswa is always
  there. It would retire only for a pool with no muḍāriʿ. Two costs: for a māḍī word, the Tense answer gives the
  Iʿrāb answer away, and the reason sentence would need rewording.
- **Say** if it should be asked there.

### 16 · The quiz never makes a `RootInForm`

- **JS.** A verb is `{ root, formId }`, made by the lexicon's `candidates` (`word-pool.js:20`), and builders take
  `(root, formId)` (`derived.js:132`).
- **Spec.** Silent.
- **Built.** The pool's verbs come from `LexiconService.candidates(types:forms:)`, as `[RootInForm]`; the first-open
  plan's first is كتب in Form I. A builder is handed one. Tables keeps its own `ChosenVerb`.
- **Instead.** A public failable init on `RootInForm`, nil for a form the root doesn't have, so Tables and the quiz
  share one type. That is a SarfCore change.

### 17 · A drawn word is a chart cell; the derived builders pick their own verb

- **JS.** `drawDerived(pool, make)` picks a verb from `pool.candidates` and tries the builder up to 60 times
  (`derived.js:128–136`). Each builder turns verbs away for its own reason. *Pick the derivative* needs two nouns and
  two wrong words (`:42`, `:52`). *Which form it is from* needs two other forms that write a different word (`:114`).
  *Which derivative it is* takes any verb with one noun (`:73`).
- **Spec.** Silent.
- **Built.** `draw` gives chart cells only. The three derived builders take `pool.candidates` and `derivedNouns(of:)`,
  and keep their own retry.
- **Instead.** A drawn word that can be a derived noun. The retry would still differ per kind, so it would still be
  the builders'.

### 18 · Every set is read in its type's case order

- **JS.** In the order the walk met each value (`parse-axes.js:84`). For the six standard plans that is case order.
  The Home mazīd drill meets its forms as II III IV VI VIII X V VII, so its Form row shows them in that order.
- **Spec.** Silent on the order of a row's chips.
- **Built.** Case order: the mazīd drill's Form row shows II III IV V VI VII VIII X. A seed then gives the same chips
  on every run (decision 7).
- **Instead.** The order met, which a Swift `Set` can't keep: its order changes between runs.
- **A change a student sees.** It is not only a fix for seeding. The fixture compares sets, so it won't flag the new
  order.

### 19 · `DrawnWord.conjugationSpec`, after its type

- **JS.** `drawn.spec`, `{ root, formId, tense, voice, mood }` (`word-pool.js:145–148`).
- **Spec.** Silent.
- **Built.** `drawn.conjugationSpec`, a `ConjugationSpec`: نصر · I · `.mudariMalumRaf`. Beside it sits
  `drawn.wordSpec`, a `WordSpec`.
- **Instead.** `spec`. Beside `wordSpec`, a reader can't tell which spec it is.

### 20 · The memberwise init is internal

- **JS.** `wordPool(plan, playableTypes)` is the only maker (`word-pool.js:73`).
- **Spec.** Silent.
- **Built.** `WordPool(plan:candidates:contents:conjugation:)` is internal, and tests make a pool by hand with it.
  S3.1 adds the public `WordPool(plan:lexicon:conjugation:)`, which walks.
- **Instead.** A public memberwise init. A screen could then make a pool with counts no walk found.

---

## Not in this skeleton, and whose it is

- **Dispatch, the question stream and its repeat key** are the quiz run's skeleton (S4.6–4.7).
- **When the run gives up, and which row it drops**, are the quiz run's skeleton. Decision 9 has a default.
- **Whether the live recount stops a replaced walk** is the live recount's skeleton (S5.2).
- **Every label**, the doer's wording included, is the glossary's (S4.1). One table, by `JudgementCategory`, serves
  the card's rows too (decision 4).
- **How many Form chips.** The spec offers "the forms in the pool, up to 4" (`questions.md:32`). The JS offers every
  form the pool holds (`parse-axes.js:84`): eight in the mazīd drill. S3.2 should port the JS, and you decide.
- **`PronounSlot.mudariEndingClass` is internal to SarfCore**, with a `FUTURE FIX` saying the parse card needs it.
  S3.2's iʿrāb row needs it public. That is a SarfCore change.
- **The derived builders' made-up root for wrong forms** is the question-builder shape's skeleton.
- **The Home drills never ask Voice.** Their charts are maʿrūf only (`drills.js:52`), so every drill pool has one voice
  and Voice retires. A scratch run: sound verbs 1,484 cells, live tense · doer; weak verbs 2,184, tense · doer; mazīd
  11,312, form · tense · doer. But `drills.js:91–93` and `questions.md:188–190` say a drill flips about half its words
  to the majhūl. S4.9 should port the JS as it is, and you decide.
- **Property tests owed.**
  - S3.1: every drawn word meets every requirement it was asked for; a seeded draw gives the same word twice; Form IX
    gives no verbs.
  - S3.2: every row has at least one right chip; the doer's right chips are exactly the slots spelt like the word;
    the iʿrāb row is mabnī for a māḍī, an amr and nūn al-niswa; every chip is its row's kind.
  - S4.5: a card carries every live row, in card order.
