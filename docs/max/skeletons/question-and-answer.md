# Skeleton · Question and Answer

*The shape of one question and one answer. Every saved answer stores both, so this shape is hard to change later.*
*The Swift is in `ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/`. It holds no logic. S2.2–2.3 fill it.*

**How to read it.** Section f, the decisions, is what needs you. Decision 17 is the newest. Sections a and d are the proof that every field is
needed. Paths below are short: `parse.js` is `web-prototype/js/quiz/builders/parse.js`, `02-quiz.md` is
`product-spec/screens/02-quiz.md`, and so on.

---

## a · What asks these types

Every question a consumer asks of a Question or an Answer. **have**: the JS answers it today. **new**: the spec asks
and the JS does not. Section d traces each field back to these numbers.

### The four builders

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Which axes does this card ask, in which order? | have | `parse.js:52` | `Response.parse(rows:)`, `AxisRow.axis` |
| 2 | Does a row take one chip or several? | have | `parse-axes.js:79`, `question.js:146` | `AxisRow.selectionRule` |
| 3 | Which options are right? | have | `parse-axes.js:86`, `question.js:122` | `AnswerOption.isCorrect` |
| 4 | What does each option stand for, as graded and saved? | have, as a string | `question.js:107`, `derived.js:51` | `AnswerOption.key` |
| 5 | Which word was drawn? | have | `parse.js:69`, `word-spec.js:62` | `Question.wordSpec` |
| 6 | What is the one spelling accepted? | have | `produce.js:44` | `Response.typed(acceptedWord:)` |
| 7 | Which particle goes before each option's verb? | have, joined to it | `from-meaning.js:76`, `:92` | `AnswerOption.governingParticle` |
| | | new, kept apart | `02-quiz.md:180` | |
| 8 | What does the card show? | have | `question.js:74–94` | `Question.prompt` |
| 9 | What does the sheet say afterwards? | have | `question.js:169` | `Question.feedback` |
| 10 | Where do the random picks and shuffles come from? | new | `IOS_PORT_PLAN` S3.1 | `RandomSource` |

### Dispatch and the quiz run

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 11 | Which kind of question is this? | have | `relevance.js:41–70` | `Question.category` |
| 12 | Which quiz type is it in? | have | `question.js:55`, `store.js:60` | `Question.quizType`, computed |
| 13 | Is it a repeat of one of the last 30? | have | `quiz-run.js:41`, `questions.md:194` | `category` and `wordSpec`, both `Hashable` |
| 14 | Grade what the student did. | have | `quiz-run.js:110`, `grading.js:58` | `Submission` → `grade()` → `Answer` |
| 15 | How many words are right so far? | have | `quiz-run.js:98` | `Answer.isCorrect` |
| 16 | When was it answered? | have, from a clock inside grading | `grading.js:24` | `Answer.answeredAt`, handed to `grade()` |

### The Quiz screen and its answer sheets

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 17 | Which prompt card do I draw? | have | `quiz.js:33–62` | the `Prompt` case |
| 18 | Which answer sheet do I draw? | have | `quiz.js:64` | the `Response` case |
| 19 | Does one tap answer, or is it a checklist with Check? | have for a row | `quiz.js:94` | `selectionRule`, on a row and on `.choice` |
| | | new for the other types: declared, not counted | `02-quiz.md:109`; JS counts at `question.js:158` | |
| 20 | What does each chip or option say? | have, saved on the option | `quiz.js:89`, `:182` | the typed `key`, named by the glossary |
| 21 | What sentence sits above the options? | have, saved on the prompt | `question.js:74` | `category`, named by the glossary |
| 22 | Which of the six states is each option in? | have, four of them | `quiz.js:129–138`; six at `02-quiz.md:146` | `AnswerOption.isCorrect` and the picked keys |
| 23 | Which rows went wrong? | have | `quiz.js:304–319`, `02-quiz.md:195` | `AxisJudgement.isCorrect` |
| 24 | Where did a typed answer go wrong? | have | `quiz.js:245` | `GivenAnswer.typed(text:divergeAt:)` |
| 25 | Which letters turn red once graded? | have, typed only | `quiz.js:322` | `divergeAt`, `governingParticle` |
| | | new, the particle too | `02-quiz.md:177–180` | |
| 26 | Which readings does the sheet show? | have, one | `quiz.js:252` | `Feedback.readings` |
| | | new, every one | `02-quiz.md:207–210` | |
| 27 | What does the explanation say? | have | `quiz.js:253` | `Feedback.explanation` |
| 28 | Is there a Full table, and which cells are outlined? | have, one slot | `quiz.js:277` | `wordSpec.position`, the doer row's `correctKeys` |
| | | new, every right doer slot | `02-quiz.md:234–235` | |

### Grading

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 29 | Which mode is this answered in? | have | `grading.js:61`, `:88` | the `Response` case |
| 30 | What exactly is the right set? | have | `grading.js:89` | `isCorrect` on each option |
| 31 | What spelling is accepted? | have | `grading.js:109` | `acceptedWord` |

### Tips

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 32 | Was this verdict wrong? | have | `tips.js:292` | `isCorrect`, on the answer or the row |
| 33 | Which category is this verdict? | have | `tips.js:293` | `JudgementCategory`, from the row's `axis` or the `category` |
| 34 | What was picked, and what was wanted? | have | `tips.js:45–46` | `picked`, and the right options' keys |
| 35 | Which tense, mood and slot was the word? | have | `tips.js:82`, `:178`, `:261` | `wordSpec` |
| 36 | What was typed, what was right, and where they split? | have | `tips.js:244–254` | `text`, `acceptedWord`, `divergeAt` |

### Results

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 37 | How many words were right? | have | `results.js:37`, `05-results.md:14` | `Answer.isCorrect` |
| 38 | By question: right and total per category. | have | `results.js:54–63`, `05-results.md:49` | each verdict's `JudgementCategory` and `isCorrect` |
| 39 | The miss card's word. | new | `05-results.md:35`, `:60` | the prompt's text, the right option, or `acceptedWord`. For a meaning question, the right option's `governingParticle` and `key` joined by a space: `لَمْ يُعَلِّمَا` |
| 40 | The miss card's reading. | have, one | `results.js:74` | `Feedback.readings` |
| | | new, every one | `05-results.md:36` | |
| 41 | Which rows were missed, what was said, and what it is. | new | `05-results.md:37`, `:41` | `AxisJudgement`, and the row's options |
| 42 | A typed miss, with its letter marked. | new | `05-results.md:37`, `:40` | `divergeAt` |
| 43 | Is there a *See the table* link? | new | `05-results.md:43` | `wordSpec.position` |
| 44 | *Drill these again*: ask it again, options in order. | new | `05-results.md:72` | the embedded `Question` |
| 45 | Vocabulary: one entry per root and slot, the word with its particle. | have | `results.js:75`, `05-results.md:60` | `wordSpec.rootKey`, `wordSpec.slot`; the word as in 39 |

### The history index and Home's stats

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 46 | The flat columns: root, form, verb type, bāb, tense, voice, mood, slot, derived noun. | have | `store.js:57–59` | `wordSpec` |
| 47 | The quiz type column. | have | `store.js:60` | `Question.quizType` |
| 48 | The category and verdict, one row per parse row. | have | `store.js:70–71` | each verdict's `JudgementCategory` and `isCorrect` |
| 49 | When it was answered. | have | `store.js:61` | `Answer.answeredAt` |
| 50 | The whole answer, to show it again and to profile distractors. | have | `store.js:62–66`, `history-and-stats.md:120–121` | `Answer` holds the `Question`; for word options, see 54 |
| 51 | Confusion pairs: wanted → picked. | have, but not for parse | `queries.js:136` | the right options' keys and `picked`, per verdict |
| 52 | Streak, this week, accuracy. | have | `queries.js:24–54` | `answeredAt`, `isCorrect`, through the index |
| 53 | The weakest question, by its label. | have | `queries.js:64–77`, `01-home.md:67` | `JudgementCategory`, through the index |
| 54 | Which word was each word option: did the student pick the near miss or the far one? | new | `history-and-stats.md:118` (Q21), `TECHNICAL_PLAN` B.3 | `AnswerOption.wordSpec` |

*Row 51:* the JS reads `answer.expected`, which is `null` on a parse answer. So today a parse card adds no confusion
pairs. With the per-row verdicts here, it can.

---

## b · The types, and how they nest

```
 Answer                                   saved whole, forever
 ├ question    Question
 │  ├ category   QuestionCategory           parse · derivedPick · derivedKind · derivedForm · produce · fromMeaning
 │  │                └ .quizType ─▶ QuizType     computed, never saved
 │  ├ wordSpec   WordSpec                   (S2.1) rootKey · form · verbType · bab · position
 │  ├ prompt     Prompt
 │  │   ├ .word(text, gloss)                    parse
 │  │   ├ .spec(gloss)                          produce        tiles and pills come from wordSpec
 │  │   ├ .meaning(reading)                     fromMeaning    no Arabic, by construction
 │  │   ├ .derivedRequest(verb, gloss)          derivedPick
 │  │   └ .derivedWord(text, gloss)             derivedKind, derivedForm
 │  ├ response   Response
 │  │   ├ .choice(selectionRule, options: [AnswerOption])
 │  │   ├ .typed(acceptedWord)
 │  │   └ .parse(rows: [AxisRow])
 │  │                   └ AxisRow   axis: ParseAxis · selectionRule · options: [AnswerOption]
 │  │                                                                    └ AnswerOption
 │  │                                                     key: OptionKey · wordSpec? · isCorrect · governingParticle?
 │  │                                                       └ form · tense · irabState · voice
 │  │                                                         pronounSlot · derivedNounType · word
 │  └ feedback   Feedback                   readings: [String] · explanation
 ├ given       GivenAnswer
 │   ├ .choice(picked: [OptionKey])
 │   ├ .typed(text, divergeAt: Int?)
 │   └ .parse(rows: [AxisJudgement])        axis · picked: [OptionKey] · isCorrect
 ├ isCorrect   Bool                         the whole question's verdict
 └ answeredAt  Date

 Not saved:
   Submission ──▶ grade(question, submission, answeredAt) ──▶ Answer
   RandomSource ──▶ the pool, the builders, every shuffle
   JudgementCategory ◀── ParseAxis (a row's verdict)  or  QuestionCategory except parse (a whole question's)
```

A parse answer, as saved, trimmed to two rows. Keys are in reading order here; the saved bytes sort them.

```json
{ "answeredAt": "2026-11-04T09:30:00Z",
  "given": { "parse": { "rows": [
      { "axis": "tense", "isCorrect": true,  "picked": [ { "tense": "mudari" } ] },
      { "axis": "doer",  "isCorrect": false, "picked": [ { "pronounSlot": "3fs" } ] } ] } },
  "isCorrect": false,
  "question": { "category": "parse",
    "prompt": { "word": { "gloss": "to help", "text": "تَنْصُرُ" } },
    "response": { "parse": { "rows": [ …,
      { "axis": "doer", "selectionRule": "many", "options": [
          { "isCorrect": false, "key": { "pronounSlot": "3ms" } },
          { "isCorrect": true,  "key": { "pronounSlot": "3fs" } },
          { "isCorrect": true,  "key": { "pronounSlot": "2ms" } } ] } ] } },
    "feedback": { "readings": [ "she helps / will help", "you (m) help / will help" ], "explanation": "…" },
    "wordSpec": { "rootKey": "نصر", "form": "I", "verbType": "salim", "bab": "au", "position": { … } } } }
```

The full JSON of five questions and five answers is pinned in `QuestionSamples.swift` and `AnswerStorageTests.swift`.

---

## c · The files

All in `SarfQuiz/Models/`, one type per file. Lines are the file's whole length.

| file | owns | lines |
|---|---|---|
| `QuestionCategory.swift` | the six kinds of question, and each one's quiz type | 35 |
| `ParseAxis.swift` | the five rows of a parse card, in card order | 20 |
| `JudgementCategory.swift` | the ten categories one verdict counts in, made from an axis or a category | 49 |
| `IrabState.swift` | the iʿrāb row's four answers: raf, nasb, jazm, mabni | 15 |
| `SelectionRule.swift` | one pick or many | 16 |
| `OptionKey.swift` | what an option stands for, and how a key is saved | 93 |
| `AnswerOption.swift` | one option: key, the word it is, right or not, its particle | 41 |
| `AxisRow.swift` | one parse row as offered, and its right keys | 38 |
| `Prompt.swift` | the five prompt kinds | 35 |
| `Response.swift` | the three response modes | 22 |
| `Feedback.swift` | the readings and the explanation | 27 |
| `Question.swift` | one question as asked | 51 |
| `Submission.swift` | what the run hands `grade()`; not saved | 19 |
| `AxisJudgement.swift` | one parse row, judged | 29 |
| `GivenAnswer.swift` | what was given, one case per mode | 27 |
| `Answer.swift` | one question answered | 37 |
| `RandomSource.swift` | the protocol every random choice takes | 14 |

Tests, in `Tests/SarfQuizTests/`: `QuestionVocabularyTests` (every raw value, and how the ids map),
`OptionKeyTests` (each key's saved form, and what is refused), `QuestionStorageTests` and `AnswerStorageTests`
(the pinned JSON, read-back, refusals), `SubmissionTests` (the order of taps is not part of a pick),
`RandomSourceTests` (a source is `Sendable` and the standard shuffles take it), `QuestionSamples` (the five sample
questions they share) and `SavedJSON` (how the tests write a saved value: sorted keys, ISO dates).

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `Question` | `category` | 11, 21 |
| | `wordSpec` | 5, 13, 28, 35, 43, 45, 46 |
| | `prompt` | 8, 17, 39 |
| | `response` | 18, 29 |
| | `feedback` | 9 |
| | `quizType` *(computed from `category`)* | 12, 47 |
| `Prompt` | `.word(text, gloss)` · `.derivedWord(text, gloss)` | 17, 39 |
| | `.spec(gloss)` · `.meaning(reading)` · `.derivedRequest(verb, gloss)` | 17 |
| `Response` | `.choice(selectionRule:)` | 19 |
| | `.choice(options:)` | 3, 4, 20, 22, 44 |
| | `.typed(acceptedWord:)` | 6, 31, 36, 39 |
| | `.parse(rows:)` | 1 |
| `AxisRow` | `axis` | 1, 33 |
| | `selectionRule` | 2, 19 |
| | `options` | 3, 20, 22, 41 |
| | `correctKeys` *(computed)* | 28, 30, 34, 41, 51 |
| `AnswerOption` | `key` | 4, 20, 22 |
| | `wordSpec` | 54 |
| | `isCorrect` | 3, 22, 30 |
| | `governingParticle` | 7, 25, 39 |
| `Feedback` | `readings` | 26, 40 |
| | `explanation` | 27 |
| `Answer` | `question` | 44, 50 |
| | `given` | 22, 23, 24, 34 |
| | `isCorrect` | 15, 32, 37, 52 |
| | `answeredAt` | 16, 49, 52 |
| `GivenAnswer` | `.choice(picked:)` | 22, 34, 51 |
| | `.typed(text:)` | 24, 36, 42 |
| | `.typed(divergeAt:)` | 24, 25, 36, 42 |
| | `.parse(rows:)` | 23, 41 |
| `AxisJudgement` | `axis` | 33, 38, 48 |
| | `picked` | 22, 34, 41 |
| | `isCorrect` | 23, 32, 38, 48 |
| `Submission` | each case | 14 |
| `JudgementCategory` | the type | 33, 38, 48, 53 |
| `RandomSource` | the protocol | 10 |

**What the JS has that is not here**, because no question above needs it saved:

| JS field | why it went | the question it served now reads |
|---|---|---|
| `prompt.ask` | it follows from the category | 21: the glossary, by `category` |
| option `en` and `ar` | they follow from a typed key | 20: the glossary, by `key` |
| row `label` | it follows from the axis | 23, 41: the glossary, by `axis` |
| `prompt.radicals`, `prompt.chips` | they are the word spec's facts | 17: `wordSpec` |
| choice and row `correct: [...]` | a right answer is a fact of its option | 3, 30: `isCorrect` |
| answer `expected` | it is the question's right options | 34, 51: `correctKeys` |
| answer `axis: null` | a whole answer is not about an axis | 33: `JudgementCategory` |
| answer `parts`, `divergeAt` at the top | each belongs to one mode | 23, 24: inside `GivenAnswer` |
| `quizType` saved beside `category` | the category says it | 12: computed |
| `accepted: [word]` | grading reads only the first | 31: `acceptedWord` |

---

## e · What the next unit fills

Signatures only. S2.2–2.3 write the bodies.

```swift
// Grading.swift
/// The one judge of an answer: matches the submission to the question's response, and dates it.
/// Used by: the quiz run.
public func grade(_ question: Question, _ submission: Submission, answeredAt: Date) -> Answer
```
Choice and each parse row: the picked set must equal the right set. Typed: NFC, trim, then equal to `acceptedWord`,
with `divergeAt` from `ArabicText.firstDifferingCluster`. A submission the screen can't send is a programming error,
and stops: one in another mode than the question, a pick it never offered or for a row it doesn't ask, a blank row
or choice, two picks where one is asked, or a word that is blank once trimmed.

```swift
/// One right option among wrong ones, shuffled together; a tap answers it.
/// Used by: the from-meaning and derived builders.
func singleCorrect(_ right: AnswerOption, among wrong: [AnswerOption],
                   using random: inout some RandomSource) -> Response
```
It checks that `right` is right, every `wrong` is not, and no key repeats. It returns `.choice(selectionRule: .one, …)`.

```swift
extension Answer {
    /// Each verdict in this answer and what it counts toward: one per parse row, or one for the whole question.
    /// Used by: the saved answers' index, Results' By question, the tips.
    public var verdicts: [(category: JudgementCategory, isCorrect: Bool)] { get }
}
```
One owner for what the JS does in three places (`store.js:70`, `results.js:58`, `quiz.js:267`).

**The shuffles.** There is no function of our own. `options.shuffled(using: &random)` and
`items.randomElement(using: &random)` come from the standard library, because a `RandomSource` is a
`RandomNumberGenerator`.

**With the pool (S3.1), not the next unit:**

```swift
extension SystemRandomNumberGenerator: RandomSource {}   // the app's source
struct SeededRandomSource: RandomSource { init(seed: UInt64) }   // the tests' source
```

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built. Nothing is saved yet, so any of
these is free to change now. After S7 ships, each is a migration.

### 1 · An option's key: a typed value, or a string

- **JS.** A key is a string. What it means depends on the row it sits in. So each option also carries its labels,
  written in when the question is made: `{ valueKey: '3fs', en: 'she', ar: 'هِيَ' }`.
- **Spec.** Value keys, never positions (`questions.md:141`). It does not say typed.
- **Built.** `AnswerOption(key: .pronounSlot(.p3fs), isCorrect: true, governingParticle: nil)`, saved as
  `{"isCorrect":true,"key":{"pronounSlot":"3fs"}}`. The key says what it is.
- **A finding.** The key's type follows *what is chosen*, not the mode. The choice mode alone chooses words, noun
  types and forms. So a key typed per mode would still need several kinds. It is one enum of seven cases.
- **What follows.** No labels are saved. The glossary names a typed key, and a word is its own label. A fix to the
  glossary shows in old answers too.
- **Alternatives.**
  - (a) A string, as the JS has it. The smallest port. The labels must then be saved, and a Tense row could hold
    `"3fs"` with nothing to notice.
  - (b) One `OptionKey` enum. **Built.** A row could still mix kinds; the parse builder's property tests check
    every chip is its row's kind.
  - (c) A generic row per axis, `AxisRow<Tense>`, and choice responses split by key type. A tense row can't hold a
    slot at all. But it makes six response cases for three modes, and every screen and tip switches over more.

### 2 · The sheet's reading: every valid reading, or one

- **JS.** One string, the drawn cell's. تَنْصُرُ reads *"she helps / will help"* only (`parse.js:72`).
- **Spec.** Every valid reading: *"she helps / will help" · "you (m) help / will help"* (`02-quiz.md:207–210`). A
  card that grades هِيَ and أَنْتَ both right, then reads one of them, contradicts itself.
- **Built.** `Feedback.readings: [String]`. One entry for most words, two for تَنْصُرُ. Empty when a word has no
  English reading, as some derived nouns don't; never `""`.
- **Alternative.** One string with the readings joined by ` · `. The sheet and Results would then split it to
  lay them out.
- **Left to the parse builder.** Which collapses add readings (doer surely; voice and iʿrāb too?) and their order.
  The default it should take: the drawn cell's reading first.
- **Results' vocabulary**, the default for it: one entry per root and drawn slot, beside every reading, as the
  sheet shows them. A reading is not tied to a cell of its own. If vocabulary should list تَنْصُرُ once per reading
  instead, each reading would carry its own `WordSpec`.

### 3 · A meaning option's particle: apart from the verb, or joined

- **JS.** One string, `ar: 'لَنْ تُنْصَرَ'`, with the bare word as the key (`from-meaning.js:76`, `:92`).
- **Spec.** Once graded, the particle is red in every option (`02-quiz.md:180`, the AnswerOption preview).
- **Built.** `key: .word("تُنْصَرَ")`, `governingParticle: "لَنْ"`. The screen prints them side by side and colours
  the particle. An ungoverned option has `nil`.
- **Alternatives.**
  - (a) Joined, as the JS has it. To colour it, the screen would split at the first space: a guess from the
    string's shape.
  - (b) Apart, as the text shown. **Built.**
  - (c) Apart, as a typed id from the particle registry (`lan`, `lam`). Results could then name the particle's rule.
    But that registry arrives with the meanings in S4.1, in SarfCore, so this skeleton would wait on it.

### 4 · The saved category vocabulary

- **JS.** Strings. A question's `category` is a rule id. A parse row's `axis` is an axis id. A history row's
  `category` is either: `{ axis: 'doer', … }` on a part, `{ category: 'doer', correct: false }` on its history row.
- **Spec.** One vocabulary: a part's `axis` "is the same `category` vocabulary the registry, the stats breakdown and
  the tip registry already use" (`questions.md:146`), and the index fans a parse answer out into one row per axis,
  each with "that part's `category`" (`history-and-stats.md:33–35`). One untyped id space, eleven strings.
- **Checked against the JS.** The rule ids are `parse`, `derivedPick`, `derivedKind`, `derivedForm`, `produce`,
  `fromMeaning` (`relevance.js:41–70`). The axis ids are `form`, `tense`, `mood`, `voice`, `doer`
  (`parse-axes.js:79–166`). The tips use the ten that are not `parse` (`tips.js`).
- **Built.** Three enums, with the JS ids as raw values.
  - `QuestionCategory`, six cases, on the question.
  - `ParseAxis`, five cases in card order, on each row.
  - `JudgementCategory`, ten flat cases, for one verdict: what the index, the tips, By question and Home's weakest
    question group by. It is made from an axis, or from a category other than `parse`.
  - A test checks the axis ids and the category ids never overlap, and together make the ten. Another checks each
    verdict is saved under its source's own id.
  - **Where it departs from the spec:** the saved strings are the spec's, letter for letter. What differs is the
    typing. The spec's one vocabulary becomes three types, so a question can't be `.doer` and a row can't be
    `.produce`. Example: the spec's `category: 'doer'` on an index row is `JudgementCategory.doer` here, saved as
    `"doer"`.
- **Alternatives.**
  - (a) Strings, as the JS has it.
  - (b) One flat enum of eleven for everything. Then a question could be `.tense`.
  - (c) `JudgementCategory` as `.axis(ParseAxis)` or `.question(QuestionCategory)`. No id is written twice. But
    `.question(.parse)` can be built, and the saved column nests.
- **Kept as the JS has it.** The axis id is `mood` while its row reads *Iʿrāb*. The id is saved; the label is the
  glossary's.

### 5 · `RandomSource`: one protocol every random choice takes

- **JS.** `Math.random()`, called directly in five places (`question.js:43–52` and the builders). Nothing is
  seeded, so a test can't ask for the same draw twice.
- **Spec.** Nothing. **Plan.** An injectable source, so tests are deterministic (`IOS_PORT_PLAN` S3.1).
  `PORT_INVENTORY` §1.8 says to "thread a `RandomNumberGenerator` through the builders". The JS
  `const formId = rand(forms)` (`from-meaning.js:60`) becomes `forms.randomElement(using: &random)`, with
  `random: inout some RandomNumberGenerator`.
- **Built.** `public protocol RandomSource: RandomNumberGenerator, Sendable {}`. The pool, each builder and every
  shuffle take `inout some RandomSource`: the same call, `forms.randomElement(using: &random)`, with a named type.
  The app passes the system's generator; tests pass a seeded one. Both come with the pool. A test checks every source
  is `Sendable` and that the standard shuffles take one.
- **Alternatives.**
  - (a) A closure `() -> Double`, like `Math.random`. Tiny. But the standard shuffles can't take it.
  - (b) Plain `RandomNumberGenerator`. It works the same. But the quiz's source has no name, and nothing makes it
    `Sendable` for the pool's work off the main thread.
  - (c) A class passed by reference. No `inout` at call sites. But one mutable object shared across threads.
- **One caveat.** The standard library does not promise the same shuffle for a seed across Swift versions. Tests
  should pin properties of a draw, not its exact order.

### 6 · How an answer says its mode, and where its time comes from

- **JS.** One flat object. `given`, `expected`, `parts`, `divergeAt` and `axis` are each `null` when they don't
  apply (`grading.js:66–133`). Which mode it was is read from which are `null`. A typed miss:
  `{ given: ['يَنْصُرُ'], expected: ['يَنْصُرَ'], parts: null, divergeAt: 3, axis: null, correct: false }`.
- **Built.** `GivenAnswer` has one case per mode. `divergeAt` exists only on a typed answer. The same miss:
  `"given":{"typed":{"divergeAt":3,"text":"يَنْصُرُ"}},"isCorrect":false`. A right one leaves `divergeAt` out:
  never `0`, never `-1`.
- **`expected` is not saved.** It is the question's right options, already in the answer.
- **The clock.** `grade()` takes `answeredAt: Date` and reads no clock, so it is a plain function. The quiz run is
  handed a clock; that is its skeleton's call.
  Alternative: `grade()` takes the clock itself, `now: () -> Date`. Just as testable, with one more thing passed.
- **The cost.** The answer's case and its question's response must agree. `grade()` makes both. Refusing a
  mismatched one on read is a `FUTURE FIX` in `Answer.swift`. Its sibling in `Question.swift` covers a question whose
  category, prompt and response don't go together, and a choice or row with no right option.

### Other decisions

| # | Built | Instead | Why |
|---|---|---|---|
| 7 | A right answer is `isCorrect` on its option | a list of right keys beside the options (JS `correct: [...]`) | a right key can't name an option that wasn't offered, and the saved bytes don't depend on a `Set`'s order |
| 8 | A question saves what was drawn or made: words, glosses, readings, explanation, particles | also the text that follows from an id: ask, hint, chip labels, row labels, pills (JS) | one owner for wording; a reworded label shows everywhere |
| 9 | `quizType` is read off the category | saved beside it (JS). The spec says it is "carried on the question, never inferred from its shape" (`history-and-stats.md:114`, Q14; `TECHNICAL_PLAN` B.3) | each rule names its one quiz type (`relevance.js:41–70`), so reading it off the category is not a guess from shape, such as "typed means produce". The index still carries it as a column. A decision about how to ask, `selectionRule`, *is* copied onto the question, so it is asked again the way it was |
| 10 | Saved lists keep the order shown: `picked` is in option order | `Set`s | a Swift `Set` saves in a different order on every run |
| 11 | The typed mode is `typed`, with one `acceptedWord` | `input` with `accepted: [word]` (JS) | every answer is input; grading reads only the first word |
| 12 | The field is `wordSpec`, after its type | `identity` (JS, spec) | the checklist: a field follows its type's name |
| 13 | Only SarfQuiz makes a `Question` or an `Answer`: their inits are internal | public inits | no screen can make an answer right |
| 14 | `OptionKey` saves as `{"tense":"madi"}`, coded by hand | Swift's own `{"tense":{"_0":"madi"}}` | a saved name is forever; `_0` would be one |
| 15 | The iʿrāb row's answers are `IrabState`: raf, nasb, jazm, mabni | `Mood?`, with `nil` for mabnī | mabnī is an answer, not an absence |
| 16 | `grade()` takes a `Submission` (sets, a map by axis) and keeps a `GivenAnswer` (lists in order, a verdict per row) | one type for both | what the screen hands in and what is saved are different shapes |

### 17 · A word option: its spelling alone, or the word it was made from too

- **JS.** A word option is its spelling: `{ ar: 'لَمْ تَنْصُرْ', valueKey: 'تَنْصُرْ' }` (`from-meaning.js:76`,
  `derived.js:51`). The builder knows the distractor is Form I, present active majzūm, she, and drops it.
- **Spec.** History's distractor profile asks "did you pick the near miss or the far one?", answerable "only because
  the Answer embeds the options that were offered" (`history-and-stats.md:118`, Q21). `TECHNICAL_PLAN` B.3 wants
  "any analysis of *which* wrong option was chosen".
- **Built.** A word option keeps the cell or derived noun it was made from, as a `WordSpec`:
  `AnswerOption(key: .word("تُنْصَرُ"), wordSpec: نصر · I · present passive marfūʿ · 3fs, isCorrect: false, …)`.
  The picked تُنْصَرُ is then the drawn تُنْصَرَ with only its iʿrāb changed: the near miss. A chip has `nil`: its key
  is already the fact. The right option's `wordSpec` is the question's own.
- **Why not work it out later.** From the spelling alone, a reader must conjugate the root again and search for
  تَنْصُرْ. The lexicon may have changed by then. And تَنْصُرْ is two cells (she, and you (m)), so the search can't
  say which one the builder used.
- **Alternatives.**
  - (a) The spelling alone, as the JS has it. The smallest. Q21 is then a search through a lexicon that can change.
  - (b) An optional `wordSpec` beside the key. **Built.** A word option without one, or a chip with one, can be
    built; the builders' property tests check neither happens.
  - (c) In the key itself: `.word("تُنْصَرُ", madeFrom: WordSpec)`. A word can't lose its cell. But every pick then
    saves a whole `WordSpec` again, and two options spelled alike would have different keys, so "no key repeats"
    would no longer catch them.
- **What follows.** With the cell saved, a meaning option's particle could be read off its mood. Decision 3 keeps it
  as the text shown all the same.

---

## Not in this skeleton, and whose it is

- **The six option states** are worked out by `QuizModel` (S4.10) from `isCorrect` and the picked keys. They are
  never stored.
- **The stream's repeat key** (question 13) is the quiz run's skeleton.
- **Every label and ask** is the glossary's (S4.1).
- **The particle registry** is the meanings' (S4.1).
- **The index columns and their types** are the saved records' skeleton (S7.1). It should take
  `JudgementCategory` for its category column.
- **Property tests the builders owe:** every row's chips are its axis's kind; no key repeats in a row or a choice;
  every row and choice has at least one right option; a card has every live axis, in card order; each category
  pairs with its one prompt kind and response mode; every word option has a `wordSpec` and no chip has one, and the
  right option's is the question's.
