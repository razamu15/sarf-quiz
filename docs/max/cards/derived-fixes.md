# derived-fixes · the derived builder's two rulings: either participle right (D33), and a twin that replays the JS (D39)

*Branch `u/derived-fixes` · base `8992601` · kind: Fix (for s4-4, a Logic unit) · merged at `<commit>` (I fill this in
at merge)*

## Needs the owner

1. **Six files outside my list.** D33 can't hold without them.
   - `Grading.swift`, `GradingTests.swift`, `grading.js`, `question.js`. What I found in `grade()` at the base: a
     choice was right only when its picks were exactly the right options (`isCorrect: picked == correctKeys`), and a
     one-pick choice takes exactly one pick. So a one-pick question with two right options could never be answered
     right. The JS's `matches()` was the same exact set match. The JS also counted two right options as tick boxes
     (`isMultiSelect` was `correct.length > 1`), so مُشْتَقّ would have stopped being one-pick there. Both `grade()`s
     now judge by the declared pick: one pick is right when it is any right option; many must be exactly the right
     set. The JS's choice response now declares its pick (`select`), as Swift's and a parse row already do.
   - `ChoiceRule.swift`, `ChoiceRuleTests.swift`. `ChoiceRule.derivedKind`'s wrong-option range is `1...2`, not
     `2...2`. مُشْتَقّ has one wrong type, the maṣdar, and the maker stops when the count is outside the range.
2. **`Grading.swift` and `grading.js` are D32's files too.** D32's unit (the Form row, either form right) changes the
   parse row's `judge()`. This unit changes only the choice case, and leaves `judge()` as it was. The two edits sit in
   different functions, so the merge needs to keep both. The earlier writer of this unit had left a `FUTURE FIX` on
   `judge()` for the one-pick Form row. I took it out, because D32 already settles that row.
3. **Ledger rows 93 and 94 change.** Row 93 (sets over 200 draws, 600 seeds) is replaced by choice 6 below. Row 94
   still holds, but its `withFirstPick` is now `pickingFirst`, and the number it picks with is written down with the
   others.
4. **D39 says every twin replays the JS's numbers. The parse twin still doesn't.** `ParseQuestionParityTests` checks
   the doer row's wrong chips by count only (its `CHOICE`). That twin is outside this brief.
5. **A skeleton line is now history.** `docs/max/skeletons/question-builders.md:391` says the JS counts its pick:
   "multi-select when two options are right". Skeletons are fixed, so I left it.

## What it is

Two rulings on the derived builder, made in Swift and the JS alike.

- **D33.** *Which derivative is this?* is right for either participle when a noun is spelt as both. مُشْتَقّ (شقق
  VIII) is both the اسْم فَاعِل and the اسْم مَفْعُول of اِشْتَقَّ, and the corpus has seven such nouns. Both
  participles are right options, the question stays one-pick, either pick grades right, the maṣdar grades wrong, and
  the explanation names both: "مُشْتَقّ is the اسْم فَاعِل and the اسْم مَفْعُول of اِشْتَقَّ يَشْتَقُّ."
- **D39.** The derived twin now replays the JS's random numbers. The dump writes down every number each JS maker
  and entry used. The Swift test hands the same numbers to the Swift maker, which must use every one of them, no
  more and no fewer, and offer the very same options. Two makers drew in a different order from the JS, so a replay
  couldn't match. Each place, and what changed:

| place | Swift drew | the JS draws | now |
|---|---|---|---|
| `derivedPickQuestion(about:in:using:)`, the root's other forms | `shuffled(using:)`, from the front | `shuffle()`, from the last position down | `shuffledFromTheEnd(using:)` |
| `derivedFormQuestion(about:in:using:)`, the wrong forms | `shuffled(using:)`, from the front | `shuffle()`, from the last position down | `shuffledFromTheEnd(using:)` |
| each maker's noun type | `nouns.randomElement`, in type order | `rand(kinds)`, in type order | as it was: the same index |
| each entry's verb | `pool.candidates.randomElement` | `rand(pool.candidates)` | as it was: the same index |
| the last shuffle of the options (`singleCorrect`, and *which derivative*'s own) | `shuffled(using:)` | `shuffle()` | as it was. It uses as many numbers as the JS's and only orders what is shown, so the options are compared as a set |

## Picture

```
 D33  which derivative is مُشْتَقّ ?
   derivedKindQuestion(about:in:using:)            derivativeKindQuestion(root, formId)          (the JS)
     noun ← nouns.randomElement                      kind ← rand(kinds)
     rightTypes ← every noun spelt as noun.word      rightKinds ← every kind spelt as word
     options: the three types, right if in           choiceResponse('one', shuffle([kind, …others]),
       rightTypes; shuffled; .choice(.one, …)          rightKinds)
     ChoiceRule.derivedKind  one · 1...2 wrong
            │
            ▼
   grade()  .choice(.one)   picked ⊆ right           CHOICE_JUDGES.one   any right option
            .choice(.many)  picked == right           CHOICE_JUDGES.many  matches(), as before
            .parse(rows)    judge(): exact set, as before

 D39  the twin replays the JS
   dump-derived-questions.mjs
     Math.random ← recorded(pickingFirst(pick, count, seededNumbers(seed)))   every number written down
     questions  107 verbs × 3 kinds × noun type: the facts once, 4 draws { random, options }
     entries    2 plans × 3 kinds × 20 draws: { random, question, options }
            │  Fixtures/derived-questions.json
            ▼
   DerivedQuestionParityTests
     ReplayedRandomNumbers(random) ─▶ maker(verb, pool, &random)   eachDrawIsTheJSsQuestion
                                   ─▶ entry(pool, &random)         eachEntryDrawIsTheJSsQuestion
     used == numbers.count · !ranOut · same facts · same options, as a set
```

## Builds on

From s4-4: `derivedPickQuestion`, `derivedKindQuestion`, `derivedFormQuestion` (entries and makers),
`derivedQuestionFromSomeVerb`, `DerivedQuestionParts`, `ChoiceRule`, the twin and `DerivedQuestionSamples`. From
s2-2-2-3 and s2-d13: `grade(_:_:answeredAt:)`, `checkPickCount(_:by:on:)`, `GradingTests.bothParticiples()`. From
the Question and Answer skeleton: `Response.choice(selectionRule:options:)`, `SelectionRule`, `RandomSource`,
`SeededRandomSource`, `singleCorrect`. From s4-3: the replay itself, `JSRandomNumbers` and its odd numbers.

## Files

| file | owns | used by |
|---|---|---|
| `SarfQuiz/Sources/SarfQuiz/Grading/Grading.swift` (outside my list) | the choice case judges by the pick: one is right when it is a right option; the doc says so | the quiz run |
| `SarfQuiz/Sources/SarfQuiz/Builders/ChoiceRule.swift` (outside my list) | `derivedKind`'s range `1...2`, and its table line | the kind maker |
| `SarfQuiz/Sources/SarfQuiz/Builders/DerivedKindQuestion.swift` | every type spelt as the noun is right; the options in one pick; the explanation names each right type | dispatch |
| `SarfQuiz/Sources/SarfQuiz/Builders/DerivedPickQuestion.swift`, `DerivedFormQuestion.swift` | one line each: the forms shuffled from the end | dispatch |
| `SarfQuiz/Sources/SarfQuiz/Builders/Array+ShuffledFromTheEnd.swift` (new, 22) | `shuffledFromTheEnd(using:)` | the pick and form makers |
| `web-prototype/js/quiz/grading.js`, `question.js` (outside my list) | `CHOICE_JUDGES`; `choiceResponse(select, options, correct)`; `isMultiSelect` reads `select` | every JS choice |
| `web-prototype/js/quiz/builders/derived.js` | the JS kind maker, as the Swift one | `relevance.js` |
| `web-prototype/tools/dump-derived-questions.mjs` (256 → 310) | the replaying dump | the parity test |
| `SarfQuiz/Tests/SarfQuizTests/Fixtures/derived-questions.json` (334 → 625 KB, generated) | 609 lines and 120 entry draws | the parity test |
| `SarfQuiz/Tests/SarfQuizTests/DerivedQuestionParityTests.swift` (290 → 340) | the replay of each draw and each entry draw | gate 3 |
| `SarfQuiz/Tests/SarfQuizTests/ReplayedRandomNumbers.swift` (new, 40) | a source that hands out recorded numbers and counts them | the parity, smoke and shuffle tests |
| `SarfQuiz/Tests/SarfQuizTests/ShuffledFromTheEndTests.swift` (new, 37) | the shuffle's order, its count of numbers, every order | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/GradingTests.swift` (outside my list) | `bothParticiples(by:)` both ways; `eitherOfTwoRightOptionsIsRightInOnePick` | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ChoiceRuleTests.swift` (outside my list) | the range `1...2` | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/DerivedKindQuestionTests.swift` | `mushtaqqIsBothParticiples`; the walk takes every type spelt alike | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/DerivedFormQuestionTests.swift` | `wrongFormsOffered` looks over 96 seeds, not 48 | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/DerivedQuestionSmokeTests.swift` | the ports of the six new smoke checks | gate 1 |
| `web-prototype/test/smoke.mjs` | four checks for D33, two for D39 | gate 4 |
| `docs/ARCHITECTURE.md` (`wiring: derived-fixes`) | the choice response's `select` | you |
| `docs/max/cards/derived-fixes.md` (new) | this card | you |

## Read these first

1. **`grade()`'s choice case** (`Grading.swift`), and the JS's `CHOICE_JUDGES` (`grading.js`). This is the one
   judgement D33 needed: a one-pick choice takes any right option. A parse row is judged as before.
2. **`derivedKindQuestion(about:in:using:)`.** `rightTypes` is every noun type spelt as the drawn one. The options
   and the explanation follow from it. The precondition is why `ChoiceRule.derivedKind` is `1...2`.
3. **`Array.shuffledFromTheEnd(using:)`** and its two calls. This is the one order Swift changed to match the JS's.
4. **`dump-derived-questions.mjs`: `pickingFirst`, `recorded`, `linesFor`.** How a noun type is chosen and every
   number is written down, and the line format.
5. **`DerivedQuestionParityTests.eachDrawIsTheJSsQuestion`** and `expectEveryNumberUsed`. Swift must use exactly the
   JS's numbers, and offer the same options.

## For this kind of unit

- **Fix:** what the brief asked, and what was done.

| asked | done |
|---|---|
| D33: both types right options, either pick grades right, one pick, the explanation names both | yes, in `DerivedKindQuestion.swift` and `derived.js`. `grade()` and the JS's grading had to change too, and `ChoiceRule.derivedKind` (*Needs the owner* 1) |
| read how `grade()` judges a one-pick choice with two right options | it graded every pick wrong: an exact set match, in both. The JS also showed tick boxes for two right options (*Needs the owner* 1) |
| D39: Swift, handed the JS's numbers, picks the very same options | yes, for every maker and every entry. Each place Swift drew in another order is in the table above |
| keep the coverage (D40): the same 107 verbs, every verb type's give-ups | yes: 107 verbs, 609 lines (443 with a question), the widest pool's 57 give-ups, and `aMakerGivesUpOnlyWhereTheJSDoes` as built. `everyVerbKindAndNounTypeHasALine` now counts the 107 |
| a test that fails without each change | see the self-check under *Proof*. Every break below fails a test |
| smoke.mjs, a check per ruling | D33: four checks. D39: two (the order a maker draws in). All six are ported to `DerivedQuestionSmokeTests` |
| a fixture regenerated by its own script | `node tools/dump-derived-questions.mjs`, twice: for D33 (حجج III's two which-derivative lines) and for D39 |
| exit tests stay Mac-only | no exit test was added. The kind maker's stop has none, as before |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · A one-pick choice is right when its one pick is any right option; many picks must be exactly the right set, as before. A parse row is unchanged | a new response mode for "either is right"; mark only the drawn type right and accept the other in the builder | no | `grade()` (`Grading.swift`), `CHOICE_JUDGES` (`grading.js`), each `CHOICE` |
| 2 · The JS's choice response declares `select` (`'one'` or `'many'`), as an axis row does, and `isMultiSelect` reads it. A JS choice with no `select` makes `grade()` throw | keep counting it off `correct`, and give مُشْتَقّ tick boxes in the JS only | no | `choiceResponse` (`question.js`, `CHOICE`) |
| 3 · *Which derivative*'s options are the drawn type first, then the others, each right when the verb spells it as this noun, shuffled. It no longer goes through `singleCorrect`, which takes one right option | a `singleCorrect` that takes several right options | no | `derivedKindQuestion(about:in:using:)` (`CHOICE`) |
| 4 · The explanation joins every right type with "and the" | name only the drawn type, as before | no | `derivedKindQuestion(about:in:using:)` (`CHOICE`), `derived.js` |
| 5 · A shuffle of its own, `shuffledFromTheEnd(using:)` on `Array`, used only where the order picks the options. The last shuffle of the options stays the standard one | shuffle from the end in `singleCorrect` too, so the shown order can be compared; leave the standard shuffle and compare sets, as before | no | `Array+ShuffledFromTheEnd.swift` (`CHOICE`) |
| 6 · The twin writes four draws per verb, kind and noun type: the question's facts once a line, and each draw's numbers and options (625 KB) | one line per draw with the whole question (about 1 MB); more draws | yes: the parity test | `dump-derived-questions.mjs` (`CHOICE`, `DRAWS`) |
| 7 · The entries are replayed too: twenty draws of each kind from each plan's pool | the makers only | no | `eachEntryDrawIsTheJSsQuestion` (`CHOICE`) |
| 8 · Swift must use exactly the JS's numbers, none left over, not only none past the end | `!ranOut` alone, as the meaning twin checks | no | `expectEveryNumberUsed` (`CHOICE`) |
| 9 · The options are compared as a set, with their count, because the last shuffle differs | compare the shown order (needs choice 5's other way) | no | `expectSameQuestion` (`CHOICE`) |
| 10 · `ReplayedRandomNumbers` is a shared test helper in its own file, with a `FUTURE FIX` for the meaning twin's private copy | private to the parity test, as the meaning twin's is | no | `ReplayedRandomNumbers.swift` (`CHOICE`) |
| 11 · The D39 smoke checks hand each maker ⅙ (the ism fāʿil) and then ½ for every shuffle: خرج X offers Form I's خَارِج, and نَاصِر is asked against II, III and VII | random numbers from a seed; a check per maker | no | `smoke.mjs`, `theOrderAMakerDrawsItsNumbersIn`, each `CHOICE` |
| 12 · `wrongFormsOffered` looks over 96 seeds, not 48. On the new shuffle 48 gave نصر I only ten ism fāʿil questions, and Form II never came up | pick seeds that happen to pass | no | `DerivedFormQuestionTests.wrongFormsOffered` (`CHOICE`) |

## Proof

- **SarfQuiz:** `swift test`: 700 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages, as at
  the base). The brief gives 692 at the base. The eight new tests: `eitherOfTwoRightOptionsIsRightInOnePick`,
  `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`, `theOrderAMakerDrawsItsNumbersIn`, three in
  `ShuffledFromTheEndTests`, and `eachEntryDrawIsTheJSsQuestion`. `everyQuestionIsTheJSs` is now
  `eachDrawIsTheJSsQuestion`. The parity suite takes about 4 s, down from about 11 s.
- **SarfCore:** `swift test`: 463 tests in 91 suites passed, 2 known issues, the brief's count. No SarfCore file
  changed.
- **App:** `ios/tools/agent-app-test.sh` (Awzan Agents), at the last code commit: 559 tests in 84 suites passed,
  `** TEST SUCCEEDED **`, exit 0, the brief's count. Log: `$TMPDIR/sprint-derived-fixes/app-test-final.log`.
- **JS smoke:** `node web-prototype/test/smoke.mjs`: 517 passed, 0 failed (511 at the base, plus 4 and 2); v1-parity
  112 passed.
- **Corpus:** `node web-prototype/tools/export-content.mjs --check`: up to date.
- **Every dump:** `--check` on all nine `web-prototype/tools/dump-*.mjs`: each up to date. The derived dump says: 2
  plans and 57 give-ups of the widest pool, 107 verbs × 3 kinds: 609 lines, 443 with a question, each drawn 4 times;
  120 entry draws.
- **Parity snapshot** (`ARCHITECTURE.md` §10, with `derivedNounMeaning` added to each noun line): the base's
  `web-prototype`, from `git archive 8992601`, and this branch's. 76,616 lines each, zero diff. Script and dumps in
  `$TMPDIR/sprint-derived-fixes/`.
- **The twin (gate 3):** every draw replayed: 609 lines × 4 draws (one for a refusal) and 120 entry draws, each
  using exactly the JS's numbers.
- **A self-check of thirteen Swift breaks**, each made alone, the grading, choice-rule, derived and shuffle suites
  run (105 tests), then put back. Script `$TMPDIR/sprint-derived-fixes/scripts/breaks.py`, results in
  `$TMPDIR/sprint-derived-fixes/breaks.log`. Each failed a test:

| # | break | caught by |
|---|---|---|
| 1 | one pick graded as the exact set | `eitherOfTwoRightOptionsIsRightInOnePick`, `aChoiceIsRightByItsSelectionRule`, `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples` |
| 2 | many picks graded right as any part of the right set | `oneOfTwoRightOptionsIsWrongWithTickBoxes`, `aChoiceIsRightByItsSelectionRule` |
| 3 | only the drawn noun type right | `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`, `everyQuestionHoldsTogether`, `eachDrawIsTheJSsQuestion` |
| 4 | the explanation names only the drawn type | `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`, `eachDrawIsTheJSsQuestion` |
| 5 | which derivative asked with tick boxes | eight tests, `mushtaqqIsBothParticiples` and both replays among them |
| 6 | which derivative's options not shuffled | `eachDrawIsTheJSsQuestion`, `eachEntryDrawIsTheJSsQuestion` (two numbers left over) |
| 7 | the shuffle walks from the front | `itGivesThePrototypesOrder`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| 8 | the shuffle never leaves a position in place (`0..<position`) | the same four, and `everyOrderComesOut` |
| 9 | pick the derivative back on the standard shuffle | `theOrderAMakerDrawsItsNumbersIn`, both replays |
| 10 | which form back on the standard shuffle | `theOrderAMakerDrawsItsNumbersIn`, both replays |
| 11 | the entry picks its verb from the end of the pool | `eachEntryDrawIsTheJSsQuestion` only: the makers are handed their verb |
| 12 | pick the derivative offers two wrong words at most | `istakhrajaItsIsmFail`, `mumassIsTwoOfItsVerbsNouns`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| 13 | `ChoiceRule.derivedKind` back to `2...2` | `theDerivedKindsWrongOptionRanges`; the kind tests' process stops at the maker's precondition, so the run fails |

- **And six JS breaks**, each made alone, smoke and the derived dump's `--check` run, then put back. Script
  `$TMPDIR/sprint-derived-fixes/scripts/js-breaks.py`, results in `$TMPDIR/sprint-derived-fixes/js-breaks.log`:

| # | break | caught by |
|---|---|---|
| J1 | one pick graded as the exact set (`one: matches`) | smoke: "either participle grades right for مُشْتَقّ, the maṣdar wrong" |
| J2 | only the drawn kind right | smoke: three of the D33 checks; the dump's `--check` |
| J3 | tick boxes counted off the right options again | smoke: "مُشْتَقّ asks which derivative with both participles right, in one pick" |
| J4 | the shuffle walks from the front | smoke: both D39 checks; the dump's `--check` |
| J5 | the explanation names only the drawn kind | smoke: "the explanation names both participles"; the dump's `--check` |
| J6 | the dump hands out even numbers | the dump's `--check` |

- **Comments:** each of the twelve choices has a `CHOICE:` comment where it applies; the ones the code commits left
  out are in `derived-fixes — each choice on the card is named where it applies`, comments only. New doc comments end
  with `Used by:`. No Swift code comment names a unit, a decision or the JS; the tests say where an expected value
  came from.
- **History:** the first two commits are the earlier writer's. I made the first again without its `FUTURE FIX` on
  `judge()` (*Needs the owner* 2), and kept the second as it was.

**Not checked:** no screen draws a choice's options yet, so no screen has been seen to show two right options after
a pick, in Swift or the JS (the web preview is not started in a unit). The order the options are shown in is not
compared with the JS's: the last shuffle differs (choice 5). Six of the seven nouns spelt as both participles are
not in the twin's 107 verbs. Only حجج III's مُحَاجّ is replayed; the rest are covered by
`DerivedKindQuestionTests.everyQuestionHoldsTogether` over the widest pool. A release build was not run.

## Checker found

*First pass, at `d94a9be`. `git status --short` was empty before the first break and is empty after the last.*

**The gates, re-run by the checker.**

- SarfCore: 463 tests in 91 suites passed, 2 known issues.
- SarfQuiz: 700 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages).
- App (`ios/tools/agent-app-test.sh`, Awzan Agents): 559 tests in 84 suites passed, `** TEST SUCCEEDED **`, exit 0.
- JS smoke: 517 passed, 0 failed.
- `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date. The derived dump: 107 verbs,
  609 lines, 443 with a question, 57 give-ups, 120 entry draws.
- Parity snapshot (`ARCHITECTURE.md` §10, with `derivedNounMeaning` on each noun line): the base from `git archive
  8992601` against this branch, 76,616 lines each, zero diff.
- Logs and scripts: `$TMPDIR/sprint-derived-fixes/checker/`.

**What `grade()` did at the base**, checked against the card: Swift graded a choice as `picked == correctKeys`, and
one pick takes exactly one key, so a one-pick choice with two right options could never be right. The JS's
`matches()` was the same exact match, and `isMultiSelect` was `correct.length > 1`. The card is right. The seven
nouns spelt as both participles are in the widest pool, as the card says: ردد III and VI, حبب VI, مسس III, حجج III,
شقق VIII, بيع VIII.

**Findings**

1. **Medium. The Swift tip sweep stops the test process if it draws مُشْتَقّ.** `TipSweepTests.rightAnswer(to:)`
   answers a choice with every right option. A one-pick مُشْتَقّ question now has two, so `grade()` stops at
   `checkPickCount`. The sweep's derived plan (sālim and muḍāʿaf, forms I, II, IV, VIII and X) holds شقق VIII. Seed 31
   happens not to draw مُشْتَقّ in its 300 questions. A probe with seed 1 in its place stopped
   `swift test --filter TipSweepTests` with "Grading.swift:100: Precondition failed: the question takes one pick,
   not 2". The probe was put back. Any change to the stream, such as a lexicon edit or an engine switch, can bring it
   back. The JS has the same gap. `smoke.mjs`'s tip sweep (`rightJudgements`) grades both right keys as one
   answer. `CHOICE_JUDGES.one` now grades that wrong, so "no tip fires on a correct answer" skips مُشْتَقّ
   silently. `TipSweepTests.swift` is outside the brief's list, and the card doesn't mention it. The right answer
   to a one-pick choice should be one right option.
2. **Low. Nothing tests that a JS choice with no `select` makes `grade()` throw** (break J2). Choice 2 rests on that
   throw.
3. **Low. Files and a skeleton value outside the brief.** The six files in *Needs the owner* 1 were changed, not only
   named. BRIEF.md asks for such a change to be named and left. D33 can't hold without them, so this is the
   owner's call, not a fix. Also, `ChoiceRule.derivedKind`'s `2...2` is the builders skeleton's own value
   (`question-builders.md:399`), next to "Every kind is one pick, which is what `singleCorrect` makes". *Needs the
   owner* 5 names only `:391`.
4. **Low. The spec line `02-quiz.md:110`, "Grading's 'multi' stays derived", no longer holds.** The JS's `grade()`
   now reads the declared `select`. The wiring commit updates `ARCHITECTURE.md` but not the spec, and the card doesn't
   say so.
5. **Low. A name and a *Used by*.** `rightTypes` in `derivedKindQuestion(about:in:using:)` would stand alone as
   `rightNounTypes` (checklist 16). `singleCorrect`'s *Used by* still reads "the from-meaning and derived builders",
   but the which-derivative maker no longer calls it.

**Deliberate breaks.** There were 25, each made alone and put back by writing the file's original bytes, with the
status checked clean after each. For a Swift break the grading, choice-rule, derived and shuffle suites ran (78
tests). For a JS break, smoke and the derived dump's `--check` ran. Script:
`$TMPDIR/sprint-derived-fixes/checker/scripts/breaks.py`. Results: `breaks.log`.

| # | break | caught by |
|---|---|---|
| S1 | `grade()`'s one and many cases swapped | `aChoiceIsRightByItsSelectionRule`, `eitherOfTwoRightOptionsIsRightInOnePick`, `oneOfTwoRightOptionsIsWrongWithTickBoxes`, `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples` |
| S2 | one pick right for any pick when two options are right (`correctKeys.count > 1 \|\|`) | the same, less the tick-box test |
| S3 | the explanation names the right types in reverse order | `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`, `eachDrawIsTheJSsQuestion` |
| S4 | the explanation joins them with " and " | the same three |
| S5 | which derivative shuffles its options twice | `eachDrawIsTheJSsQuestion`, `eachEntryDrawIsTheJSsQuestion` |
| S6 | which derivative picks its noun from the reversed list | both replays |
| S7 | only the first type spelt alike is right (`prefix(1)`) | `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`, `everyQuestionHoldsTogether`, `eachDrawIsTheJSsQuestion` |
| S8 | `ChoiceRule.derivedKind` is `0...2` | `theDerivedKindsWrongOptionRanges` |
| S9 | the shuffle also visits position 0, asking for one number more | `itAsksForOneNumberFewerThanItHasElements`, `itGivesThePrototypesOrder`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| S10 | each position swaps with any position (`0..<count`) | `itGivesThePrototypesOrder`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| S11 | pick the derivative shuffles every form, not only the root's own | `theOrderAMakerDrawsItsNumbersIn`, both replays |
| S12 | which form offers two wrong forms at most | `nasirIsFromFormI`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| S13 | which form keeps a form that writes the same word (`return true`) | **nothing.** No verb today hits this condition: in the widest pool, no other form writes any verb's noun of the same type (0 of 11,888 comparisons, a JS probe). This is s4-4's code, not this unit's, and only a made-up root could test it |
| S14 | an entry tries one verb, not 60 | `itGivesUpAfter60Verbs`, `eachVerbIsOneOfThePoolsPickedAtRandom`, `theFirstQuestionMadeIsGivenBack` |
| S15 | pick the derivative puts the other forms' words before the verb's own nouns | `istakhrajaItsIsmFail`, `theOrderAMakerDrawsItsNumbersIn`, both replays |
| J1 | one pick right only when it is the first right option | smoke: "either participle grades right for مُشْتَقّ, the maṣdar wrong" |
| J2 | a choice with no `select` is judged as one pick (`?? CHOICE_JUDGES.one`) | **nothing** (finding 2) |
| J3 | `singleCorrect` declares many | smoke: "fromMeaning has exactly one right answer" |
| J4 | `isMultiSelect` reads `'one'` | smoke: the one-pick مُشْتَقّ check, and "fromMeaning has exactly one right answer" |
| J5 | the right kinds reversed | smoke: two D33 checks; the dump's `--check` |
| J6 | which derivative's options not shuffled | the dump's `--check` only; smoke passes |
| J7 | pick the derivative doesn't shuffle the forms | smoke: the D39 pick check; the dump's `--check` |
| J8 | which form keeps two wrong forms | smoke: the D39 form check; the dump's `--check` |
| J9 | the dump's first number is `pick / count`, without the half | the dump's `--check`, which stops |
| J10 | which derivative declares many | smoke: two D33 checks |

**Gate 6.** `ios/tools/unit-files.sh` lists 21 files in the unit's own commits and `docs/ARCHITECTURE.md` in
`wiring: derived-fixes`. The brief's list covers all but the six files in *Needs the owner* 1 (finding 3).
`Array+ShuffledFromTheEnd.swift`, `ReplayedRandomNumbers.swift` and `ShuffledFromTheEndTests.swift` are new files in
the folders the brief names. The card matches the diff: the files and their line counts, the fixture's 625 KB, the
eight new tests, the twelve `CHOICE:` comments, the two `FUTURE FIX`es and the wiring diff. Every commit ends with
the co-author line. The comments-only commit changes comments only. The Swift kind maker is a literal port of the
new JS one. The pick and form makers' shuffles now follow `question.js`'s `shuffle()`.

**Checklist items checked:** 1–4, 6–8, 10–12, 14, 16–24, 26–28 and 30. Items 5, 9, 13, 15 and 32 don't apply to
this diff. Items 29 and 31 were followed in the checker's own runs.

**Not checked by the checker:** the full SarfQuiz suite for each break (only the 78 tests named above), any screen,
and the order the options are shown in, which the twin leaves out by design (choices 5 and 9).

## Wiring

`wiring: derived-fixes`, `docs/ARCHITECTURE.md`:

````diff
 ```js
-| { mode: 'choice', options: [{ar, en, valueKey}], correct: [valueKey] }
+| { mode: 'choice', select, options: [{ar, en, valueKey}], correct: [valueKey] }
 | { mode: 'input',  accepted: [string] }
@@
 are guaranteed by construction in `choiceResponse()` instead.
-`multiSelect` is derived (`correct.length > 1`), never stored.
+A choice's `select` is **declared** by its builder too, never counted off
+`correct`: مُشْتَقّ is both the ism fāʿil and the ism mafʿūl, so *Which
+derivative is this?* has two right options and still takes one pick. One pick
+is right when it is any right option; many must be exactly the right set.
````

## Leaves for later

- `FUTURE FIX, one replaying source` (`ReplayedRandomNumbers.swift`): `FromMeaningQuestionParityTests` keeps a private
  copy, `JSRandomNumbers`, and should use this one.
- `FUTURE FIX, one seeded random` (`dump-derived-questions.mjs`): the odd-number mulberry32 is copied from
  `dump-from-meaning-questions.mjs`. The dumps that replay `Math.random` should share one copy.
  `dump-produce-questions.mjs` already carries the same-named note for the dumps that seed it.
- The parse twin, if D39 is to hold for every twin (*Needs the owner* 4).
- If a twin should ever compare the order options are shown in, `singleCorrect` would shuffle from the end too.
