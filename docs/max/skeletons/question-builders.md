# Skeleton · The question-builder shape

*How the four builders are cut: what each one takes, what it gives back, what it shares with the others, and the one
new SarfCore function the which-form question needs. Nothing here is saved. The builders make the saved types the
Question and Answer skeleton fixed.*
*The Swift is `ios/Packages/SarfQuiz/Sources/SarfQuiz/Builders/ChoiceRule.swift` and
`ios/Packages/SarfCore/Sources/SarfCore/Conjugation/ConjugationService+AsIfInForm.swift`. The builders themselves
are signatures in section e. S4.2–4.5 write them, all at once, in Wave 3.*

**How to read it.** Section f, the decisions, is what needs you. Decisions 6, 7 and 8 change what a student sees:
which wrong forms the which-form question offers, whether Form I is one of them for a root with no Form I, and how
many readings a parse card's sheet lists. Sections a and d are the proof that every field is needed. Paths below are
short: `derived.js` is `web-prototype/js/quiz/builders/derived.js`, `tips.js` is `web-prototype/js/tips/tips.js`,
`02-quiz.md` is `product-spec/screens/02-quiz.md`, and so on.

---

## a · What asks the builders

Every question a consumer asks of the builders, or the builders ask of what they share. **have**: the JS answers it
today. **new**: the spec or the plan asks and the JS does not. Section d traces each field back to these numbers.

### Dispatch (S4.6)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Which builder makes this live kind? | have | `relevance.js:44–78`, `:125` | dispatch's own `switch` over `QuestionCategory`, one entry per kind (section e) |
| 2 | A parse session: which rows does the card ask? | have | `relevance.js:125`, `parse.js:32` | `parseQuestion(asking:from:using:)`, handed relevance's live rows |
| 3 | What does each builder need to be handed? | have, a different input each | `relevance.js:67`, `:76`, `derived.js:128`, `parse.js:32` | every entry takes the pool and a random source; the parse entry takes the live rows too |
| 4 | Did it make a question? | have | `quiz-run.js:39–40` | `Question?`: nil means this try made none |
| 5 | Where do its random picks come from? | new | `IOS_PORT_PLAN.md:246` | `inout some RandomSource`, the caller's |

### The quiz run (S4.7)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 6 | A parse card came back empty: was it the draw? | new | `parse.js:41–49`, `PARSE_CARD_PLAN_v1.md:293` | the parse entry is nil only when no word meets every live row's requirement |
| 7 | How many empty tries before the pool is dry? | have | `quiz-run.js:35` | the run's own count. No builder tries for ever (decision 3) |
| 8 | Is it one of the last 30? | have | `quiz-run.js:41` | `category` and `wordSpec`. Each builder sets `wordSpec` to the word it asked about |
| 9 | *Same setup again*: a fresh draw from the same plan. | have | `results.js:98–101` | the same entries, on a new pool. *Drill these again* replays saved questions and calls no builder |

### The tips (S4.8)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 10 | What was picked, and what was wanted? | have | `tips.js:45–46` | the options' keys, and which are `isCorrect` |
| 11 | Are the picked word and the right one the same letters, a vowel apart? | have | `tips.js:43`, `:211`, `:249` | a word option's key is the bare word, with its particle kept apart (`from-meaning.js:28–30`) |
| 12 | Which mood was the meaning question's word? | have | `tips.js:261` | `Question.wordSpec`: the drawn cell, mood included |
| 13 | Which confusion does a wrong word stand for: another slot, voice, tense, mood or form; another noun type or form? | new | `history-and-stats.md:118` (Q21) | each word option's `wordSpec` |
| 14 | Where did the typed word part from the right one? | have | `tips.js:244` | `acceptedWord`: the engine's word, as it wrote it |

### Results (S6.1)

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 15 | The miss card's word, and vocabulary's. | new | `05-results.md:35`, `:60` | the prompt's word (parse, derivedKind, derivedForm), the right option with its particle (fromMeaning, derivedPick), or `acceptedWord` (produce) |
| 16 | Its reading, or readings. | have, one | `results.js:74` | `Feedback.readings`, filled by each builder |
| | | new, every one | `05-results.md:36` | |
| 17 | One vocabulary entry per root and slot. | have | `results.js:75` | `wordSpec` |

### What the builders share

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 18 | One right option among wrong ones, shuffled. | have | `question.js:165` | `singleCorrect(_:among:using:)`, from the Question and Answer skeleton |
| 19 | One tap or a Check, and how many wrong options? | have, counted or hard-coded | `question.js:158`, `from-meaning.js:42`, `derived.js:51`, `:113` | `ChoiceRule` |
| | | new, declared on the kind | `questions.md:85–91`, `02-quiz.md:109` | |
| 20 | The grammar words in an explanation. | have | `parse.js:88–99`, `from-meaning.js:94–97` | the glossary's `Term`s and `VerbForm.name` |
| 21 | The verb's name. | have | `produce.js:46`, `derived.js:59`, `parse.js:110` | `ConjugationService.citation` |
| 22 | The English reading. | have | `produce.js:45`, `from-meaning.js:51`, `derived.js:28`, `parse.js:72` | `MeaningService.verbMeaning`, `derivedNounMeaning` |
| 23 | The particle a governed option is read through. | have | `from-meaning.js:76`, `:83` | `MeaningService.governingParticle(for:preferring:)` |
| 24 | Would another form write a different noun, even a form the root isn't used in? | have, by a made-up root | `derived.js:98–113` | `ConjugationService.derivedNoun(_:asIfInForm:type:)`, new here |
| 25 | Which bāb does the made-up form take? | have, `au` guessed | `derived.js:105`, `vocabulary.js:270` | none. No derived noun's pattern reads one (decision 6) |
| | | new, never guessed | `IOS_PORT_PLAN.md:447` | |
| 26 | Which readings does a parse card's sheet list? | have, one | `parse.js:72` | every reading the card grades right (decision 8) |
| | | new, every one | `02-quiz.md:207–210` | |

---

## b · The shape, and who calls whom

```
 dispatch (S4.6)
   Relevance(of: pool) ─┬─ .parseCard(live:) ───▶ parseQuestion(asking: live, from: pool, using:)
                        └─ .questionKinds(live:) ─▶ one kind at random ─▶ switch category
                               .produce       ─▶ produceQuestion(from: pool, using:)
                               .fromMeaning   ─▶ fromMeaningQuestion(from: pool, using:)
                               .derivedPick   ─▶ derivedPickQuestion(from: pool, using:)
                               .derivedKind   ─▶ derivedKindQuestion(from: pool, using:)
                               .derivedForm   ─▶ derivedFormQuestion(from: pool, using:)
                                                      │
   each entry finds its word ─────────────────────────┤
     produce, fromMeaning   pool.draw(meeting: [])
     parse                  pool.draw(meeting: every live row's drawRequirement)
     the derived three      derivedQuestionFromSomeVerb: up to 60 verbs from pool.candidates
                                                      ▼
   each maker asks about that word ─▶ Question?         produce and parse always make one
     reads   pool.conjugation   citation · conjugate · derivedNouns(of:) · derivedNoun(_:asIfInForm:type:)
             MeaningService     readings · the governing particle
             the glossary       Terms, VerbForm.name
             ChoiceRule         one pick or many · how many wrong options
     makes   AnswerOption(key:wordSpec:isCorrect:governingParticle:) ─▶ singleCorrect ─▶ Response.choice
             ParseAxisRule.row(for:in:using:) per live row ──────────────────────────▶ Response.parse
             Response.typed(acceptedWord:)
             Prompt · Feedback(readings:explanation:) ─▶ Question(category:wordSpec:prompt:response:feedback:)
```

**The which-form question's wrong forms**, for نَاصِر, the ism fāʿil of نصر in Form I. نصر is used in I, III, VI,
VIII and X. Every other form but IX is asked for its ism fāʿil, as if نصر were used in it:

```
 pool.conjugation.derivedNoun(نصر, asIfInForm: F, type: .ismFail)
   II    مُنَصِّر     made up: نصر is not used in II          different from نَاصِر, so Form II may be offered
   III   مُنَاصِر     its own                                 different
   IV    مُنْصِر      made up                                 different
   V     مُتَنَصِّر    made up                                 different
   VI    مُتَنَاصِر    its own                                 different
   VII   مُنْنَصِر    made up                                 different
   VIII  مُنْتَصِر    its own                                 different
   X     مُسْتَنْصِر   its own                                 different
   → three of the eight, at random, beside Form I ✓
```

For مَنْصُور, its ism mafʿūl, VI and VIII are nil: نصر is used in both without an object. VII is nil too: Form VII has
no passive, so no ism mafʿūl. The made-up noun is only compared, never shown: the options are form chips.

---

## c · The files

This skeleton's. Lines are each file's whole length.

| file | owns | lines |
|---|---|---|
| `SarfQuiz/Builders/ChoiceRule.swift` | each choice kind's pick and how many wrong options it shows | 41 |
| `SarfCore/Conjugation/ConjugationService+AsIfInForm.swift` | a root's derived noun as if in a form; the made-up root | 47 |
| `SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json` | the JS made-up root's noun for every root, form but IX, and noun type: 4,482 | 171 |
| `web-prototype/tools/dump-derived-nouns-as-if-in-form.mjs` | writes that file, and `--check`s it | 119 |

Tests: `SarfQuizTests/ChoiceRuleTests` (every field by name, every row against the JS's counts) and
`SarfCoreTests/DerivedNounAsIfInFormTests` (the file is for the bundled lexicon and covers it; every type on its engine
gives the JS's noun; a type on the corpus has nouns only in its roots' own forms; lafīf has none; the made-up form's
facts; the stop on a form the root is used in; examples).

The files S4.2–4.5 add are in section e, unit by unit. No two units share one.

---

## d · Every field, and the questions it answers

### This skeleton's types

| type | field | answers |
|---|---|---|
| `ChoiceRule` | `selectionRule` | 19 |
| | `wrongOptionRange` | 18, 19 |
| `derivedNoun(_:asIfInForm:type:)` | the root, the form, the noun type | 24 |
| | nil | 24: no noun, so that form is not a wrong option |
| the made-up form | `isTransitive: true` | 24: the ism mafʿūl has a pattern |
| | `bab: nil` | 25 |
| | `masdar: nil` | 24: a Form I maṣdar is a root's own record, so a made-up Form I has none |
| | `gloss: ""`, `english: nil`, `faaDrops: nil` | none. `RootForm` has no init without them, and no noun reads them. The empty gloss is an accepted trade-off in the code |

### What each builder puts in its Question

The contract S4.2–4.5 build to. Every cell answers a question in section a.

| field | produce | fromMeaning | derivedPick | derivedKind | derivedForm | parse | answers |
|---|---|---|---|---|---|---|---|
| `category` | `.produce` | `.fromMeaning` | `.derivedPick` | `.derivedKind` | `.derivedForm` | `.parse` | 1, 8 |
| `wordSpec` | the drawn cell | the drawn cell | the verb, `.derivedNoun(type:)` | the same | the same | the drawn cell | 8, 12, 17 |
| `prompt` | `.spec(gloss:)` | `.meaning(reading:)` | `.derivedRequest(verb:gloss:)` | `.derivedWord(text:gloss:)` | `.derivedWord(text:gloss:)` | `.word(text:gloss:)` | 15 |
| `response` | `.typed`, the drawn word | `singleCorrect`, word options | `singleCorrect`, word options | `singleCorrect`, three noun-type chips | `singleCorrect`, form chips | `.parse`, one row per live rule | 2, 14, 18, 19 |
| the wrong options | — | other cells of the root, each read differently | the verb's other nouns, then the same noun from its other forms | the other two noun types | other forms that write a different noun | each row's own | 13, 24 |
| an option's `wordSpec` | — | its cell | its noun | nil | nil | nil | 13 |
| an option's `governingParticle` | — | its own mood's, or nil | nil | nil | nil | nil | 11, 15 |
| `readings` | the cell's | the prompt's reading | the noun's | the noun's | the noun's | every reading the card grades right | 16, 22, 26 |
| `explanation` | the word, its citation, its gloss | the word, its reading, its parse, its particle, its citation | the noun is the verb's N | the same sentence | the noun is on the form's pattern | the whole parse, its citation, its bāb, the rows that collapse | 20, 21 |

`readings` is `[]` when a word has no English reading, as some derived nouns don't: never `""`.

---

## e · What the next units fill

Signatures only. Each block says which unit writes it and which files it owns. A builder has two functions: an
**entry**, which finds the word and is what dispatch calls, and a **maker**, which asks about one given word and is
what the tests call with a word they chose. All are internal to SarfQuiz.

**S4.2 · produce.** Owns `Builders/ProduceQuestion.swift` and `Tests/SarfQuizTests/ProduceQuestionTests.swift`.

```swift
/// A write-the-word question about a word drawn from the pool. Nil only when the draw finds none.
/// Used by: dispatch.
func produceQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question?

/// A write-the-word question about this word: the root tiles, gloss and pills on the card, and the
/// engine's spelling the one answer.   تَنْصُرُ  →  .spec(gloss: "to help") · .typed(acceptedWord: "تَنْصُرُ")
/// Used by: produceQuestion(from:using:), its tests.
func produceQuestion(about drawn: DrawnWord, in pool: WordPool) -> Question
```

Tests owe: the accepted word is what the service writes at the question's `wordSpec`; the readings are the cell's.

**S4.3 · from meaning.** Owns `Builders/FromMeaningQuestion.swift` and its test file.

```swift
/// A match-the-meaning question about a word drawn from the pool. Nil when the draw finds none, or the
/// maker makes none.
/// Used by: dispatch.
func fromMeaningQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question?

/// Which of up to four words of this verb says this reading. Nil when the word has no English reading,
/// or 240 tries find fewer than two wrong options.
/// Used by: fromMeaningQuestion(from:using:), its tests.
func fromMeaningQuestion(about drawn: DrawnWord, in pool: WordPool,
                         using random: inout some RandomSource) -> Question?
```

The wrong options are other cells of the same root, from the pool's charts and the root's recorded forms: a different
slot, voice, tense, mood or form. Each is kept only if both its word and its reading are new. Each option's key is the
bare word, its particle is its own mood's, and its `wordSpec` is its cell. Tests owe: no two options share a word or a
reading; every option's word is what the service writes at its `wordSpec`; the right option's `wordSpec` is the
question's; the wrong-option count is in `ChoiceRule.fromMeaning`'s range.

**S4.4 · derived.** Owns `Builders/DerivedQuestionFromSomeVerb.swift`, `DerivedPickQuestion.swift`,
`DerivedKindQuestion.swift`, `DerivedFormQuestion.swift`, and a test file for each.

```swift
/// Verbs picked at random from the pool, up to 60, until one can carry the question. Nil when none can.
/// Used by: the three derived-noun entries.
func derivedQuestionFromSomeVerb<Source: RandomSource>(
    in pool: WordPool, using random: inout Source,
    asking make: (RootInForm, WordPool, inout Source) -> Question?) -> Question?

/// A pick-the-derivative question about some verb in the pool. derivedKindQuestion(from:using:) and
/// derivedFormQuestion(from:using:) are the same, each with its own maker.
/// Used by: dispatch.
func derivedPickQuestion(from pool: WordPool, using random: inout some RandomSource) -> Question?

/// Which of up to four words is this verb's N. Nil when the verb has fewer than two nouns, or fewer
/// than two wrong words.
/// Used by: derivedPickQuestion(from:using:), its tests.
func derivedPickQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question?

/// Which noun type one of this verb's nouns is, the noun picked at random. Nil when the verb has none.
/// Used by: derivedKindQuestion(from:using:), its tests.
func derivedKindQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question?

/// Which form one of this verb's nouns is from. Nil when the verb has no noun, or fewer than two other
/// forms write a different noun of its type.
/// Used by: derivedFormQuestion(from:using:), its tests.
func derivedFormQuestion(about verb: RootInForm, in pool: WordPool,
                         using random: inout some RandomSource) -> Question?
```

The entry passes its maker as `make`: `derivedQuestionFromSomeVerb(in: pool, using: &random, asking:
derivedPickQuestion(about:in:using:))` compiles as it is. The nouns come from `pool.conjugation.derivedNouns(of:)`
(S3.1), in type order. The which-form question asks `pool.conjugation.derivedNoun(verb.root, asIfInForm: f, type:)`
for every form but the verb's own and IX. The pick-the-derivative card's verb is the past he-form, conjugated. Tests
owe: the right word is the noun at the question's `wordSpec`; every wrong word option has its own `wordSpec` of the
same root; the which-form question's wrong forms each write a different noun; Form IX is never offered; each count is
in its kind's `ChoiceRule` range. The plan's Wave 3 table says S4.4 edits `WordPool.swift`. Under this shape no unit
does: the pool skeleton put a verb's nouns on the service.

**S4.5 · parse.** Owns `Builders/ParseQuestion.swift`, `Builders/ParseReadings.swift` and a test file for each.

```swift
/// A parse card asking these rows of a word drawn from the pool. Nil only when no word meets every
/// row's draw requirement.
/// Used by: dispatch, the quiz run (again, after it drops a row).
func parseQuestion(asking live: [ParseAxisRule], from pool: WordPool,
                   using random: inout some RandomSource) -> Question?

/// A parse card asking these rows of this word, one row each, in the order given.
/// Used by: parseQuestion(asking:from:using:), its tests.
func parseQuestion(asking live: [ParseAxisRule], about drawn: DrawnWord, in pool: WordPool,
                   using random: inout some RandomSource) -> Question

/// The English of every cell the card's right chips name together that is spelt as the word: the
/// drawn cell's first, then the others in chart order, each reading once.
///     تَنْصُرُ, doer she ✓ you (m) ✓   →   she helps / will help · you (m) help / will help
/// Used by: parseQuestion(asking:about:in:using:), for the sheet's readings.
func parseReadings(of drawn: DrawnWord, rows: [AxisRow], in pool: WordPool) -> [String]
```

A row the card doesn't ask keeps the drawn word's value. Tests owe: a card carries every live row, in card order; the
doer's right chips are exactly the slots spelt like the word; the readings start with the drawn cell's and repeat none.
A mabnī present on a card asking its iʿrāb reads in every mood the row offers, the first leading: يَنْصُرْنَ from the
manṣūb chart is "they (f, 3+) help / will help" first (owner, 2026-11-10).

**Already owned, and called by the builders.**

| what | who writes it | wave |
|---|---|---|
| `singleCorrect(_:among:using:)` | S2.2–2.3 | 2 |
| `WordPool.draw(meeting:using:)`, `ConjugationService.derivedNouns(of:)`, `SeededRandomSource` | S3.1 | 2 |
| `ParseAxisRule.row(for:in:using:)` | S3.2 | 2 |
| `Relevance` | S3.3 | 2 |
| the glossary and `MeaningService` | S4.1 | merged |
| `ChoiceRule`, `ConjugationService.derivedNoun(_:asIfInForm:type:)` | this skeleton | 2 |

Each builder's tests make their own pools with S3.1's walk, `WordPool(plan:lexicon:conjugation:)`, and their own
seeded sources. No shared test helper: four parallel units would all want to own it.

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built or written into section e. Nothing
here is saved, so each is a rename or a reshape. But four units are written against them at once.

### 1 · A function per kind, or one builder protocol

- **JS.** One function per kind, in four files: `produceQuestion(drawn)`, `fromMeaningQuestion(drawn, charts)`,
  `derivativePickQuestion(root, formId)` and its two siblings, `parseQuestion(pool, axes)`. Each rule's `build`
  closure calls one (`relevance.js:48–76`).
- **Spec.** Silent. The pool skeleton gave dispatch a `switch` over `QuestionCategory` (its decision 5).
- **Built.** Six entries and six makers, free functions named after the category they build:
  `case .produce: return produceQuestion(from: pool, using: &random)`. `grade()` and `singleCorrect` are free
  functions too.
- **Alternatives.**
  - (a) A protocol, `QuestionBuilder { static func question(from: WordPool, using: inout some RandomSource) ->
    Question? }`, with a type per kind. Five kinds fit. The parse card doesn't: it needs the live rows, so it would
    keep them as a stored property and be made fresh for each card. And dispatch's `switch` already pairs each kind
    with its builder, so the protocol would be a second pairing.
  - (b) Static functions on `Question`: `.produce(from: pool, using: &random)`. Reads well. But `Question` is a
    Models type, and the builders would sit in its namespace beside its init.
  - (c) Free functions. **Built.**

### 2 · What a builder takes, and what it gives back

- **JS.** Something different for each: a drawn word (produce), a drawn word and the charts (meaning), a root and a
  form (derived), the pool and the live axes (parse). Each returns a question or `null`.
- **Spec.** Silent. The pool skeleton has the produce, meaning and parse builders call the draw.
- **Built.** Every **entry** takes the pool and a random source, and the parse entry the live rows. It finds its own
  word and returns `Question?`. Every **maker** takes the word, the pool and, if it picks or shuffles, the source. The
  word is a `DrawnWord` for a chart cell, a `RootInForm` for a derived noun. The produce and parse makers return a
  `Question`: once the word is drawn, they can't fail. The other four return `Question?`.
  - `produceQuestion(about: تَنْصُرُ, in: pool)` is always a question.
  - `fromMeaningQuestion(about: a word with no English reading, …)` is nil.
- **Never a stand-in.** A builder that can't fill a field makes no question. It never makes one with too few options,
  a `""` gloss or a `""` reading. The gloss is the verb's form's own, which every candidate has. A verb with no
  citation stops the builder: none lacks one today (0 of 626 in the JS), and S4.2's tests should check every candidate.
- **Alternatives.**
  - (a) Makers only, and dispatch draws, as the JS rules do. Dispatch then knows how each kind finds its word.
  - (b) Entries only. A test can't hand a builder the word it wants, so every test is a property over seeds.
  - (c) Both. **Built.** Dispatch calls the entries; the tests call the makers with تَنْصُرُ.

### 3 · How a builder says it couldn't

- **JS.** `null`, at every layer, and each layer tries again: the draw 80 times (`word-pool.js:139`), the meaning
  question 240 times for its wrong options (`from-meaning.js:59`), the derived kinds 60 verbs (`derived.js:129`), the
  stream 250 empty tries in a row (`quiz-run.js:35`).
- **Spec.** Silent. The parse card must never drop a row to make a word fit (`questions.md:80–81`).
- **Built.** `nil`. Every budget stays where the JS has it, so a builder gives up after its own tries and the run
  counts the nils. A parse entry's nil always means the draw found no word, so the run can drop a row (pool decision 9).
- **Alternatives.**
  - (a) A typed reason: `.noWordMeetsEveryRow`, `.tooFewWrongOptions(found: 1)`, `.noReading`. Tests could check
    why. But only the parse reason changes what the run does, and it is the parse builder's only one.
  - (b) `throws`. An error for an outcome that is expected and retried.
  - (c) Builders that never give up. The 250 would then hide in six places.

### 4 · What the builders share, and no helper that hides a branch

- **JS.** `question()`, the prompt makers, `singleCorrect`, `feedbackOf`, `shuffle` and `rand` (`question.js`). Each
  builder writes its own explanation sentence with the glossary's labels.
- **Spec.** Silent on how builders share code. Labels are printed as the registry has them (`questions.md:26–28`), and
  the Question and Answer skeleton gave every label to the glossary (its decision 8).
- **Built.** Nothing new is shared. A builder makes its options with `AnswerOption`'s init, all four fields written out
  where it makes them, and hands them to `singleCorrect`. A meaning option, written as S4.3 will write it:
  ```swift
  AnswerOption(key: .word("تُنْصَرُ"), wordSpec: نصر · I · present passive marfūʿ · 3fs,
               isCorrect: false, governingParticle: nil)
  ```
  Each builder's sentences are in its own file. Every piece of them already has one owner: the labels are the
  glossary's, the readings and particles `MeaningService`'s, the citation the service's, "Form II" `VerbForm.name`.
  No sentence is said by two units. The one sentence two kinds share, "مُسْتَخْرِج is the اسْم فَاعِل of اِسْتَخْرَجَ
  يَسْتَخْرِجُ." (`derived.js:65`, `:86`), is S4.4's alone.
- **Alternatives.**
  - (a) Option makers: `wordOption(_:madeFrom:particle:)` and `chip(_:)`. Shorter. But each hides which of the four
    fields it leaves `nil`, which is the branch between a word and a chip (checklist 7).
  - (b) One `QuestionWording` file of every sentence. One home for English, but one file four units edit at once.
  - (c) A wording file per builder, beside it. Each unit owns its own. One more file each, for one to three sentences.

### 5 · The choice kinds declare their pick and their option count

- **JS.** The pick is declared on each choice response (`choiceResponse(select, …)`, `question.js:127`), as Swift's
  is, and a one-pick choice with two right options takes either (owner, 2026-11-10). The counts are numbers in
  the code: `OPTION_COUNT = 4` (`from-meaning.js:42`), `.slice(0, 3)` and `< 2` (`derived.js:51–52`, `:113–114`).
- **Spec.** `select` is declared on the kind (`02-quiz.md:109`, D-60), and the table gives each kind's options: up to
  4, 3, up to 4 forms, up to 4 (`questions.md:85–91`). `Response.choice` says its rule is "the kind's, copied when the
  question was made". Nothing declared it until now.
- **Built.** `ChoiceRule`, one row per choice kind, named after it. A builder reads its own row by name, so a row
  carries no category:
  ```swift
  static let derivedKind = ChoiceRule(selectionRule: .one, wrongOptionRange: 1...2)
  static let fromMeaning = ChoiceRule(selectionRule: .one, wrongOptionRange: 2...3)
  ```
  A builder reads `ChoiceRule.fromMeaning.wrongOptionRange`: it looks for three wrong options and gives up below two.
  Every kind is one pick. `singleCorrect` makes the options of three of them. Which derivative makes its own, since a
  noun spelt as both participles, such as مُشْتَقّ, has two right types and only the maṣdar wrong. Each builder's tests
  check its question carries its rule.
- **Alternatives.**
  - (a) Numbers in each builder, as the JS has them. One fewer type. The owner checks four files against the spec's
    table instead of one.
  - (b) Fields on `QuestionRule`. That type is the pool skeleton's and fixed, and it says when a kind is live, not how
    it is offered.
  - (c) A table. **Built.** It counts wrong options, not all options, because that is what a builder collects.

### 6 · The which-form question's wrong forms: "this root's noun as if in form F"

- **JS.** A wrong form must write a different noun, or the question has two right answers. To ask a form the root
  isn't used in, the builder copies the root with every form filled in: `{ trans: true, bab: root.forms[formId]?.bab
  ?? DEFAULT_BAB }` (`derived.js:98–113`). Swift can't: `Root`'s init is internal to SarfCore.
- **Spec.** Silent on how. The wrong options are other forms (`questions.md:89`).
- **Built.** One public SarfCore function:
  ```swift
  service.derivedNoun(نصر, asIfInForm: .ii, type: .ismFail)     // مُنَصِّر, made up
  service.derivedNoun(نصر, asIfInForm: .viii, type: .ismMaful)  // nil: its own Form VIII takes no object
  ```
  In a form the root is used in, it is the root's own noun. In another, the root gets a made-up entry for that form:
  it takes an object, and has no bāb, no maṣdar and no meaning. Measured over the lexicon, against the JS's own copy:
  - **It matches.** Every root, every form but IX, every noun type: 4,482 nouns, in the fixture. Sālim, mahmūz,
    muḍāʿaf and ajwaf, on their engines, give the JS's noun for all of them.
  - **No noun needs the bāb.** With no bāb, or with each of the six, the JS gives the same noun for all 2,604 made-up
    ones. So the copy's bāb never depended on which form was asked, and Swift guesses none.
  - **Not on the corpus.** Mithāl and nāqiṣ still read from the corpus, which has no noun for a form a root isn't used
    in. Until their engines are on (R4, R6, now), the which-form question has fewer wrong forms for them. The test
    switches to comparing them with the JS the moment they are.
- **Alternatives.** Measured over the 1,486 questions the lexicon can ask, each with eight other forms to weigh:
  - (a) A public init on `Root` and `RootForm`, and the builder makes the copy, as the JS does. Then any screen can
    make a root with forms it doesn't have.
  - (b) The pattern on ف ع ل, `waznOfDerived`, which already exists. No new function. But it disagrees with the JS on
    1,082 of the 11,888 forms weighed. A Form I maṣdar has no pattern, so Form I is never a wrong option for a maṣdar
    (418): for تَكْتِيب, Form I is never offered, though كتب's Form I maṣdar is كِتَابَة. And it offers forms where
    the JS writes no noun (664). In 507, the root uses the form without an object, so it has no ism mafʿūl there: Form
    VI for مَكْتُوب, though كتب has no ism mafʿūl in VI. The other 157 are Form VIII, which the JS doesn't write when
    the fāʾ assimilates its tāʾ (151, as for دعو and ضرب) or for ءخذ (6).
  - (c) Only the forms the root is used in. 277 of the 1,486 questions (19%) then have fewer than two wrong forms and
    can't be asked.
  - (d) The SarfCore function. **Built.**

### 7 · Form I as a wrong form, for a root with no Form I

- **JS.** Offered. The copy's Form I takes `au`, the default bāb (`derived.js:105`).
- **Plan.** "S4's derived builder must treat a missing bāb as 'no decoy from this form'", because a guessed bāb "can
  pass for a real form" (`IOS_PORT_PLAN.md:447`).
- **Measured.** Seven roots have no Form I: شرك, حمر, صلو, لبي, أدي, وصي, وري. Five of them ask which-form questions,
  23 in all; وصي and وري are lafīf, which has no engine, so they have no nouns. Form I is a wrong form that writes a
  different noun in 14 of the 23. Without it, none of the 23 drops below two wrong forms. And the guess never reaches
  a noun (decision 6): شرك as if in Form I gives شَارِك and مَشْرُوك whatever the bāb, and no maṣdar.
- **Built.** Offered, as the JS does. The made-up Form I has no bāb, so nothing is guessed, and to a student Form I is
  a wrong form like any other the root isn't used in. The JS needs no change.
- **The other way.** Refuse Form I for a root with no Form I, as the plan's line says. Fourteen questions lose one
  option they could offer. It is one condition in S4.4's maker.

### 8 · The readings on a parse card's sheet

- **JS.** One: the drawn cell's (`parse.js:72`). تَنْصُرُ reads "she helps / will help" though the card grades she
  and you (m) right.
- **Spec.** Every valid reading: "she helps / will help" · "you (m) help / will help" (`02-quiz.md:207–210`). The
  Question and Answer skeleton made `readings` a list and left this choice to the parse builder.
- **Measured** on the widest pool the JS can make (626 verbs, forms I–VIII and X, all nine charts, 54,566 cells).
  Readings per cell, every collapse counted: one 28,711 · two 16,646 · three 2,727 · four 976 · six 5,466 · eight 16 ·
  twelve 24. The most is تُرَادَّا, muḍāʿaf Form III: three slots, two moods, two voices.
- **Built.** Every reading the card grades right: the English of every cell its right chips name together that is
  spelt as the word. The drawn cell's comes first, then the others in chart order, each once.
  - تَنْصُرُ: two, by the doer.
  - يَكْتُبَا: "they two (m) will not write" · "they two (m) did not write", by the iʿrāb.
  - يُرَادُّ: "he gives back / will give back" · "he is being given back / will be given back", by the voice.
  - A row the card doesn't ask keeps the drawn word's value, so a pool with one voice never adds a reading by voice.
- **Alternatives.**
  - (a) The drawn cell's alone, as the JS has it. A card that grades two answers right reads one of them.
  - (b) The doer's collapse only. At most three readings, and 17,091 cells have two or more. A dual manṣūb then reads
    "will not" and never "did not", though the card grades majzūm right too.
  - (c) Every collapse. **Built.** 5,466 cells, one in ten, list six readings: nearly all a dual's three slots, each
    manṣūb and majzūm. The sheet must lay out a list that long.
- **Kept as the JS has it.** A mabnī muḍāriʿ is read through its drawn chart's particle: يَنْصُرْنَ from the manṣūb chart
  reads "they (f, 3+) will not help". It is a `FUTURE FIX` for S4.5.

### 9 · Who finds the word

- **JS.** The rule's `build` draws for produce and meaning (`relevance.js:67`, `:75`). The parse builder draws for
  itself, with every live axis's requirement (`parse.js:39–40`). `drawDerived` picks verbs for the derived kinds.
- **The pool skeleton.** The produce, meaning and parse builders call the draw; the derived builders pick their own
  verb and keep their own retry (its decision 17); the quiz run draws again when a parse draw fails.
- **Built.** As the pool skeleton has it: each entry finds its own word. After a parse entry's nil, the run draws
  again itself, one requirement left out at a time, to find the row to drop, then calls the entry again with fewer rows.
  - The first-open pool asks Form, Tense and the doer: `parseQuestion(asking: those three, from: pool, using:)` draws
    with `[.anotherSlotIsSpeltDifferently]`.
- **The cost.** The run's probe finds a word and throws it away; the entry draws a new one. The second draw has fewer
  requirements, so it rarely fails.
- **Instead.** The parse entry takes the drawn word, and dispatch or the run always draws. Nothing is drawn twice.
  But that changes the pool skeleton's picture, and the run then owns the draw for every kind.

### Other decisions

| # | Built | Instead | Why |
|---|---|---|---|
| 10 | The builders are internal: dispatch calls them | public | no screen makes a question (Question and Answer, decision 13) |
| 11 | Each is named after its category: `derivedPickQuestion` | the JS's `derivativePickQuestion` | a builder's name is the id of what it builds |
| 12 | A derived-noun question's `wordSpec` is the verb in its form at `.derivedNoun(type:)` | — | the repeat key, vocabulary and the stats read it |
| 13 | The pick-the-derivative card's verb is the past he-form, conjugated: اِسْتَخْرَجَ | cut from the citation at its first space (`derived.js:59`) | not a guess from a string's shape |
| 14 | An empty list of rows stops the parse entry | nil, as the JS (`parse.js:33`) | relevance with no live row counts no question, so Start is off; a call with none is a mistake in the code |
| 15 | A list is read in its type's case order before a random pick: a verb's nouns, a root's forms | object key order, as the JS | a seed then gives the same question every run (pool decisions 7 and 18) |
| 16 | The made-up noun's file sits beside SarfCore's test target and is read from the test's own path | a bundled test resource | a test target with resources gets its own `Bundle.module`, and every SarfCore test that reads `roots.json` or the corpus would stop finding them. Tried in scratch |

---

## Not in this skeleton, and whose it is

- **Dispatch's `switch`, the stream, the repeat key**: the quiz run's skeleton (S4.6–4.7). It calls the six entries of
  section e.
- **When the run gives up, and which row it drops**: the quiz run's skeleton. Pool decision 9 has its default.
- **`singleCorrect`'s body**: S2.2–2.3.
- **The draw, `derivedNouns(of:)` and the seeded source**: S3.1. **Each row's chips**: S3.2.
- **Every label, ask and hint**: the glossary (S4.1, merged).
- **The tips' table**: S4.8. It reads what section d puts on each question.
- **Merging which-derivative and which-form into one card**: out of scope, the spec says (`questions.md:93–95`).
