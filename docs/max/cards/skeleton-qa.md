# skeleton-qa · the Question and Answer skeleton

*Branch `u/skeleton-qa` · merged into `max` at `<commit>` · kind: Skeleton*

## Needs the owner

Decision 17 on the page is new since the check: a word option now keeps the `WordSpec` it was made from, so the
distractor profile can tell the near miss from the far one. Read it with the other sixteen.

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

 AnswerOption = key: OptionKey · wordSpec? · isCorrect · governingParticle?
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
| `Models/AnswerOption.swift` | one option: key, the word it was made from, right or not, particle | Response, AxisRow, the distractor profile |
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
| `Tests/…/AnswerStorageTests.swift` | five answers' pinned JSON, read-back, refusals, which cell was picked | |
| `Tests/…/SubmissionTests.swift` | the order of taps is not part of a pick | |
| `Tests/…/RandomSourceTests.swift` | a source is `Sendable`, and the standard shuffles take it | |
| `Tests/…/QuestionSamples.swift` | the five sample questions and their JSON | the two storage suites |
| `Tests/…/SavedJSON.swift` | how the tests write and read a saved value | the three storage suites |

## Read these first

1. **The page, section f** — seventeen decisions, each with a default built. Decision 17 is the newest.
2. **`OptionKey`** — the typed key. It is the one place with hand-written coding, and it refuses a key that is not
   one known field, or a word that is not one bare word.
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
| A word option keeps the `WordSpec` it was made from; a chip has `nil` | the spelling alone, as the JS; or the `WordSpec` inside the `.word` key | yes — S4.3, S4.4, S7.1's distractor profile |
| A saved word key that is empty or holds a space is refused on read, never trimmed | read it as saved | yes — every saved answer |
| Results' vocabulary: one entry per root and drawn slot, beside every reading | one entry per reading, each tied to its own cell | yes — S6.1 |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **84 tests in 13 suites pass** (45 before, 39 new).
  At the check it was 77 in 11.
- Each commit, tested on its own: 55 · 59 · 70 · 77 · 77 before the check; after it 78 · 78 · 78 · 79 · 79 · 84 ·
  84. Each was tested with the tree exactly as committed.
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
  lock; the orchestrator's commit `8a1b12c` (max's fixed script, not mine) made the second run work. Run again after
  the fixes, at `ff69c35`: **102 tests in 6 suites pass**, `TEST SUCCEEDED`; the only `warning:` lines are the App
  Intents metadata tool's "No AppIntents.framework dependency found".
- SarfCore still untouched after the fixes: `git diff ea31643..HEAD -- ios/Packages/SarfCore` is empty.

- **After the check**, one commit per fix:

  | finding | done | commit |
  |---|---|---|
  | 1 · a word option saves only its spelling | `AnswerOption.wordSpec`; decision 17 on the page; `aPickedWordSaysWhichCellItWas` | `a66e355` |
  | 2 · choices not named in the code | a `CHOICE:` comment at each one: 21 added, 24 in the code now | `cfa82d7` |
  | 3, 4 · the spec's side of decisions 4, 5, 9 | cited, with an example of each way | `ff69c35` |
  | 5 · no `Used by:` | added, and on the test helpers too | `52c29cd` |
  | 6 · an unknown field beside a known one was read | the decoder counts every field | `7a4d585` |
  | 7 · `""` and a joined particle tested as valid keys | gone from read-back; refused on read | `7a4d585` |
  | 8 · the `FUTURE FIX` too narrow | a second one in `Question.swift` | `87efb41` |
  | 9 · the vocabulary word | rows 39 and 45 and decision 2 say it; see *Checker found* | `ff69c35` |
  | breaks 12, 17, 18 and the raw-value gap | `aWordKeyThatIsNotOneBareWordIsRefused`, `RandomSourceTests`, `SubmissionTests`, `eachVerdictCategoryIsSavedAsItsSourcesId` | `7a4d585`, `a4a606c` |

  Each of those four breaks was made again after the fix, one at a time, and put back: a word trimmed on read fails
  `aWordKeyThatIsNotOneBareWordIsRefused`; `RandomSource` without `Sendable` stops `RandomSourceTests` compiling;
  `Submission.parse` and `.choice` holding lists fail `theOrderOfTapsIsNotPartOfAParse` and `…OfAChoice`;
  `derivedForm` saved as `"derivedFrom"` also fails `eachVerdictCategoryIsSavedAsItsSourcesId`. Counting only known
  fields again fails `aKeyThatIsNotOneKnownFieldIsRefused`.

**Not checked:** no logic exists, so nothing grades, shuffles or builds; the builders' invariants (each row's chips
are its axis's kind, no repeated key, at least one right option, a `wordSpec` on every word option and none on a
chip) have no test yet. The sample readings and
explanations are hand-written, not engine output. The JSON date format in the tests is ISO 8601; the store's own is
S7.1's. The JS smoke suite and the corpus check were not run: no JS was touched. `MAP.md` was not regenerated: it is
a shared file.

## Checker found

*By the checker. Nothing in the code was changed. Everything below is reported, not fixed.*

### Final status, second pass at `b6838b4`

Every finding is fixed or answered. One small new point is below, and neither it nor the wrong line number in
finding 3 blocks the merge.

| # | finding | status | what holds it now |
|---|---|---|---|
| 1 | a word option saves only its spelling | **fixed** | `AnswerOption.wordSpec`, decision 17 and row 54 on the page, `aPickedWordSaysWhichCellItWas`. An init that drops the `wordSpec` fails three pinned-JSON tests. |
| 2 | choices not named in the code | **fixed** | 24 `CHOICE:` comments. Each of the card's 20 choices has one where it applies, except the Results' vocabulary default, which has no code yet. That one is on the page, in decision 2 and under *Leaves for later*. |
| 3 | decision 9 leaves out the spec | **fixed** | The spec's "carried on the question, never inferred" is cited. The line number is wrong, and the mistake is mine: Q14 is `history-and-stats.md:108`, not `:114` as I wrote, and the page copied it. |
| 4 | decisions 4 and 5 are thin | **fixed** | Both now have a *Spec.* line and an example. Checked: `questions.md:145–146`, `history-and-stats.md:33–35`, `PORT_INVENTORY` §1.8, `from-meaning.js:60`, `:76`, `derived.js:51`, `TECHNICAL_PLAN` B.3 (line 173). |
| 5 | no `Used by:` | **fixed** | Added on all four members and on both `SavedJSON` functions. A scan of every doc comment in the unit's model files finds none missing. Nit: the private `answerJSON` in `AnswerStorageTests` has a doc comment but no `Used by:`. |
| 6 | an unknown field beside a known one is read | **fixed** | The decoder counts every field. Counting known fields only fails `aKeyThatIsNotOneKnownFieldIsRefused`. |
| 7 | `""` and a joined particle tested as valid keys | **fixed** | Both are gone from read-back. Both are now refused on read, and a test checks it. |
| 8 | the `FUTURE FIX` is too narrow | **fixed** | A second `FUTURE FIX` in `Question.swift`, and a line for it under *Leaves for later*. |
| 9 | Results' vocabulary and the readings | **fixed** (particle) · **answered** (readings) | Rows 39 and 45 and the S6.1 line join the particle back. The writer's reply holds. An entry per root and drawn slot is how `results.js:75` keys it, and the page gives that as the default, with the alternative. |
| 10 | the infra commit | **answered** | `ios/tools/agent-app-test.sh` is still byte-identical to `max` (`45e0ac3`). It is one for the merge script. |

**The breaks nothing caught, made again one at a time and put back with `git checkout`:**

| break | now caught by |
|---|---|
| a word trimmed before the check | `aWordKeyThatIsNotOneBareWordIsRefused` |
| `RandomSource` without `Sendable` | `RandomSourceTests` stops compiling: "type 'Source' does not conform to the 'Sendable' protocol" |
| `Submission.choice` and `.parse` hold lists | `theOrderOfTapsIsNotPartOfAChoice`, `theOrderOfTapsIsNotPartOfAParse` |
| `derivedForm` saved as `"derivedFrom"` (the raw-value gap) | `theSixCategoriesSavedIds`, and now `eachVerdictCategoryIsSavedAsItsSourcesId` |

I made three more breaks to the new code, and each failed a test. Without the empty-word check,
`aWordKeyThatIsNotOneBareWordIsRefused` fails. Counting known fields only fails `aKeyThatIsNotOneKnownFieldIsRefused`.
An option that drops its `wordSpec` fails `aMeaningQuestionIsSavedLikeThis`, `aPickTheDerivativeQuestionIsSavedLikeThis`
and `aWrongChoiceAnswerIsSavedLikeThis`. `git status --short` was empty before and after.

**New, low, for S4.3–4.4.** A word key that is empty or holds a space is refused on read, but nothing stops one
being written. A builder that wrote one would save an answer that can't be read back. Nothing in the corpus does
this today: the only Arabic strings with a space are the 590 citations, and a citation is never a key. The page's list
of property tests could add "no word key is empty or holds a space". This choice is in the code and on the card, but
not in the page's section f.

**Gates, re-run**

- `swift test --package-path …/ios/Packages/SarfQuiz`: **84 tests in 13 suites pass.**
- Each commit since the check, exported to scratch and tested alone: `a66e355` 78 · `cfa82d7` 78 · `52c29cd` 78 ·
  `7a4d585` 79 · `87efb41` 79 · `a4a606c` 84. `ff69c35` and `b6838b4` change only docs. The numbers match the card.
- `ios/tools/agent-app-test.sh <worktree>`: **102 tests in 6 suites, `TEST SUCCEEDED`**, no `warning:` lines.
- SarfCore: `git diff ea31643..HEAD -- ios/Packages/SarfCore` is empty. Since the check, the only files changed are
  SarfQuiz's models and tests, the page and this card. The two new test files are in the unit's own test folder.
- The page's file table matches every model file's length.

**Checklist items checked this pass:** 1, 2, 4, 11, 17, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 31.

### First pass, at `a2f63c0`

**Gates, re-run by the checker**

- `swift test --package-path …/ios/Packages/SarfQuiz`: **77 tests in 11 suites pass.** `ea31643` gives 45 (7 suites).
- Each commit, exported to scratch and tested on its own: `2aa3ab9` 55 · `de72197` 59 · `d9781a9` 70 · `b17998c` 77 ·
  `bfdb700` 77. All pass, and they match the card.
- `ios/tools/agent-app-test.sh <worktree>`: **102 tests in 6 suites, `TEST SUCCEEDED`**, no warnings.
- SarfCore: `git diff ea31643..HEAD -- ios/Packages/SarfCore` is empty.
- Files: every file in the diff is new and on the brief's list, except `ios/tools/agent-app-test.sh`. That file is
  byte-identical to `max` (`git diff max HEAD` on it is empty).

**Findings, most important first**

1. **Medium: a word option saves only its spelling, not which word it is.** On a from-meaning or derived-pick
   question, every option is `.word(String)`. When the builder makes the question it knows that the distractor
   `لَمْ تَنْصُرْ` is Form I, muḍāriʿ, maʿlūm, jazm, 3fs, but nothing saves that. History's distractor profile
   (`history-and-stats.md:118`, Q21, "did you pick the near-miss or the far one?") and any tip about which distractor
   was picked would have to work this out again from a lexicon that can change. The `WordSpec` was keyed to stop
   exactly that. Row 50 of the page says the embedded question answers this. For word options, it only half does.
   The page does not raise this as a decision. One option: an optional `WordSpec` on `AnswerOption` for word
   options. The owner should decide before anything is saved.
2. **Medium: checklist 22.** The card lists 17 choices to veto. Only one has a named comment in the code: `CHOICE:` in
   `OptionKey`. The others are not marked where they apply. Examples: the particle kept apart, `readings` as a list,
   `quizType` computed, `isCorrect` on the option, the internal inits, `IrabState` used instead of `Mood?`,
   `Submission` kept apart from `GivenAnswer`, and `typed` / `acceptedWord`.
3. **Low: decision 9 leaves out the spec's side.** `history-and-stats.md:114` (Q14) says "`quizType` is carried on the
   question, never inferred from its shape". `TECHNICAL_PLAN` B.3 says the same of the index column. The page's
   "Instead" names only the JS. Working `quizType` out from the category is not inferring it from shape, so the
   default holds up. But the owner should see that the spec asked for it to be carried.
4. **Low: decisions 4 and 5 are thinner than the brief asks.** The brief asks for the JS way and the spec way, each
   with an example. Decision 4 does not cite the spec's "the same `category` vocabulary" (`questions.md:146`,
   `history-and-stats.md:33–35`), and the three enums depart from it. Neither decision gives an example of the spec
   way.
5. **Low: checklist 19.** Four public members have no `Used by:`: `JudgementCategory.init(_: ParseAxis)`,
   `JudgementCategory.init?(_: QuestionCategory)`, `AxisRow.correctKeys` and `Question.quizType`. The shared test
   helper `SavedJSON.encode` has none either.
6. **Low: `OptionKey`'s decoder does less than its test says.** The doc on `aKeyThatIsNotOneKnownFieldIsRefused`
   says "an unknown field, or two fields can't be read". But `{"tense":"madi","bab":"au"}` is read as `.tense(.madi)`:
   `allKeys` counts only known keys. I checked this with a throwaway test, then deleted it.
7. **Low: two keys the page rules out are tested as valid.** `everyKeyReadsBackEqual` reads back `.word("")` and
   `.word("لَنْ تُنْصَرَ")`. The first is an empty word (checklist 1). The second joins the particle to the word,
   which decision 3 says a key never does.
8. **Low: decoding accepts more than the one `FUTURE FIX` covers.** A throwaway test showed two more saved shapes are
   read without complaint: a question whose category, prompt and response don't go together, and a choice with no
   right option. Only a `given` in the wrong mode is logged. The `FUTURE FIX` could name all three.
9. **Low: Results' vocabulary and the readings.** `05-results.md:60` wants a meaning question's word *with* its
   particle (`لَمْ يُعَلِّمَا`). Row 39 and the S6.1 line under *Leaves for later* do not say the particle must be
   joined back. Also, `readings` are not tied to the cell each one reads. Vocabulary is "deduplicated by root +
   pronoun slot", so the second reading of تَنْصُرُ has no slot of its own.
   Writer: the particle half is fixed (rows 39, 45); the readings half is left, since an entry is per question's word, keyed by its drawn slot and shown with every reading, so no reading needs a slot of its own (logged for S6.1).
10. **Low: the infra commit.** `8a1b12c` changes a file outside the list. It is titled `infra:`, not `wiring:
    skeleton-qa`, and it is not the last commit. It is the orchestrator's and identical to `max`, so it drops out on
    rebase. Reported for the merge script.
    Writer: left as it is; it is the orchestrator's, identical to `max`, and drops out on rebase.

**Gate 2: the checker's deliberate breaks, one at a time, each put back with `git checkout`**

| # | break | caught by |
|---|---|---|
| 1 | `derivedForm` saved as `"derivedFrom"` | `theSixCategoriesSavedIds` only |
| 2 | `voice` and `mood` swapped in `ParseAxis` | `theFiveAxesSavedIdsInCardOrder`, `aRowsRightKeysAreItsCorrectOptions`, `theTwoVocabulariesShare…` |
| 3 | `OptionKey`'s `irabState` field saved as `"mood"` | `eachKindOfKeyIsSavedLikeThis`, `aParseCardIsSavedLikeThis`, `aParseAnswerIsSavedLikeThis` |
| 4 | `governingParticle` saved as `"particle"` | `aMeaningQuestionIsSavedLikeThis`, `aWrongChoiceAnswerIsSavedLikeThis` |
| 5 | `typed(acceptedWord:)` saved as `accepted` | `aWriteTheWordQuestion…`, `aWrongTypedAnswer…`, `aRightTypedAnswerHasNoDivergence` |
| 6 | `GivenAnswer.typed` saved as `"input"` | `aWrongTypedAnswer…`, `aRightTypedAnswerHasNoDivergence` |
| 7 | `fromMeaning` put in the `produce` quiz type | `eachCategoryBelongsToOneQuizType`, `everyQuizTypeIsAsked` |
| 8 | `derivedPick` counted as no verdict category | `aWholeQuestionCountsAsItsCategory`, `theTwoVocabulariesShare…` |
| 9 | `AxisRow.correctKeys` drops its filter | `aRowsRightKeysAreItsCorrectOptions` |
| 10 | `wordSpec` saved as `"identity"` | all five pinned questions, all five pinned answers, `aQuestionWhoseRootIsGoneStillReads` |
| 11 | `mabni` saved as `"none"` | `theIrabRowsFourAnswers`, `eachKindOfKeyIsSavedLikeThis`, both pinned parse JSONs |
| 12 | `OptionKey` trims a word's spaces when it reads it | **NOT CAUGHT**: no read-back word has outer spaces |
| 13 | `answeredAt` saved as `"date"` | the five pinned answers |
| 14 | the mood row counted as `voice` | `aParseRowCountsAsItsAxis`, `theTwoVocabulariesShare…` |
| 15 | a key with several fields accepted | `aKeyThatIsNotOneKnownFieldIsRefused` |
| 16 | `Feedback.readings` saved as `"meaning"` | every pinned question and answer, `aQuestionWhoseRootIsGoneStillReads` |
| 17 | `RandomSource` loses `Sendable` | **NOT CAUGHT**: nothing tests the protocol |
| 18 | `Submission.parse` holds lists, not sets | **NOT CAUGHT**: nothing tests `Submission` (it waits for `grade()`) |
| 19 | `SelectionRule.many` saved as `"multi"` | `theTwoSelectionRules`, both pinned parse JSONs |
| 20 | the meaning prompt's `reading` saved as `"meaning"` | `aMeaningQuestionIsSavedLikeThis`, `aWrongChoiceAnswerIsSavedLikeThis` |
| 21 | `AxisJudgement.picked` saved as `"given"` | `aParseAnswerIsSavedLikeThis` |

Every saved name I renamed was caught. Three breaks were not caught, so three tests are missing:

- a read-back word with outer spaces;
- a compile-time check that a `RandomSource` is `Sendable`;
- `Submission`'s shape, which `grade()`'s tests will cover.

Break 1 also shows a fourth gap. No test checks that `JudgementCategory`'s raw values equal the raw values of the axis
or category they come from. The type's doc says they do.

`git status --short` was empty before the breaks and is empty after them.

**Checklist items checked:** 1, 2, 3, 4, 5, 6, 11, 12, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 31. Items 7–10,
13–15, 26 and 30 do not apply to a skeleton with no logic, no JS and no generated files. The page's file:line
citations were spot-checked against the JS (`store.js`, `queries.js`, `quiz.js`, `results.js`, `quiz-run.js`,
`tips.js`, `grading.js`, `relevance.js`, `parse-axes.js`) and the spec (`02-quiz.md`, `05-results.md`,
`questions.md`, `history-and-stats.md`). All the ones checked are right. The rule ids and the axis ids match the JS. The
sample parse card's selection rules match `parse-axes.js` (form and tense `one`; mood, voice and doer `many`).

## Wiring

None. The one change outside this unit's files, `ios/tools/agent-app-test.sh` in `8a1b12c`, is the orchestrator's
copy of `max`'s script; it drops out on rebase.

## Leaves for later

- **`FUTURE FIX`** in `Answer.swift`: a saved answer whose `given` is not its question's response mode is read back
  without complaint. Decoding should refuse it.
- **`FUTURE FIX`** in `Question.swift`: a saved question whose category, prompt kind and response mode don't go
  together, or with a choice or row that has no right option, is read back without complaint.
- **S2.2–2.3** fills `grade()`, `singleCorrect(_:among:using:)` and `Answer.verdicts`, signatures in section e.
- **S3.1** adds `SystemRandomNumberGenerator: RandomSource` and a seeded source.
- **S4.1** names every typed key, category and axis, and the ask for each category. If the owner picks a typed
  particle (decision 3c), `AnswerOption.governingParticle` changes type before anything is saved.
- **S4.3, S4.4** set `wordSpec` on every word option: the cell or derived noun each was made from, the right
  one's equal to the question's.
- **S4.5** decides which collapses add readings, and their order (default: the drawn cell's first). The builders owe
  the property tests listed at the end of the page.
- **S6.1** reads the vocabulary word off the prompt, the right option or `acceptedWord`; there is no word field. For
  a meaning question it joins the right option's `governingParticle` and key with a space (`لَمْ يُعَلِّمَا`). The
  default entry is one per root and drawn slot, beside every reading; one entry per reading would need each reading
  tied to its own `WordSpec`.
- **S7.1** should use `JudgementCategory` for the index's category column.
- **The JS gap:** `confusions()` reads `answer.expected`, which is `null` on a parse answer, so parse cards add no
  confusion pairs (`queries.js:136`). Not fixed here; the Swift verdicts can answer it.
- **Doc pass:** `ARCHITECTURE.md`, `TECHNICAL_PLAN.md` B.3 and `product-spec/reference/` still say `identity`,
  `input`, `parts`, `expected`, `derivedKind` and `correct: [...]`. Shared files, not edited.
