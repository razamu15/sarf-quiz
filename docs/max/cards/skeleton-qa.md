# skeleton-qa · the Question and Answer skeleton

*Branch `u/skeleton-qa` · merged into `max` at `<commit>` · kind: Skeleton*

## What it is

The shape of one question and one answer, as Swift types with doc comments and no logic. Every saved answer stores
both, so this is the part to read before S2.2–2.3 fill it. **The page to read is
[`docs/max/skeletons/question-and-answer.md`](../skeletons/question-and-answer.md)**; section f holds the decisions.

## Picture

```
 Answer ── question: Question ── category: QuestionCategory ──▶ quizType (computed)
   │                    ├ wordSpec: WordSpec (S2.1)
   │                    ├ prompt:   Prompt     word · spec · meaning · derivedRequest · derivedWord
   │                    ├ response: Response   choice([AnswerOption]) · typed(acceptedWord) · parse([AxisRow])
   │                    └ feedback: Feedback   readings · explanation
   ├ given: GivenAnswer   choice(picked) · typed(text, divergeAt?) · parse([AxisJudgement])
   ├ isCorrect
   └ answeredAt

 AnswerOption = key: OptionKey · isCorrect · governingParticle?
 Submission ──▶ grade() (next unit) ──▶ Answer            RandomSource ──▶ pool, builders, shuffles
```

## Builds on

`WordSpec`, `WordPosition` and `QuizType` (S2.1). From SarfCore: `VerbForm`, `Tense`, `Voice`, `PronounSlot`,
`DerivedNounType`; `Root`, `ChartShape` and `LexiconService` in the tests.

## Files

| file | owns | used by |
|---|---|---|
| `Models/QuestionCategory.swift` | the six kinds of question, each one's quiz type | Question, the rules, the glossary |
| `Models/ParseAxis.swift` | the five parse rows, in card order | AxisRow, AxisJudgement, Submission, the axis registry |
| `Models/JudgementCategory.swift` | the ten categories a verdict counts in | the index, the tips, Results, Home |
| `Models/IrabState.swift` | raf, nasb, jazm, mabni | OptionKey, the parse builder, the tips |
| `Models/SelectionRule.swift` | one or many | AxisRow, Response.choice, the answer sheets |
| `Models/OptionKey.swift` | what an option stands for, and how it is saved | every option, every pick |
| `Models/AnswerOption.swift` | one option: key, right or not, particle | Response, AxisRow |
| `Models/AxisRow.swift` | one parse row as offered | Response.parse, grade(), the peek |
| `Models/Prompt.swift` | the five prompt kinds | Question, the prompt cards |
| `Models/Response.swift` | the three response modes | Question, grade(), the answer sheets |
| `Models/Feedback.swift` | every reading, and the explanation | Question, the sheet, Results |
| `Models/Question.swift` | one question as asked | builders, run, grade(), Answer, screens |
| `Models/Submission.swift` | what grade() takes; not saved | the quiz run, grade() |
| `Models/AxisJudgement.swift` | one parse row, judged | GivenAnswer, the tips, the index |
| `Models/GivenAnswer.swift` | what was given, one case per mode | Answer |
| `Models/Answer.swift` | one question answered | grade(), the run, Results, history |
| `Models/RandomSource.swift` | the protocol every random choice takes | the pool, the builders |
| `Tests/…/QuestionVocabularyTests.swift` | every raw value, and how the ids map | |
| `Tests/…/OptionKeyTests.swift` | each key's saved form, and what is refused | |
| `Tests/…/QuestionStorageTests.swift` | five questions' pinned JSON, read-back, refusals | |
| `Tests/…/AnswerStorageTests.swift` | five answers' pinned JSON, read-back, refusals | |
| `Tests/…/QuestionSamples.swift` | the five sample questions and their JSON | the two storage suites |
| `Tests/…/SavedJSON.swift` | how the tests write and read a saved value | the three storage suites |

## Read these first

1. **The page, section f** — sixteen decisions, each with a default built.
2. **`OptionKey`** — the typed key. It is the one place with hand-written coding.
3. **`GivenAnswer`** and **`Answer`** — one case per mode instead of nullable fields; `expected` is not saved.
4. **`Response.parse(rows:)`** and **`AxisRow`** — correctness is `isCorrect` on each chip.
5. **`JudgementCategory`** — the stats and tips bucket, which the JS had as loose strings.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| An option's key is a typed `OptionKey` (seven cases); no labels are saved | a `String` with saved `en`/`ar` labels, as the JS; or a generic row per axis | yes — S2.2–2.3, every builder, tips, Results, S7.1 |
| `Feedback.readings: [String]`, every valid reading | one `meaning` string, as the JS | yes — S4.5, the sheet, Results |
| A meaning option's particle is kept apart, as text: `governingParticle: "لَنْ"` | joined to the word, as the JS; or a typed id from the particle registry | yes — S4.3, the answer sheet |
| Three typed id enums: `QuestionCategory` (6), `ParseAxis` (5), flat `JudgementCategory` (10) | strings; one flat enum of eleven; a nested `.axis`/`.question` enum | yes — every saved answer, tips, S7.1 |
| `RandomSource: RandomNumberGenerator, Sendable`, taken `inout` | a `() -> Double` closure; plain `RandomNumberGenerator`; a class | yes — S3.1, every builder |
| `GivenAnswer` has a case per mode; `divergeAt` only on typed; `expected` not saved | one flat answer with nullable fields, as the JS | yes — S2.3, tips, Results, S7.1 |
| `grade()` takes `answeredAt: Date` and reads no clock | grade takes a clock | yes — S2.3, the quiz run |
| A right answer is `isCorrect` on its option | a separate list of right keys, as the JS | yes — every builder, grade() |
| The ask, hint, chip, row and pill labels are the glossary's, not saved | saved on the question, as the JS | yes — S4.1, the screens |
| `quizType` is computed from the category, not saved | saved beside it, as the JS | yes — S7.1's index |
| Saved lists keep the order shown; no `Set` is saved | `Set`s | yes — grade() |
| The typed mode is `typed`, with one `acceptedWord` | `input` with `accepted: [word]`, as the JS | yes — S4.2 |
| The field is `wordSpec` | `identity`, as the JS and the spec | yes — every consumer |
| `Question` and `Answer` have internal inits: only SarfQuiz makes them | public inits | yes — the app's tests need a builder or a fixture to get one |
| `OptionKey` saves as `{"tense":"madi"}`, coded by hand | Swift's own `{"tense":{"_0":"madi"}}` | yes — every saved answer |
| The iʿrāb chips are `IrabState`, with `mabni` a real case | `Mood?` with `nil` for mabnī | yes — S4.5, tips |
| `Submission` in, `GivenAnswer` kept: two shapes | one type for both | yes — S2.3, the quiz run |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **77 tests in 11 suites pass** (45 before, 32 new).
- Each commit, exported on its own and tested: 55 · 59 · 70 · 77 · 77 tests, all passing.
- SarfCore untouched: `git diff ea31643..u/skeleton-qa -- ios/Packages/SarfCore` is empty.
- Deliberate breaks I made myself, one at a time (the checker's gate 2 is separate):

  | break | caught by |
  |---|---|
  | a voice key saved under `tense` | `eachKindOfKeyIsSavedLikeThis`, both pinned parse JSONs, read-back |
  | a two-field key accepted | `aKeyThatIsNotOneKnownFieldIsRefused` |
  | a word read back changed | `everyKeyReadsBackEqual`, both read-back suites |
  | the mood row counted as voice | `aParseRowCountsAsItsAxis`, `theTwoVocabulariesShare…` |
  | `parse` given a verdict category | `aWholeQuestionCountsAsItsCategory` |
  | `derivedForm` in the wrong quiz type | `eachCategoryBelongsToOneQuizType` |
  | the axes out of card order | `theFiveAxesSavedIdsInCardOrder`, `aRowsRightKeysAreItsCorrectOptions` |
  | the `mabni` id renamed | `eachKindOfKeyIsSavedLikeThis`, the pinned parse JSONs |
  | a row's right keys inverted | `aRowsRightKeysAreItsCorrectOptions` |
  | the selection id renamed | four pinned question and answer JSONs |
  | `parse` added as a verdict category | `theTenJudgementCategoriesSavedIds` |
  | the meaning prompt's field renamed | compile error (the samples name it; the pinned JSON would catch a rename made in both) |
  | `divergeAt` made non-optional | compile error |

- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **102 tests in 6 suites pass**,
  `TEST SUCCEEDED`. No warning names a new type. A first run with the old script was killed while it waited for the
  lock; the orchestrator's commit `8a1b12c` (max's fixed script, not mine) made the second run work.

**Not checked:** no logic exists, so nothing grades, shuffles or builds; the builders' invariants (each row's chips
are its axis's kind, no repeated key, at least one right option) have no test yet. The sample readings and
explanations are hand-written, not engine output. The JSON date format in the tests is ISO 8601; the store's own is
S7.1's. The JS smoke suite and the corpus check were not run: no JS was touched. `MAP.md` was not regenerated: it is
a shared file.

## Checker found

## Wiring

None. The one change outside this unit's files, `ios/tools/agent-app-test.sh` in `8a1b12c`, is the orchestrator's
copy of `max`'s script; it drops out on rebase.

## Leaves for later

- **`FUTURE FIX`** in `Answer.swift`: a saved answer whose `given` is not its question's response mode is read back
  without complaint. Decoding should refuse it.
- **S2.2–2.3** fills `grade()`, `singleCorrect(_:among:using:)` and `Answer.verdicts`, signatures in section e.
- **S3.1** adds `SystemRandomNumberGenerator: RandomSource` and a seeded source.
- **S4.1** names every typed key, category and axis, and the ask for each category. If the owner picks a typed
  particle (decision 3c), `AnswerOption.governingParticle` changes type before anything is saved.
- **S4.5** decides which collapses add readings, and their order (default: the drawn cell's first). The builders owe
  the property tests listed at the end of the page.
- **S6.1** reads the vocabulary word off the prompt, the right option or `acceptedWord`; there is no word field.
- **S7.1** should use `JudgementCategory` for the index's category column.
- **The JS gap:** `confusions()` reads `answer.expected`, which is `null` on a parse answer, so parse cards add no
  confusion pairs (`queries.js:136`). Not fixed here; the Swift verdicts can answer it.
- **Doc pass:** `ARCHITECTURE.md`, `TECHNICAL_PLAN.md` B.3 and `product-spec/reference/` still say `identity`,
  `input`, `parts`, `expected`, `derivedKind` and `correct: [...]`. Shared files, not edited.
