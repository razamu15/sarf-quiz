# derived-fixes · the derived builder's two rulings: either participle right (D33), and a twin that replays the JS (D39)

*Branch `u/derived-fixes` · base `8992601` · kind: Fix (for s4-4, a Logic unit) · merged at `<commit>` (I fill this in
at merge)*

## Needs the owner

1. **Seven files outside my list, changed, not only named.** D33 can't hold without the first six, and the seventh
   stops its test run on a seed that draws مُشْتَقّ. Each is yours to keep or send back.
   - `Grading.swift`, `GradingTests.swift`, `grading.js`, `question.js`. What I found in `grade()` at the base: a
     choice was right only when its picks were exactly the right options (`isCorrect: picked == correctKeys`), and a
     one-pick choice takes exactly one pick. So a one-pick question with two right options could never be answered
     right. The JS's `matches()` was the same exact set match. The JS also counted two right options as tick boxes
     (`isMultiSelect` was `correct.length > 1`), so مُشْتَقّ would have stopped being one-pick there. Both `grade()`s
     now judge by the declared pick: one pick is right when it is any right option; many must be exactly the right
     set. The JS's choice response now declares its pick (`select`), as Swift's and a parse row already do.
   - `ChoiceRule.swift`, `ChoiceRuleTests.swift`. `ChoiceRule.derivedKind`'s wrong-option range is `1...2`, not
     `2...2`. مُشْتَقّ has one wrong type, the maṣdar, and the maker stops when the count is outside the range.
   - `TipSweepTests.swift` (fix round 1). Its right answer to a choice was every right option at once. A one-pick
     مُشْتَقّ question has two, so `grade()` stopped the test run (D13). Seed 31's 300 questions miss مُشْتَقّ;
     seed 1's don't. It now answers a one-pick choice once per right option, and asks مُشْتَقّ on its own.
2. **Files other units change too.** The merge needs to keep both sides of each:
   - `Grading.swift` and `grading.js`: D32's unit (parse-fixes, the Form row, either form right) changes the parse
     row's `judge()`. This unit changes only the choice case and leaves `judge()` as it was. The two edits are in
     different functions. The earlier writer of this unit had left a `FUTURE FIX` on `judge()` for the one-pick
     Form row. I took it out, because D32 already settles that row.
   - `smoke.mjs`'s tip sweep: parse-fixes changes `rightJudgements`' parse branch to its `rightPicks(q)`; this unit
     adds a one-pick choice branch just below it and a count of right answers graded wrong. tip-fix (D34) adds
     part-right sweeps beside them. `TipSweepTests.swift`: tip-fix adds two sweeps and changes
     `theTipsAreTheSameAskedTwice`; this unit changes `rightAnswer(to:)` (now `everyRightAnswer(to:)`) and
     `noTipFollowsARightAnswer`, and adds one test. parse-fixes answers a one-pick *row* with its first right chip;
     this unit answers a one-pick *choice* with each right option (choice 13).
3. **Ledger rows 93 and 94 change.** Row 93 (sets over 200 draws, 600 seeds) is replaced by choice 6 below. Row 94
   still holds, but its `withFirstPick` is now `pickingFirst`, and the number it picks with is written down with the
   others.
4. **D39 says every twin replays the JS's numbers. The parse twin still doesn't.** `ParseQuestionParityTests` checks
   the doer row's wrong chips by count only (its `CHOICE`). That twin is outside this brief.
5. **Two skeleton lines are now history.** `docs/max/skeletons/question-builders.md:391` says the JS counts its pick:
   "multi-select when two options are right". `:399` gives `derivedKind`'s range as `2...2`, beside "Every kind is
   one pick, which is what `singleCorrect` makes"; the range is now `1...2`, and the kind maker makes its options
   without `singleCorrect` (choice 3). Skeletons are fixed, so I left both.
6. **A decision record says the old rule.** `product-spec/DECISIONS.md:165` (D-60) says "`isMultiSelect` stays
   *derived* for grading". The JS's grading now reads the declared `select`. The screen spec's line saying the same
   is changed in `wiring: derived-fixes` (the second); the decision record is yours, so I left it.
7. **`singleCorrect`'s *Used by*** (`Models/SingleCorrect.swift`, outside my list) reads "the from-meaning and
   derived builders". Two of the three derived makers still call it; the which-derivative maker no longer does. If
   you want the callers named, it is one line: `fromMeaningQuestion`, `derivedPickQuestion`,
   `derivedFormQuestion`.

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
     rightNounTypes ← every noun spelt as noun.word  rightKinds ← every kind spelt as word
     options: the three types, right if in           choiceResponse('one', shuffle([kind, …others]),
       rightNounTypes; shuffled; .choice(.one, …)      rightKinds)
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
| `SarfQuiz/Sources/SarfQuiz/Builders/DerivedKindQuestion.swift` | every type spelt as the noun is right (`rightNounTypes`); the options in one pick; the explanation names each right type | dispatch |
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
| `SarfQuiz/Tests/SarfQuizTests/TipSweepTests.swift` (outside my list, fix round 1) | `everyRightAnswer(to:)`: a one-pick choice answered once per right option; `noTipFollowsEitherParticipleOfMushtaqq` | gate 1 |
| `web-prototype/test/smoke.mjs` | four checks for D33, two for D39; in fix round 1, the tip sweep's right answers and a count of any graded wrong, مُشْتَقّ swept on its own, and the throw for a choice with no `select`; in fix round 2, two picks or none on مُشْتَقّ grade wrong; in fix round 3, مُشْتَقّ with tick boxes is right only with both participles | gate 4 |
| `docs/ARCHITECTURE.md` (`wiring: derived-fixes`) | the choice response's `select` | you |
| `product-spec/screens/02-quiz.md` (the second `wiring: derived-fixes`) | grading reads the declared `select` | you |
| `docs/max/cards/derived-fixes.md` (new) | this card | you |

## Read these first

1. **`grade()`'s choice case** (`Grading.swift`), and the JS's `CHOICE_JUDGES` (`grading.js`). This is the one
   judgement D33 needed: a one-pick choice takes any right option. A parse row is judged as before.
2. **`derivedKindQuestion(about:in:using:)`.** `rightNounTypes` is every noun type spelt as the drawn one. The options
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
| a test that fails without each change | see the self-checks under *Proof*. Every break there fails a test but JB3, a count that guards the sweep itself |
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
| 13 · The tip sweeps answer a one-pick choice once per right option, so each of مُشْتَقّ's participles is graded and checked for tips. مُشْتَقّ is also asked on its own, twelve draws, since the stream meets it only now and then | its first right option alone, as parse-fixes's `rightPicks` answers a one-pick row; add a hand-made مُشْتَقّ question to the swept stream | no | `TipSweepTests.everyRightAnswer(to:)`, `smoke.mjs` `rightJudgements` (`CHOICE`) |
| 14 · The JS many-pick judge is checked on مُشْتَقّ's own question with its `select` changed to `'many'`, since no JS builder asks for many picks today. Both participles grade right; one of them, nothing, or a set with the maṣdar grade wrong. Swift's `aChoiceIsRightByItsSelectionRule` already walks every set | a choice question written out by hand; a line under *Not checked* instead of a check | no | `smoke.mjs`, `withTickBoxes` (`CHOICE`) |

## Proof

*After fix round 3, at `derived-fixes — smoke: the tick-box check's choice named where it applies`; logs in
`$TMPDIR/sprint-derived-fixes/round-3/` (rounds 1 and 2's in `round-1/` and `round-2/`).*

- **SarfQuiz:** `swift test`: 701 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages, as at
  the base), again after fix rounds 2 and 3, which changed no Swift. The brief gives 692 at the base. The nine new
  tests: `eitherOfTwoRightOptionsIsRightInOnePick`, `mushtaqqIsBothParticiples`, `aNounSpeltAsBothParticiples`,
  `theOrderAMakerDrawsItsNumbersIn`, three in `ShuffledFromTheEndTests`, `eachEntryDrawIsTheJSsQuestion`, and in fix
  round 1 `noTipFollowsEitherParticipleOfMushtaqq`. `everyQuestionIsTheJSs` is now `eachDrawIsTheJSsQuestion`. The
  parity suite takes about 4 s, down from about 11 s.
- **SarfCore:** `swift test`: 463 tests in 91 suites passed, 2 known issues, the brief's count. No SarfCore file
  changed.
- **App:** `ios/tools/agent-app-test.sh` (Awzan Agents), at the last code commit: 559 tests in 84 suites passed,
  `** TEST SUCCEEDED **`, exit 0, the brief's count. Log: `$TMPDIR/sprint-derived-fixes/round-3/app-test.log`.
- **JS smoke:** `node web-prototype/test/smoke.mjs`: 522 passed, 0 failed (511 at the base, plus 4 and 2, 3 in fix
  round 1, 1 in fix round 2, and 1 in fix round 3); v1-parity 112 passed. Fix round 3's check, "many picks for
  مُشْتَقّ: both participles grade right; one of them, nothing, or a set with the maṣdar grade wrong", needs no new
  Swift port: `GradingTests.aChoiceIsRightByItsSelectionRule` grades every set of picks on `bothParticiples(by:
  .many)`, `oneOfTwoRightOptionsIsWrongWithTickBoxes` names the two single picks, and `aChoiceWithNothingPickedStops`
  tests the empty one. Fix round 2's check, "one pick for مُشْتَقّ: both
  participles at once grade wrong, and so does nothing picked", has no Swift port: Swift's `grade()` stops on both
  before it judges (`checkPickCount`), and `GradingStopTests.twoPicksOnAOnePickQuestionStops` and
  `aChoiceWithNothingPickedStops` test those stops. Two of round 1's three are ported to `TipSweepTests`: "every
  right answer the sweep gives grades right" is `noTipFollowsARightAnswer`'s first `#expect`, and "either participle
  of مُشْتَقّ, picked alone, is a right answer with no tip" is `noTipFollowsEitherParticipleOfMushtaqq`. The third,
  "grade() throws for a choice that declares no pick", has no port: Swift can't make a `Response.choice` without a
  `SelectionRule`.
- **Corpus:** `node web-prototype/tools/export-content.mjs --check`: up to date, in all three fix rounds too.
- **Every dump:** `--check` on all nine `web-prototype/tools/dump-*.mjs`: each up to date, in fix rounds 2 and 3
  too. The derived dump says: 2 plans and 57 give-ups of the widest pool, 107 verbs × 3 kinds: 609 lines, 443 with a
  question, each drawn 4 times; 120 entry draws.
- **Parity snapshot** (`ARCHITECTURE.md` §10, with `derivedNounMeaning` added to each noun line): the base's
  `web-prototype`, from `git archive 8992601`, and this branch's. 76,616 lines each, zero diff, again after fix
  round 1. Script in `$TMPDIR/sprint-derived-fixes/scripts/`, dumps in `$TMPDIR/sprint-derived-fixes/round-1/`.
  Fix rounds 2 and 3 changed only `smoke.mjs`, which the snapshot doesn't read, so it was not run again.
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

- **Fix round 1's breaks**, each made alone, the suite run, then put back byte for byte; `git status` showed only
  the round's own edits after each. Swift: `swift test --filter TipSweepTests`, logs
  `$TMPDIR/sprint-derived-fixes/round-1/break-*.log`. JS: smoke, script
  `$TMPDIR/sprint-derived-fixes/round-1/scripts/js-breaks.py`, results in `round-1/js-breaks.log`. A probe with
  seed 1 in the sweep's place, the seed the checker found stops the run, now passes.

| # | break | caught by |
|---|---|---|
| T1 | the Swift sweep answers a one-pick choice with every right option at once, as before | `noTipFollowsEitherParticipleOfMushtaqq`: `grade()` stops the run, "the question takes one pick, not 2" |
| T2 | the Swift sweep answers a one-pick choice with its first right option only | `noTipFollowsEitherParticipleOfMushtaqq`: one answer, not two |
| JB1 | the JS sweep answers a one-pick choice with every right option at once, as before | smoke: "either participle of مُشْتَقّ, picked alone, is a right answer with no tip" |
| JB2 | the JS sweep answers a one-pick choice with its first right option only | the same check |
| JB3 | a right answer graded wrong is skipped again, not counted | **nothing**, and nothing should: the count is the sweep's own guard, and with JB1 or JB2 left out no right answer grades wrong. Made with JB1, the مُشْتَقّ check still fails |
| JB4 | a choice with no `select` judged as one pick (`?? CHOICE_JUDGES.one`; the checker's J2) | smoke: "grade() throws for a choice that declares no pick" |
| JB5 | a choice with no `select` judged as many picks | the same check |

- **Fix round 2's breaks**, each made alone in `grading.js`'s `CHOICE_JUDGES.one`, smoke run, then put back byte for
  byte; `git status` showed only the round's own edit after the last. Script
  `$TMPDIR/sprint-derived-fixes/round-2/scripts/js-breaks.py`, results in `round-2/js-breaks.log`.

| # | break | caught by |
|---|---|---|
| N3 | the judge loses its count: `given.every((v) => expected.includes(v))` (the checker's) | smoke: "one pick for مُشْتَقّ: both participles at once grade wrong, and so does nothing picked" |
| R2a | one pick or none: `given.length <= 1 && …`, so nothing picked grades right | the same check |
| R2b | one pick or more: `given.length >= 1 && …`, so both participles grade right | the same check |

- **Fix round 3's breaks**, each made alone in `grading.js`'s `CHOICE_JUDGES.many` (N6 in `matches()`), smoke run, then put back byte for
  byte; `git status` showed only the round's own edit after each. Script
  `$TMPDIR/sprint-derived-fixes/round-3/scripts/js-breaks.py`, results in `round-3/js-breaks.log`. R3b passed the
  check as first written, so it now has `['ismFail', 'masdar']`, a wrong set of the right size.

| # | break | caught by |
|---|---|---|
| N5 | the judge loses its count: `given.every((v) => expected.includes(v))` (the checker's) | smoke: "many picks for مُشْتَقّ: both participles grade right; one of them, nothing, or a set with the maṣdar grade wrong" |
| R3a | any right pick will do: `given.some((v) => expected.includes(v))` | the same check |
| R3b | only the count: `given.length === expected.length` | the same check |
| R3c | every right option, and anything else besides: `expected.every((v) => given.includes(v))` | the same check |
| N6 | `matches()` loses its length check (the checker's recheck-2 break, which smoke missed even at the base) | the same check, now in smoke; `dump-tips.mjs --check` too, as before. Log `round-3/n6.log` |

- **Comments:** each of the fourteen choices has a `CHOICE:` comment where it applies; the ones the code commits left
  out are in `derived-fixes — each choice on the card is named where it applies`, comments only, and choice 14's in
  `derived-fixes — smoke: the tick-box check's choice named where it applies`. New doc comments end
  with `Used by:`. No Swift code comment names a unit, a decision or the JS; the tests say where an expected value
  came from.
- **History:** the first two commits are the earlier writer's. I made the first again without its `FUTURE FIX` on
  `judge()` (*Needs the owner* 2), and kept the second as it was.

**Not checked:** no screen draws a choice's options yet, so no screen has been seen to show two right options after
a pick, in Swift or the JS (the web preview is not started in a unit). The order the options are shown in is not
compared with the JS's: the last shuffle differs (choice 5). Six of the seven nouns spelt as both participles are
not in the twin's 107 verbs. Only حجج III's مُحَاجّ is replayed; the rest are covered by
`DerivedKindQuestionTests.everyQuestionHoldsTogether` over the widest pool. A release build was not run. The JS
tip sweep's stream is not seeded, so whether it meets مُشْتَقّ changes from run to run; the check that asks مُشْتَقّ
on its own covers it every run. The checker's S13 (which form keeping a form that writes the same word) is still
caught by nothing: no verb in today's lexicon reaches that condition, and it is s4-4's code, not this unit's.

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
   Writer: agreed it is your call; the files stay changed because D33 can't hold without them, *Needs the owner* 1
   now names all seven (the tip sweep is the seventh), and *Needs the owner* 5 names `:399` too.
4. **Low. The spec line `02-quiz.md:110`, "Grading's 'multi' stays derived", no longer holds.** The JS's `grade()`
   now reads the declared `select`. The wiring commit updates `ARCHITECTURE.md` but not the spec, and the card doesn't
   say so.
5. **Low. A name and a *Used by*.** `rightTypes` in `derivedKindQuestion(about:in:using:)` would stand alone as
   `rightNounTypes` (checklist 16). `singleCorrect`'s *Used by* still reads "the from-meaning and derived builders",
   but the which-derivative maker no longer calls it.
   Writer: `rightTypes` is now `rightNounTypes`. I left `singleCorrect`'s line: the pick and form makers still call
   it, so it still holds, and `SingleCorrect.swift` is outside my list; *Needs the owner* 7 gives the one-line change.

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

### Recheck 1

*At `9c94638`. `git status --short` was empty before the first break and after the last. Logs and the script:
`$TMPDIR/sprint-derived-fixes/checker-r1/` (`scripts/breaks.py`, `breaks.log`, `swift-breaks.out`).*

**The gates, re-run by the checker.**

- SarfCore: 463 tests in 91 suites passed, 2 known issues.
- SarfQuiz: 701 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages).
- App (`ios/tools/agent-app-test.sh`, Awzan Agents): 559 tests in 84 suites passed, `** TEST SUCCEEDED **`, exit 0.
- JS smoke: 520 passed, 0 failed; v1-parity 112 passed.
- `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date.
- Parity snapshot (`ARCHITECTURE.md` §10, with `derivedNounMeaning` on each noun line): the base from `git archive
  8992601` against this branch, 76,616 lines each, zero diff.

The card's numbers match these.

**Each finding, final state.**

| # | finding | state | how it was checked |
|---|---|---|---|
| 1 | medium: the tip sweeps answer a one-pick مُشْتَقّ question with both right options | **fixed** | The seed-1 probe now passes (`TipSweepTests`, 6 tests). The old answer put back in `everyRightAnswer(to:)` (F1S) stops the run at `grade()`'s "the question takes one pick, not 2". Run alone, `noTipFollowsEitherParticipleOfMushtaqq` is the test that stops. `noTipFollowsARightAnswer` alone passes on seed 31, so the new test is what catches it. The JS sweep's one-pick branch dropped (F1J) fails smoke: "either participle of مُشْتَقّ, picked alone, is a right answer with no tip" |
| 2 | low: no test of the JS throw for a choice with no `select` | **fixed** | J2 made again (`?? CHOICE_JUDGES.one`): smoke fails "grade() throws for a choice that declares no pick" |
| 3 | low: files and a skeleton value outside the brief | **answered** | The owner's call. *Needs the owner* 1 names all seven files, and 5 names `question-builders.md:391` and `:399` |
| 4 | low: `02-quiz.md:110` still said grading's "multi" is derived | **fixed** | `wiring: derived-fixes` (`4671846`) rewrites the line. `DECISIONS.md:165` (D-60) still says the old rule, and *Needs the owner* 6 names it |
| 5 | low: `rightTypes`; `singleCorrect`'s *Used by* | **fixed** | The name is now `rightNounTypes`, and nothing named `rightTypes` is left. The *Used by* line is answered: the pick and form makers still call `singleCorrect`, so "the derived builders" still holds, and *Needs the owner* 7 gives the one-line change |
| 6 | **new, low:** nothing tests the JS one-pick judge's count | **open** | N3 below. `CHOICE_JUDGES.one` without `given.length === 1` grades two right picks (`['ismFail', 'ismMaful']` on مُشْتَقّ) and an empty pick right, and smoke and the dump's `--check` still pass. Swift stops on both (`checkPickCount`, tested by `GradingStopTests`). The JS has no stop, so the judge's count is its only guard. One smoke check would close it, e.g. `!grade(q, ['ismFail', 'ismMaful']).correct && !grade(q, []).correct` on مُشْتَقّ |

The S13 break from the first pass is still caught by nothing. It is named under *Not checked*, with the reason: no
verb in today's lexicon reaches that condition, and the code is s4-4's.

**New breaks, one part over from the fixed ones.** Each was made alone and put back by writing the file's original
bytes back, with the status checked clean after each. Swift breaks ran the whole SarfQuiz suite (701 tests). JS
breaks ran smoke and the derived dump's `--check`.

| # | break | caught by |
|---|---|---|
| N1 | `Confusion.all(in:)`: a right choice has no confusion only when it has one right option (`answer.isCorrect && options.count(where: \.isCorrect) == 1`) | `noTipFollowsEitherParticipleOfMushtaqq` only |
| N2 | the JS `tipsFor()`: a right answer gets no tip unless it is a choice with two right options | smoke: "either participle of مُشْتَقّ, picked alone, is a right answer with no tip". In that run the unseeded sweep also met مُشْتَقّ ("no tip fires on a correct answer — 2 did") |
| N3 | the JS `CHOICE_JUDGES.one` loses its count: `given.every((v) => expected.includes(v))` | **nothing** (finding 6) |
| N4 | Swift's `checkPickCount`: `case .one: break`, so two picks on a one-pick question or row no longer stop | `GradingStopTests.twoPicksOnAOnePickQuestionStops`, `twoPicksOnAOnePickRowStops` |

**Gate 6, the fix round.** `ios/tools/unit-files.sh` lists 22 files in the unit's own commits, the first pass's 21
and `TipSweepTests.swift`, and `docs/ARCHITECTURE.md` and `product-spec/screens/02-quiz.md` in the wiring
commits. The round changed `TipSweepTests.swift`, `smoke.mjs`, `DerivedKindQuestion.swift` (the rename only) and the
spec line. Checked against the checklist: 16 (the rename), 19 (`everyRightAnswer(to:)` and `sweptPlans` name their
callers), 20–22 (choice 13 has a `CHOICE:` comment in both sweeps), 24 and 28 (`TipSweepTests.swift` is outside the
list and named under *Needs the owner* 1). Every commit ends with the co-author line. One note for the merge: the unit
now has two `wiring: derived-fixes` commits (`2888b98` and `4671846`), not one. The card's *Wiring* section gives both
diffs.

**Ready to merge: no.** Nothing high or medium is open. Finding 6 is a break nothing catches, and the card doesn't
name it under *Not checked*. A smoke check, or a line under *Not checked*, would close it.

### Recheck 2

*At `c01e2f0`. `git status --short` was empty before the first break and after the last. Logs and scripts:
`$TMPDIR/sprint-derived-fixes/checker-r2/` (`scripts/breaks.py`, `breaks.log`, `scripts/many-probe.mjs`).*

**The gates, re-run by the checker.**

- SarfCore: 463 tests in 91 suites passed, 2 known issues.
- SarfQuiz: 701 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages).
- App (`ios/tools/agent-app-test.sh`, Awzan Agents): 559 tests in 84 suites passed, `** TEST SUCCEEDED **`, exit 0.
- JS smoke: 521 passed, 0 failed; v1-parity 112 passed.
- `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date.
- Parity snapshot (`ARCHITECTURE.md` §10, with `derivedNounMeaning` on each noun line): the base from `git archive
  8992601` against this branch, 76,616 lines each, zero diff.

The card's numbers match these.

**Each finding, final state.**

| # | finding | state | how it was checked |
|---|---|---|---|
| 1 | medium: the tip sweeps answer a one-pick مُشْتَقّ question with both right options | **fixed** | As in recheck 1. Fix round 2 didn't touch either sweep, and both still pass |
| 2 | low: no test of the JS throw for a choice with no `select` | **fixed** | As in recheck 1 |
| 3 | low: files and a skeleton value outside the brief | **answered** | The owner's call. *Needs the owner* 1 names all seven files, and 5 names `question-builders.md:391` and `:399` |
| 4 | low: `02-quiz.md:110` still said grading's "multi" is derived | **fixed** | As in recheck 1. *Needs the owner* 6 names `DECISIONS.md:165` (D-60) |
| 5 | low: `rightTypes`; `singleCorrect`'s *Used by* | **fixed** | As in recheck 1 |
| 6 | low: nothing tests the JS one-pick judge's count | **fixed** | `404a3db` adds the smoke check. N3 made again (`one: (given, expected) => given.every((v) => expected.includes(v))`): smoke fails "one pick for مُشْتَقّ: both participles at once grade wrong, and so does nothing picked". All nine dumps' `--check` pass with it, so the new check is what catches it |
| 7 | **new, low:** nothing tests the JS many-pick judge | **open** | N5 below. With `CHOICE_JUDGES.many` reduced to `given.every((v) => expected.includes(v))`, a many-pick choice grades one of two right options right, and nothing picked right too. Smoke, the corpus check and all nine dumps pass, because no JS builder declares a `'many'` choice today. Swift's `.many` case has its test (`oneOfTwoRightOptionsIsWrongWithTickBoxes`). A probe on a scratch copy (`scripts/many-probe.mjs`) checked the fix: مُشْتَقّ's question with `select: 'many'` grades `['ismFail']` and `[]` wrong and both participles right. With N5, the first two grade right. So one smoke check would close it, e.g. `!grade(q, ['ismFail']).correct && !grade(q, []).correct && grade(q, ['ismFail', 'ismMaful']).correct` on that question. A line under *Not checked* would also close it |

The S13 break from the first pass is still caught by nothing. *Not checked* names it, with the reason: no verb in
today's lexicon reaches that condition, and the code is s4-4's.

**New breaks, one part over from the fixed ones.** I made each one alone and put it back by writing the file's
original bytes, then checked that the status was clean. The JS breaks ran smoke and all nine dumps' `--check`. The
Swift break ran `GradingTests` and `GradingStopTests` (20 tests).

| # | break | caught by |
|---|---|---|
| N5 | the JS `CHOICE_JUDGES.many` loses its count: `given.every((v) => expected.includes(v))` | **nothing** (finding 7) |
| N6 | the JS `matches()` loses its length check, for each parse row and for many picks | `dump-tips.mjs --check`, which stops: `parse: {"form":[], …} graded right`. Smoke passes. The same break passes smoke at the base too (a probe on `git archive 8992601`), so that gap was already there before this unit |
| N7 | Swift's `checkPickCount` loses its blank stop (`precondition(!picked.isEmpty, …)`) | `GradingStopTests.aChoiceWithNothingPickedStops`, `aRowLeftOutStops`, `aRowPickedEmptyStops` |

**Gate 6, the fix round.** `ios/tools/unit-files.sh` lists the same 22 files in the unit's own commits as in recheck 1,
plus `docs/ARCHITECTURE.md` and `product-spec/screens/02-quiz.md` in the wiring commits. Fix round 2 changed four lines
of `smoke.mjs` (a two-line comment and one check) and the card. Checked against the checklist: 20 and 21 (the comment
says why the check exists, plainly, with no unit or decision), 25 (N3 now fails a test). Both of the round's commits end
with the co-author line. The card's *Proof* matches the code. Fix round 2 changed no Swift. Its claim that Swift's
`grade()` stops on two picks and on none before judging holds: recheck 1's N4 and this round's N7 each fail a stop test.

**Ready to merge: no.** Nothing high or medium is open. Finding 7 is a break nothing catches, and the card doesn't
name it under *Not checked*. One smoke check, or one line under *Not checked*, would close it. The unit has one fix
round left (D4). After it, any break still uncaught is named under *Not checked* and the unit merges.

### Recheck 3 (the last, D4)

*At `2bc99dd`. `git status --short` was empty before the first break and after the last. Logs and scripts:
`$TMPDIR/sprint-derived-fixes/checker-r3/` (`scripts/breaks.py`, `breaks.log`, `scripts/dup-probe.mjs`).*

**The gates, re-run by the checker.**

- SarfCore: 463 tests in 91 suites passed, 2 known issues.
- SarfQuiz: 701 tests in 107 suites passed, 8 known issues (the quiz cover's stop messages).
- App (`ios/tools/agent-app-test.sh`, Awzan Agents): 559 tests in 84 suites passed, `** TEST SUCCEEDED **`, exit 0.
- JS smoke: 522 passed, 0 failed; v1-parity 112 passed.
- `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date.
- Parity snapshot (`ARCHITECTURE.md` §10, with `derivedNounMeaning` on each noun line): the base from `git archive
  8992601` against this branch, 76,616 lines each, zero diff.

The card's numbers match these.

**Each finding, final state.**

| # | finding | state | how it was checked |
|---|---|---|---|
| 1 | medium: the tip sweeps answer a one-pick مُشْتَقّ question with both right options | **fixed** | As in recheck 1. Fix round 3 didn't touch either sweep, and both still pass |
| 2 | low: no test of the JS throw for a choice with no `select` | **fixed** | As in recheck 1 |
| 3 | low: files and a skeleton value outside the brief | **answered** | The owner's call. *Needs the owner* 1 names all seven files, and 5 names `question-builders.md:391` and `:399` |
| 4 | low: `02-quiz.md:110` still said grading's "multi" is derived | **fixed** | As in recheck 1. *Needs the owner* 6 names `DECISIONS.md:165` (D-60) |
| 5 | low: `rightTypes`; `singleCorrect`'s *Used by* | **fixed** | As in recheck 1 |
| 6 | low: nothing tests the JS one-pick judge's count | **fixed** | As in recheck 2 |
| 7 | low: nothing tests the JS many-pick judge | **fixed** | `0102300` adds the smoke check, on مُشْتَقّ's own question with `select: 'many'`. N5 made again: smoke fails "many picks for مُشْتَقّ: both participles grade right; one of them, nothing, or a set with the maṣdar grade wrong". All nine dumps' `--check` pass with it, so the new check is what catches it. The writer's R3b and R3c, made again, fail the same check |

**Breaks made again.** Every break an earlier pass found uncaught, and two of the writer's, to check the card.

| # | break | caught by |
|---|---|---|
| N5 | the JS `CHOICE_JUDGES.many` loses its count (finding 7) | smoke: "many picks for مُشْتَقّ: …" |
| N6 | the JS `matches()` loses its length check (recheck 2) | smoke: the same check, now; `dump-tips.mjs --check` stops, as before |
| R3b | the JS many judge checks the count only | smoke: the same check |
| R3c | the JS many judge takes every right option and anything besides | smoke: the same check |
| S13 | which form keeps a form that writes the same word (`return true`), whole SarfQuiz suite | **nothing**, as before. *Not checked* names it, with the reason: no verb in today's lexicon reaches that condition, and the code is s4-4's |
| JB3 | the JS sweep skips a right answer graded wrong instead of counting it | **nothing**, as the card's *Proof* says. It breaks one of smoke's own counters, not the unit's code, so no test is owed for it |

**New breaks, one part over from the fixed one.** Each made alone and put back by writing the file's original bytes,
with the status checked clean after each. JS breaks ran smoke and all nine dumps' `--check`. The Swift break ran the
whole SarfQuiz suite.

| # | break | caught by |
|---|---|---|
| N8 | the JS `judgeRow()`, `matches()`'s other caller, loses its count: `picked.every((v) => row.correct.includes(v))` | `dump-tips.mjs --check`, which stops: `parse: {"form":[],"tense":["mudari"],…,"doer":["3fd","2md","2fd"]} graded right`. Smoke passes, and passes at the base too (511, a probe on `git archive 8992601`), so that smoke gap was there before this unit. The dump check runs at every merge |
| N9 | Swift's `.many` right when the picks hold every right option, and anything besides: `correctKeys.isSubset(of: picked)` | `GradingTests.aChoiceIsRightByItsSelectionRule`, `aRightOptionWithAWrongOneIsWrong` |
| N10 | the JS `matches()` compares in order: `given.join() === expected.join()` | smoke: "many picks for مُشْتَقّ: …" only, since it picks `['ismMaful', 'ismFail']`, the reverse of `correct`. Every dump passes |

**Seen, not a finding.** The JS `matches()` grades a repeated pick as the whole right set: `['ismFail', 'ismFail']` on
a many-pick مُشْتَقّ question grades right (`scripts/dup-probe.mjs`). It did so at the base too. No screen can send it:
`quiz.js` keeps picks in a `Set`, and Swift's picks are a `Set`.

**Gate 6, the fix round.** `ios/tools/unit-files.sh` lists the same 22 files in the unit's own commits as in rechecks
1 and 2, plus `docs/ARCHITECTURE.md` and `product-spec/screens/02-quiz.md` in the wiring commits. Fix round 3 changed
eight lines of `smoke.mjs` (a three-line comment, the last with choice 14's `CHOICE:`, the tick-box question, and
one check) and the card. Checked
against the checklist: 20 and 21 (the comment says plainly why the check exists, with no unit or decision), 22 (choice
14 is on the card and named where it applies), 25 (N5 now fails a test). All three of the round's commits end with the
co-author line. Fix round 3 changed no Swift, and the card's claim that Swift's many case needs no new port holds: N9
fails `aChoiceIsRightByItsSelectionRule`, which grades every set of picks on `bothParticiples(by: .many)`.

**Ready to merge: yes.** Nothing high or medium is open, and every finding is fixed or answered. Two breaks are still
caught by nothing: S13, named under *Not checked* (s4-4's code; no verb reaches it), and JB3, a break to smoke's own
counter. What stays open is the owner's: *Needs the owner* 1–7, among them the seven files changed outside the brief,
the two skeleton lines, `DECISIONS.md:165`, `singleCorrect`'s *Used by*, and the parse twin, which doesn't replay the
JS's numbers yet (D39). Before this unit too, smoke alone misses a parse row's lost count (N8); `dump-tips.mjs --check`
catches it.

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

The second `wiring: derived-fixes` (fix round 1), `product-spec/screens/02-quiz.md`:

```diff
 🔒 **D-60** `select: 'one' | 'many'` is declared on the **axis** (for a parse card) or on the **kind** (for the other three types).
-Grading's "multi" stays *derived* — a different fact, and it keeps grading's single owner.
+Grading reads the same declared `select`, never the count of right options: one pick is right when it is any right
+option (مُشْتَقّ is both participles, so either answers *Which derivative is this?*), and many must match the right set.
```

## Leaves for later

- `FUTURE FIX, one replaying source` (`ReplayedRandomNumbers.swift`): `FromMeaningQuestionParityTests` keeps a private
  copy, `JSRandomNumbers`, and should use this one.
- `FUTURE FIX, one seeded random` (`dump-derived-questions.mjs`): the odd-number mulberry32 is copied from
  `dump-from-meaning-questions.mjs`. The dumps that replay `Math.random` should share one copy.
  `dump-produce-questions.mjs` already carries the same-named note for the dumps that seed it.
- The parse twin, if D39 is to hold for every twin (*Needs the owner* 4).
- If a twin should ever compare the order options are shown in, `singleCorrect` would shuffle from the end too.
