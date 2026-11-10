# parse-fixes · the parse card's two rulings: the mabnī sheet (D30) and either form right (D32)

*Branch `u/parse-fixes` · base `8992601` · kind: Fix (for s4-5, the parse builder, and s3-2, the Form row's rule) ·
merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **D32 needed `grade()`, which is outside my file list. I changed it, in its own commits.** `grade()` judged every
   parse row by an exact set match. A one-pick row takes one chip, so a Form row with I ✓ IV ✓ could never be
   answered right: I alone is wrong, IV alone is wrong, and both at once stops the app (D13). So "either right" can't
   be built in the row's rule alone.
   - **(a) built:** a one-pick row is right when its pick is any of its right chips. A many-pick row still needs its
     whole set, so تَنْصُرُ's doer row still wants هِيَ and أَنْتَ. Swift: `judge(_:picked:)` in `Grading.swift`, with
     `GradingTests.eitherRightChipAnswersAOnePickRow` (`25db552`). JS: `ROW_JUDGES` in `grading.js` (`2b0f8da`).
   - (b) make the Form row many-pick (tick boxes) wherever two forms collide. That goes against D32's "stays one-pick",
     and the row would then show tick boxes on some words only, which tells the student the answer.
   - (c) keep marking only the drawn form. That is D32's opposite.
   - **Recommend (a).** If you veto it, drop `25db552` and the grading half of `2b0f8da`. That half is all of
     `grading.js` (back to the base's), and smoke's two checks "either form alone grades the Form row right" and
     "both at once is no answer"; then drop smoke's "declares neither pick" check (`c75f953`) and `grading.js`'s
     comment hunks in `e0845e9`. The rule and the sheet still mark I and IV, but every Form answer on those words is
     then graded wrong, the tip sweeps' "right" answers on them included.
   - **A fourth file outside my list, needed by D32's rule itself:** the test helper `rightPicks(for:)` in
     `ParseRows.swift`, read by seven suites. It sent every right chip, so on يُكْتَبُ it sent I and IV to a one-pick
     row, and `grade()` stops on that (D13) whichever of (a)–(c) you pick. It now sends a one-pick row's first right
     chip, as a tap would. It stays under any of the three.
2. **At merge, `u/derived-fixes` changes the same three files** (`Grading.swift`, `grading.js`, `GradingTests.swift`).
   It makes the same rule for a one-pick *choice* (D33, مُشْتَقّ), and it leaves a `FUTURE FIX, a one-pick row with two
   right chips` above `judge()` and in the doc of `matches`. This unit is that fix. How I'd resolve it:
   - **Swift:** keep both switches, theirs in the choice case and mine in `judge()`. Both branches change the
     `CHOICE:` line in the choice case to the same words ("the set match is written out at its two uses, here and in
     judge()"). Drop their `FUTURE FIX`. The doc's table becomes
     `choice  one pick: it must be a right option; many: exactly the right options` and
     `parse row  the same rule, once per row; the card is right only if every row is`.
   - **JS:** their `CHOICE_JUDGES` and my `ROW_JUDGES` are the same table: `{ one: given.length === 1 &&
     expected.includes(given[0]), many: matches }`. Keep one, under one name (`PICK_JUDGES`), read by `grade()` for a
     choice and by `judgeRow()`, with one `CHOICE:` (theirs above the table, mine in its doc), and drop their
     `FUTURE FIX` from `matches`' doc. Both branches also reword the header's "an exact set match" (`grading.js:10`)
     and `matches`' doc. Merged, both read true as: header, *"kinds grade by a match on value keys, by the pick each
     question or parse row declares"*; `matches`, *"The rule for several picks, a choice's and a parse row's alike. One
     pick takes any one right option (PICK_JUDGES below)."* Smoke keeps both throw checks, which merge clean; theirs
     can use my `errorOf` if you want one way to catch.
   - **`tips.json`** also changes in `u/tip-fix`. Regenerate it with `node web-prototype/tools/dump-tips.mjs` after
     both are in. This unit changes the Form row and `dump-tips.mjs`; tip-fix changes `tips.js`.
   - **`smoke.mjs`:** all three units add checks in different blocks.
3. **One spec line now says less than the code does.** `product-spec/screens/02-quiz.md:123` reads "A row is
   all-or-nothing — an exact set match. Picking one of a pair is not picking the pair". That is still true of a
   many-pick row. A one-pick row now takes either right chip. A clause to add: *"A one-pick row with two right chips
   takes either: يُكْتَبُ is Form I and Form IV (owner, 2026-11-10)."* It is a shared doc, so I left it.
   **The builders' skeleton page says the same of D30.** `docs/max/skeletons/question-builders.md:291–293` still says
   `parseReadings` carries `FUTURE FIX, mabnī reading`, and that يَنْصُرْنَ from the manṣūb chart reads "will not
   help". Both are closed. A skeleton is fixed and the page is shared, so I left it. A sentence to put there instead:
   *"A mabnī present on a card asking its iʿrāb reads in every mood the row offers, the first leading: يَنْصُرْنَ from
   the manṣūb chart is 'they (f, 3+) help / will help' first (owner, 2026-11-10)."*
4. **For the merge, nothing to decide:** the smoke count is now **526** (511 at the base). `CLAUDE.md:32` and
   `docs/max/BRIEF.md:38` say 511. Both are shared docs, so I left them.

## What it is

Two rulings on the parse card, built JS first and then Swift, so the prototype stays the reference.

- **D30:** a mabnī muḍāriʿ on a card that asks its iʿrāb is read in every mood its mabnī chip names, the first of them
  leading. Its parse line says مَبْنِيّ, whichever chart it was drawn from.
- **D32:** the Form row marks right every form the card offers that writes the drawn cell the same way. Today that is
  only Form I's and IV's present passive. The row stays one-pick, and `grade()` takes either chip.

The sheet reads the other form too (D9). The explanation names the Form row among the rows whose spelling allows more
than one answer. The two `FUTURE FIX`es the brief names are closed.

## Picture

```
 parseQuestion(asking:about:in:using:)                                 parse.js parseQuestion(pool, axes)
 ├ rows ── ParseAxisRule.row(for:in:using:)                            PARSE_AXES[…].correctKeys(pool, drawn)
 │         form   ✓ = every form f the pool holds where                 [...pool.varies.forms].filter(f =>
 │                    conjugate(root, f, drawn shape, slot) == word        conjugate({...spec, formId: f}, slot) === word)
 │                    يُكْتَبُ in I + IV  →  I ✓ IV ✓          (D32)        يُنْصَرُ (نصر has no IV)  →  I ✓ IV
 │
 ├ readings ── parseReadings(of:rows:in:)                              readingSpec(spec, slot, word, rows) → verbMeaning
 │         iʿrāb row, mabnī ✓, a present (D30):
 │           moods   = every mood the row offers                        (the JS has one meaning: the leading one)
 │           leading = the first of them, in case order
 │           none offered → preconditionFailure                         none offered → throw
 │           يَنْصُرْنَ from the manṣūb chart → help / will help · will not help · did not help
 │         form row I ✓ IV ✓ → both forms read, the drawn one first
 │
 ├ explanation ── parseExplanation: a mood is named only for a present
 │           slot.mudariEndingClass  .murab → its mood · .mabni → مَبْنِيّ        explain(): MOOD_LABELS['mabni'] for 3fp, 2fp
 │
 └ grade(_:_:answeredAt:) ── judge(row, picked:)                       judgeRow(row, picked) ── ROW_JUDGES[row.select]
           .one   the one pick ∈ the right chips  (new)                  one: given.length === 1 && expected.includes(given[0])
           .many  picks == the right chips        (as before)            many: matches
```

## Builds on

- From s4-5: `parseQuestion(asking:about:in:using:)`, `parseReadings(of:rows:in:)`, `parseExplanation`, their tests,
  `dump-parse-questions.mjs` and `ParseQuestionParityTests`.
- From s3-2: `ParseAxisRule`, `ParseAxisRule.row(for:in:using:)`, `ParseAxisRuleRowTests`,
  `ParseAxisRuleRowPropertyTests`.
- From s2-2-2-3 and s2-d13: `grade(_:_:answeredAt:)`, `judge(_:picked:)`, `checkPickCount`, `GradingTests`,
  `rightPicks(for:)`.
- From s4-8: `dump-tips.mjs` and `TipSweepTests`.
- From prep-engines: `PronounSlot.mudariEndingClass`.
- From the Question and Answer skeleton: `AxisRow`, `SelectionRule`, `IrabState`.

## Files

| file | owns | used by |
|---|---|---|
| `web-prototype/js/quiz/builders/parse.js` (111 → 142) | `readingSpec()` (`:93`): the cell the sheet reads, which is the drawn one except for a mabnī muḍāriʿ on a card asking its iʿrāb. It throws on an iʿrāb row that offers no mood, as Swift stops. Three `CHOICE:`s (choices 1, 8, 3). `explain()`'s mood line (`:123`): مَبْنِيّ for 3fp and 2fp, with its `CHOICE:` (choice 2) | relevance.js |
| `web-prototype/js/quiz/parse-axes.js` (209 → 220) | the Form row's `correctKeys` (`:95`): every offered form that writes the cell alike, with its `CHOICE:` (choice 4) | relevance.js, parse.js |
| `web-prototype/js/quiz/grading.js` (134 → 158) | `ROW_JUDGES` (`:52`), with its `CHOICE:` (choice 5), and `judgeRow()` reading it: one pick is right when it is any right chip, many must match. The header and `matches`' doc, made true. **Outside my list**, *Needs the owner* 1 | `grade()` |
| `web-prototype/test/smoke.mjs` (2179 → 2286) | `errorOf` (`:325`), the message a call throws. D32: 8 checks after the voice-collapse block (`:679`), the throw on a row declaring neither pick among them. D30: 7 checks in the mabnī block (`:750`), with no iʿrāb row and on a row offering no mood among them. The tip sweep's `rightPicks` (`:2117`): a one-pick row takes its first right chip (`CHOICE`, choice 9) | `node test/smoke.mjs` |
| `web-prototype/tools/dump-tips.mjs` (270 → 274) | `submissionsOf()`: a one-pick row is answered right with its first right chip (`CHOICE`, choice 9) | `tips.json` |
| `web-prototype/tools/dump-parse-questions.mjs` (160 → 172) | a fourth plan, the present in Forms I and IV, with its `CHOICE:`. Forms are now set per plan | `parse-questions.json` |
| `SarfQuiz/Sources/SarfQuiz/Builders/ParseReadings.swift` (84 → 111) | the mabnī case of the mood row (`:54–74`), `leadingShape` (`:33`, `:91`), and four `CHOICE:`s (`:23`, `:27` choice 1, `:64` choice 3, `:66` choice 8). The precondition for an iʿrāb row that offers no mood (`:70`) | `parseQuestion(asking:about:in:using:)` |
| `SarfQuiz/Sources/SarfQuiz/Builders/ParseQuestion.swift` (99 → 105) | the parse line's mood (`:68–77`): `mudariEndingClass` `.mabni` names مَبْنِيّ, with its `CHOICE:` (choice 2) | the same |
| `SarfQuiz/Sources/SarfQuiz/Rules/ParseAxisRule+Row.swift` (96 → 106) | the Form row's right chips (`:32–43`), with its `CHOICE:` (choice 4), and the يُكْتَبُ example in the doc | the parse builder |
| `SarfQuiz/Sources/SarfQuiz/Rules/ParseAxisRule.swift` (66 → 67) | one line: why the Form row stays `.one` | relevance |
| `SarfQuiz/Sources/SarfQuiz/Grading/Grading.swift` (118 → 127) | `judge(_:picked:)`: `.one` takes any right chip, `.many` the exact set. The doc's table and paragraph. **Outside my list**, *Needs the owner* 1 | the quiz run |
| `SarfQuiz/Tests/SarfQuizTests/GradingTests.swift` (197 → 239) | `yuktabuCard()`, `eitherRightChipAnswersAOnePickRow`. **Outside my list**, with `Grading.swift` | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseReadingsTests.swift` (178 → 221) | the two FUTURE FIX pins turned into tests of the fix, three new mabnī tests, one exit test, and `bothFormsOfYuktabuAreRead` where a Form row was handed in | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseQuestionTests.swift` (239 → 270) | the mabnī line, with and without an iʿrāb row, and the يُكْتَبُ card | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseAxisRuleRowTests.swift` (307 → 345) | three Form row tests | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseQuestionPropertyTests.swift` (190 → 245) | a Forms I and IV plan, with its `CHOICE:` (choice 7); the leading reading of a mabnī present; `theFormRowsRightChipsAreTheFormsSpeltLikeTheWord`; every right Form chip and every mabnī mood read | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseAxisRuleRowPropertyTests.swift` (146 → 146) | one doc line: why its Form row has one right chip | gate 1 |
| `SarfQuiz/Tests/SarfQuizTests/ParseQuestionParityTests.swift` (194 → 202) | four plans; the form collapse; a mabnī present drawn from a chart that isn't marfūʿ | gate 3 |
| `SarfQuiz/Tests/SarfQuizTests/ParseRows.swift` (29 → 39) | `rightPicks(for:)`: a one-pick row's first right chip, with its `CHOICE:` (choice 9). **Outside my list**, *Needs the owner* 1 | the grading, tip and run tests |
| `parse-questions.json`, `tips.json`, one doc line of `SharedGrammar.swift` | in `wiring: parse-fixes` | the twins; `mudariEndingClass`'s `Used by:` |
| `docs/max/cards/parse-fixes.md` (new) | this card | you |

## Read these first

1. **The mood row's `.mabni` case in `parseReadings(of:rows:in:)`** (`ParseReadings.swift:54`). It is where D30
   happens. A past or a command keeps no mood. A present takes every mood the row offers and leads with the first.
2. **The `.form` case of `ParseAxisRule.row(for:in:using:)`** (`ParseAxisRule+Row.swift:32`) and the Form row's
   `correctKeys` in `parse-axes.js:95`. It is the same rule in both: ask the service for the cell in each offered form,
   and compare. A form the root isn't used in writes nothing, so it never counts.
3. **`judge(_:picked:)`** (`Grading.swift:106`) and `ROW_JUDGES` (`grading.js:52`). This is the change outside my list.
   The one-pick case can be `isSubset` because `checkPickCount` has already stopped on any count but one.
4. **`readingSpec()`** (`parse.js:93`). The JS sheet has one meaning, so D30 there is only the leading reading. The
   twin compares it with Swift's first reading.
5. **`ParseReadingsTests.aMabniPresentInTwoFormsReadsEveryFormInEveryMood`.** Both rulings on one word: يُكْتَبْنَ from
   the manṣūb chart, in Forms I and IV, gives six readings.

## For this kind of unit

- **Fix:** what the brief asked, and what was done.

| asked | done |
|---|---|
| D30: يَنْصُرْنَ from the manṣūb chart reads "they (f, 3+) help / will help" · "they (f, 3+) will not help" · "they (f, 3+) did not help" | yes, exactly: `ParseQuestionTests.aMabniPresentIsMabniOnItsLineAndReadsInEveryMood`, `ParseReadingsTests.aMabniPresentReadsInEveryMoodItsChipNames`. The JS reads the first of them (smoke) |
| D30: its line reads … · مَعْرُوف · مَبْنِيّ · هُنَّ | yes: `يَنْصُرْنَ — Form I · فِعْل مُضَارِع · مَعْرُوف · مَبْنِيّ · هُنَّ, from نَصَرَ يَنْصُرُ.` (the JS writes مَعْلُوم, mapped in the twin as before) |
| closes `FUTURE FIX, mabnī reading` and `FUTURE FIX, mabnī parse line` | both gone. The three tests that pinned them now pin the fix |
| nothing changes for the māḍī or the amr | `aMabniPastReadsAsItself`, the smoke māḍī check, and the twin's `amr only` plan, whose cards are unchanged |
| D32: Form I's and IV's present passive يُكْتَبُ graded either right, one-pick | yes: the rule marks both (drawn from I or IV), `grade()` takes either, and two picks still stop |
| only forms the card offers count | `onlyAFormTheCardOffersCounts`, and smoke: with I and II, يُكْتَبُ is Form I alone |
| as D9, the sheet lists the other form's reading | `bothFormsOfYuktabuAreRead`: "he is being written / will be written" · "he is being dictated to / will be dictated to", the drawn form first |
| a test that fails without each change; exit tests Mac only | yes, 7 breaks in Swift and 10 in the JS below, each caught. One exit test, under `#if os(macOS)`; the JS's twin of it is a smoke check, since a throw needs no exit |
| smoke.mjs, a check per ruling | 7 for D30, 8 for D32 |
| a fixture whose `--check` fails is regenerated by its own script | `parse-questions.json` and `tips.json`, both by their scripts, in `wiring:` |

**Where two forms spell a cell alike, in the whole lexicon.** I wrote a scratch script that walks every root, form,
chart and slot. Only one pair collides: Form I's and IV's present passive. That is 1,260 cells in 30 roots: sālim 8
(336 cells), muḍāʿaf 7 (294), mithāl wāw 6 (252), ajwaf wāw 3 (126), ajwaf yāʾ 2 (84), mahmūz 2 (84), nāqiṣ yāʾ 2 (84).

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · With one mood in the pool, the iʿrāb row is retired and no chip names the other moods. So a mabnī present keeps its drawn chart's reading: يَنْصُرْنَ in a naṣb-only quiz is "will not help" | read it in every mood anyway, or in rafʿ alone | no | `ParseReadings.swift:27` and `parse.js` `readingSpec()` (`CHOICE`) |
| 2 · The parse line says مَبْنِيّ for a mabnī present even on a card that doesn't ask its iʿrāb. On the first-open plan تَنْصُرْنَ now reads … · مَبْنِيّ · …, not مَرْفُوع (12 of that plan's 200 twin cards) | name the drawn chart's mood when no iʿrāb row is asked. D30's words don't make it depend on the row | no | `ParseQuestion.swift:70`, `parse.js` `explain()` (`CHOICE`) |
| 3 · A mabnī present leads with the first mood its row offers, in case order (rafʿ, naṣb, jazm). With only naṣb and jazm, naṣb leads | lead with the drawn chart's mood, then the others in order | no | `ParseReadings.swift:64`, `parse.js` `readingSpec()` (`CHOICE`) |
| 4 · A form counts only where the service writes the word. A root not used in a form writes nothing there, so يُنْصَرُ stays Form I alone (نصر has no Form IV) | count the pattern, so يُنْصَرُ would be Form IV too, a verb the lexicon doesn't have | no | `ParseAxisRule+Row.swift:37`, `parse-axes.js:92` (`CHOICE`) |
| 5 · The JS judges a parse row through a table keyed by the row's declared pick (`ROW_JUDGES`), and throws on a row that declares neither. It is the same shape as derived-fixes' `CHOICE_JUDGES`, so the merge makes one table | a ternary on `row.select` | no | `grading.js:47` (`CHOICE`) |
| 6 · The parse twin gets a fourth plan: the present in Forms I and IV, both voices, every mood. It comes last, so the first three plans draw the same words | change the forms of an existing plan. Then every card of that plan is drawn again | no | `dump-parse-questions.mjs` (`CHOICE`) |
| 7 · The property tests' I and IV plan draws sālim, muḍāʿaf and mithāl wāw verbs, the three types with the most collisions | sālim only | no | `ParseQuestionPropertyTests.swift:28` (`CHOICE`) |
| 8 · A mabnī present on an iʿrāb row that offers no mood stops the app, and the JS throws. The row is asked only of a pool with two moods, so this is a bug in the code | fall back to the drawn chart's mood | no | `ParseReadings.swift:66`, with an exit test; `parse.js` `readingSpec()`, with a smoke check (`CHOICE`) |
| 9 · The test helper `rightPicks(for:)`, the smoke tip sweep and `dump-tips.mjs` answer a one-pick row right with its first right chip, as the screen would | send every right chip, which `grade()` stops on for a one-pick row | no | `ParseRows.swift:31`, `smoke.mjs:2113`, `dump-tips.mjs:148` (`CHOICE`) |
| 10 · The two regenerated fixtures are in `wiring:`, because Appendix A lists them as shared generated files, though the brief lists them as mine | commit each with its dump script | no | `wiring: parse-fixes` |

## Proof

Logs and scratch scripts are in `$TMPDIR/sprint-parse-fixes/`. Every number below is from `e0845e9`, the last commit
of fix round 1 before this card, and was run again in that round.

- **SarfQuiz:** `swift test`: 703 tests in 106 suites passed, 8 known issues (the quiz cover's stop messages, as at
  the base). The base had 692, so 11 tests are new.
- **SarfCore:** `swift test`: 463 tests in 91 suites passed, 2 known issues, the same as the base. Only a doc line
  changed.
- **App:** `ios/tools/agent-app-test.sh` on Awzan Agents: 559 tests in 84 suites passed, `** TEST SUCCEEDED **`,
  exit 0, the same count as the base. The new tests are package tests, and the exit test is Mac only, so none of them
  runs here. Log: `app-test-round1.log`.
- **JS smoke:** 526 passed, 0 failed. The base had 511, run from a `git archive` of `8992601`. 523 before fix round
  1, which added three checks.
- **Corpus:** `node tools/export-content.mjs --check`: up to date (`sha256:893a17…`).
- **Every dump's `--check`:** up to date, for all nine: derived-nouns-as-if-in-form, derived-questions, draft-plans,
  from-meaning-questions, meanings, parse-questions, pool, produce-questions, tips.
- **Parity snapshot** (`ARCHITECTURE.md` §10, `snapshot-parity.mjs` in scratch, run on the base's archive and on the
  worktree): 76,616 lines each, sorted, `diff` prints nothing. No word, noun, citation or meaning moved.
- **Fix round 1**, a commit per idea. They come after `wiring:` and both cards, not before them, since a fix round
  adds commits and rewrites none:
  - `003a1e3`: the JS throws on a mabnī present on an iʿrāb row that offers no mood, as Swift stops, with a smoke
    check (finding 5).
  - `5888adf`: smoke checks that with no iʿrāb row a mabnī present keeps its drawn chart's reading (finding 4, J12).
  - `c75f953`: smoke checks that a parse row declaring neither pick throws in `grade()` (finding 3, J4).
  - `e0845e9`: comments only. A `CHOICE:` where choices 2, 3, 4, 5, 7, 8 and 9 apply (finding 2); `grading.js`'s
    header and `matches`' doc made true (finding 7); `readingSpec()`'s and `matches`' `Used by:` (finding 8); "one-pick
    row" in `dump-tips.mjs` (finding 10).
  - This card: `ParseRows.swift` named outside my list (finding 1); the skeleton page's line under *Needs the owner* 3
    (finding 9).
- **What the fixtures changed:**
  - `parse-questions.json`: the first three plans draw the same words and rows. *First open*: 12 explanations
    (مَرْفُوع → مَبْنِيّ on 3fp and 2fp). *Every tense, both voices, all moods*: 14 readings and 16 explanations.
    *Amr only*: nothing. *Forms I and IV, the present*: new, rows form · mood · voice · doer.
  - `tips.json`: the tip table is the same. 75 Form judgements are gone (they wanted I alone, IV among the wrong picks)
    and 124 are added (they want I and IV). 28 of the 751 sheets changed. A Form row of يُكْتَبُ picked as II now gets
    `form-ii-against-iv` as well (*Leaves for later*).
- **My own breaks, one at a time, each put back:**

  | break | caught by |
  |---|---|
  | Swift Form row marks only the drawn form | `aWordWrittenAlikeInTwoFormsIsBothForms`, `…NamesTheFormRow`, `bothFormsOfYuktabuAreRead`, `theFormRowsRightChips…`, `everyDrawnWordGetsTheJSsCard`, and 1 more |
  | `judge()` `.one` back to the exact set | `eitherRightChipAnswersAOnePickRow`, `noTipFollowsARightAnswer` |
  | the parse line names the drawn mood for a mabnī present | both `aMabniPresentIsMabniOnItsLine…`, `everyDrawnWordGetsTheJSsCard` |
  | `leadingShape` never set | five mabnī tests, `theReadingsStartWithTheDrawnCells…`, the twin |
  | the mabnī chip names only the drawn mood | three mabnī tests, `everyRightChipIsRead` |
  | the last offered mood leads | four mabnī tests, `theReadingsStart…`, the twin |
  | a mabnī past reads every mood | `aPastDualReadsAsBothDoers`, `everyRightChipIsRead` |
  | JS `correctKeys` back to `[drawn.spec.formId]` | 3 smoke checks; the parse and tips dumps' `--check` |
  | JS `ROW_JUDGES.one = matches` | 2 smoke checks; the tips dump's `--check` |
  | JS `ROW_JUDGES.one` ignores the pick count | smoke: "both at once is no answer" |
  | JS `readingSpec` off | smoke; the parse dump's `--check` |
  | JS `explain()` names the drawn mood | smoke; the parse dump's `--check` |
  | JS the last offered mood leads | smoke; the parse dump's `--check` |
  | `dump-tips.mjs` sends every right chip on a one-pick row | the tips dump's `--check` |
  | fix round 1: JS no throw on an iʿrāb row offering no mood | smoke "…on an iʿrāb row that offers no mood throws" |
  | fix round 1, J12: JS with no iʿrāb row a mabnī present leads in rafʿ | smoke "with no iʿrāb row a mabnī muḍāriʿ keeps its drawn chart's reading" |
  | fix round 1, J4: JS `ROW_JUDGES[row.select] ?? matches` | smoke "a parse row that declares neither pick throws…" |

**Not checked:**

- No screen shows a parse card yet, so there is no screenshot. The web preview was not started, as the brief says.
- I did not merge this branch with `u/derived-fixes` or `u/tip-fix` to test the combination (*Needs the owner* 2).
- The commits before `wiring:` don't each pass every test alone: the twin tests need the regenerated fixtures. I ran
  smoke on the D30-only JS (516 passed), and the parse, grading and tip tests on the D30-only Swift (116 passed),
  before committing those two. Fix round 1's commits each pass smoke alone (524, 525, 526, 526); the last, comments
  only, also passed SarfQuiz.

## Checker found

*Written by the checker, first pass at `13ac00d`.* `git status --short` was empty before the first break, empty after
each of the 25 breaks (the scripts check it), and empty before this card was edited. Nothing in the code was changed.

**Verdict:** ready to merge once the owner rules on *Needs the owner* 1. Both rulings are built as the brief asks, in
Swift and in the JS, and every gate holds at `13ac00d`. One finding is medium: four files outside the brief's list, three
of them on the card and needed for D32, and those three conflict with `u/derived-fixes` at merge. Two JS breaks fail no
test (findings 3 and 4). The rest are low.

### Findings

| # | sev | checklist | where | finding |
|---|---|---|---|---|
| 1 | medium | 28 | `Grading.swift`, `GradingTests.swift`, `grading.js`, `ParseRows.swift` | Outside the brief's list. The first three are on the card (*Needs the owner* 1) with three ways and a pick, and the reason holds: under the base's exact set match a one-pick row with I ✓ IV ✓ can't be answered right (one pick is wrong, two stop the app, D13). `ParseRows.swift` (the test helper `rightPicks(for:)`, read by seven suites) is outside too, and the Files table doesn't say so. `git merge-tree` with `u/derived-fixes` conflicts in exactly the three files *Needs the owner* 2 names; with `u/tip-fix`, only in `tips.json`. `smoke.mjs` merges clean with both. |
| 2 | low | 22 | `ParseQuestion.swift:68`, `ParseReadings.swift:54–73`, `parse.js` `explain()` and `readingSpec()` | Choices 2, 3 and 8 are domain choices with no `CHOICE:` comment where they apply: مَبْنِيّ on the line when no iʿrāb row is asked; the first offered mood leads (naṣb, with naṣb and jazm); the stop on a row that offers no mood. Choices 4, 5, 7 and 9 have none either, but they are closer to the rulings' own words or to the tests' shape. |
| 3 | low | 25 | `grading.js` `judgeRow()` | Break J4 fails nothing: drop the throw on a row that declares neither pick (`ROW_JUDGES[row.select] ?? matches`). Every row in `PARSE_AXES` declares one, so either a smoke check that a row with no `select` throws, or no throw. Swift has no twin of it: `SelectionRule` is an enum. |
| 4 | low | 25 | `parse.js` `readingSpec()` | Break J12 fails nothing: choice 1 undone in the JS, so with no iʿrāb row a mabnī present still leads in rafʿ. Smoke has no one-mood check, and no parse-dump plan draws a mabnī present from a chart that isn't marfūʿ with the iʿrāb row retired (*first open* is rafʿ only). Swift's `aMabniPresentWithNoIrabRowKeepsItsChartsReading` catches the same break (S13). So the reference could drift from Swift here and the twin wouldn't see it. A smoke check like Swift's test closes it. |
| 5 | low | 2 | `parse.js` `readingSpec()` | On an iʿrāb row that offered no mood, `offered[0]` is `undefined`, and `verbMeaning` reads that as rafʿ without a word ("they (f, 3+) help / will help", probed). Swift stops on the same case (choice 8). Unreachable, since the row is asked only of a pool with two moods, but the twins disagree on it. |
| 6 | low | BRIEF: one idea per commit | `2b0f8da` | The JS Form rule and the JS grading change are one commit; Swift has them apart (`94330a3`, `25db552`). So a veto of *Needs the owner* 1(a) drops a Swift commit but has to cut `2b0f8da` in half, as the card says. |
| 7 | low | — | `grading.js:9–11`, `:31–32` | Two comments are now untrue. The header says nine of ten kinds grade by "an exact set match". `matches`' doc says applying it to every many-pick row "is what keeps `parse` from being a third way to judge an answer", but a one-pick row is now judged by `ROW_JUDGES.one`. The merge's `PICK_JUDGES` (*Needs the owner* 2) is the place to reword both. |
| 8 | low | 19 | `parse.js` `readingSpec()` | No `Used by:` line. `ROW_JUDGES` has one. (`explain()` beside it has none either, at the base.) |
| 9 | low | 23 | `docs/max/skeletons/question-builders.md:291` | It still describes `FUTURE FIX, mabnī reading`, now closed. It is a shared doc, so not the writer's to change, but *Needs the owner* 3 names only the spec line. |
| 10 | low | 21 | `dump-tips.mjs:148` | "A one-row is answered right with one chip": the word is "one-pick row". |

Writer: finding 1, the four files stay changed, since D32 can't be built without them; *Needs the owner* 1 now names `ParseRows.swift` too, and the Files table marks it outside my list.

Writer: finding 6, `2b0f8da` stays whole, since a fix round adds commits and rewrites none; *Needs the owner* 1 now says, file by file, what its grading half is.

### Breaks

Twenty-five, made one at a time. For each Swift break the whole SarfQuiz suite ran (703 tests). For each JS break,
smoke ran, then the parse and tips dumps' `--check`. Each break was put back with `git checkout -- <file>`, and the
status checked empty. Scripts, break texts and logs: `brk-swift.sh`, `brk-js.sh`, `apply.py`, `breaks/`,
`swift-breaks.txt` in `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-parse-fixes/checker/`. "Undoes" marks a
break that takes the fix out of one of the places it was made.

| # | break | caught by |
|---|---|---|
| S1 | undoes D32's rule: the Form row marks only the drawn form (`isCorrect: form == spec.form`) | `aWordWrittenAlikeInTwoFormsIsBothForms`, `aWordWrittenAlikeInTwoFormsNamesTheFormRow`, `bothFormsOfYuktabuAreRead`, `aMabniPresentInTwoFormsReadsEveryFormInEveryMood`, `theFormRowsRightChipsAreTheFormsSpeltLikeTheWord`, `everyDrawnWordGetsTheJSsCard` |
| S2 | undoes D32's grading: `judge()` `.one` back to the exact set | `eitherRightChipAnswersAOnePickRow`, `noTipFollowsARightAnswer` |
| S3 | `judge()` `.many` takes any one right chip | `theDoerRowWantsEveryReading`, `eachParseRowIsRightForExactlyItsRightChips`, `aParseCardIsRightOnlyWhenEveryRowIs` |
| S4 | undoes D30's line: the parse line names the drawn chart's mood for a mabnī present | `aMabniPresentIsMabniOnItsLineAndReadsInEveryMood`, `aMabniPresentIsMabniOnItsLineWithNoIrabRow`, `everyDrawnWordGetsTheJSsCard` |
| S5 | undoes D30's reading: a mabnī present keeps its drawn chart's mood, as before the fix | `aMabniPresentReadsInEveryMoodItsChipNames`, `aMabniPresentLeadsInTheFirstMoodItsRowOffers`, `aMabniPresentIsMabniOnItsLineAndReadsInEveryMood`, `aMabniPresentInTwoFormsReadsEveryFormInEveryMood`, `everyRightChipIsRead`, `theReadingsStartWithTheDrawnCellsAndRepeatNone`, `everyDrawnWordGetsTheJSsCard` |
| S6 | `leadingShape` never set | the same, but `everyRightChipIsRead` |
| S7 | the last offered mood leads (`offered.last`) | the same six as S6 |
| S8 | the chip names every mood, not the row's (`Mood.allCases`) | `aMabniPresentLeadsInTheFirstMoodItsRowOffers`, `aMabniPresentOnARowOfferingNoMoodStops`, `everyReadingIsACellSpeltAsTheWord` |
| S9 | no stop on a row offering no mood: the drawn chart's mood instead | `aMabniPresentOnARowOfferingNoMoodStops` |
| S10 | the Form row many-pick, in `ParseAxisRule.all` | `eachRowsSelectionRule`, `theCardForTansuru`, `aWordWrittenAlikeInTwoFormsIsBothForms`, `aWordWrittenAlikeInTwoFormsNamesTheFormRow`, `everyDrawnWordGetsTheJSsCard` |
| S11 | a form counts where it writes any word (`!= nil`), not this one | `onlyAFormTheCardOffersCounts`, `aWordSpeltDifferentlyInTheOtherFormKeepsItsOwn`, `formAndTenseOfferThePoolsValuesAndTheWordsOwnIsRight`, `theCardForTansuru`, `everyRightChipIsRead`, `everyDrawnWordGetsTheJSsCard`, and 5 more |
| S12 | a mabnī past or command reads every mood | `aPastDualReadsAsBothDoers`, `everyRightChipIsRead` |
| S13 | choice 1 undone: with no iʿrāb row a mabnī present leads in rafʿ | `aMabniPresentWithNoIrabRowKeepsItsChartsReading` |
| J1 | undoes D32's rule: `correctKeys` back to `[drawn.spec.formId]` | 3 smoke checks (يُكْتَبُ is Form I and IV; whichever it was drawn from; either alone is right); the parse and tips dumps' `--check` |
| J2 | undoes D32's grading: `ROW_JUDGES.one = matches` | 2 smoke checks (either form alone; both at once is no answer); the tips dump's `--check` |
| J3 | `ROW_JUDGES.many` takes any one right chip | smoke "answering every row correctly grades the card correct"; the tips dump throws |
| J4 | the throw on an undeclared pick dropped (`?? matches`) | **nothing** (finding 3) |
| J5 | undoes D30's reading: the sheet reads the drawn chart (`readingSpec` skipped) | smoke "reads in the first mood its chip names"; the parse dump's `--check` |
| J6 | the last offered mood leads | the same |
| J7 | undoes D30's line: `explain()` names the drawn mood | smoke "its parse line says مَبْنِيّ"; the parse dump's `--check` |
| J8 | `readingSpec` drops `spec.tense !== 'mudari'` | nothing, and nothing can: `verbMeaning` reads no mood for a past or a command (نَصَرْنَ and اُنْصُرْنَ read the same with `mood: 'raf'`, probed). Not a missing test |
| J9 | `dump-tips.mjs` answers a one-pick row with its last right chip | nothing, and nothing can: either right chip grades right, and a right row draws no tip. Not a missing test |
| J10 | the Form axis `select: 'many'` | smoke "the Form row stays one-pick"; both dumps' `--check` |
| J11 | the parse dump without its Forms I and IV plan | the parse dump's `--check` |
| J12 | choice 1 undone: with no iʿrāb row a mabnī present leads in rafʿ | **nothing** (finding 4) |

### Gates, re-run by me at `13ac00d`

- **SarfQuiz:** 703 tests in 106 suites passed, 8 known issues (the quiz cover's stop messages). The base had 692. I
  count 11 new `@Test`s in the diff, the exit test among them, and it ran.
- **SarfCore:** 463 tests in 91 suites passed, 2 known issues.
- **App:** `ios/tools/agent-app-test.sh` on Awzan Agents, before the first break: 559 tests in 84 suites passed,
  `** TEST SUCCEEDED **`, exit 0. Log: `app-test-head.log` in the folder above.
- **JS smoke:** 523 passed, 0 failed. A `git archive` of `8992601` gives 511.
- **Corpus:** `export-content.mjs --check` is up to date (`sha256:893a17…`). **All nine dumps' `--check`:** up to date.
- **Parity snapshot:** my own copy of `ARCHITECTURE.md` §10's script, on the base's archive and the worktree: 76,616
  lines each, sorted, `diff` prints nothing.
- **Gate 3:** `ParseQuestionParityTests` passes on four plans. The new plan has 51 Form collapses in its 200 cards.
- **Gate 6:** `unit-files.sh` lists 20 files in the unit's own commits, and 3 in `wiring: parse-fixes`:
  `SharedGrammar.swift` (one doc line) and the two fixtures, all shared files in Appendix A. Against the brief, see
  finding 1.

### The card against the diff

- All 19 line counts in *Files* match `git show` at `8992601` and `13ac00d`.
- The fixture changes are as the card says. I compared the two `parse-questions.json`s plan by plan: *first open*, 12
  explanations; *every tense*, 14 readings and 16 explanations; *amr only*, nothing; and the new plan. No drawn word
  or row moved in the first three.
- The collision count holds. I counted again across the lexicon: 1,260 cells in 30 roots, all Form I's and IV's
  present passive (sālim 8, muḍāʿaf 7, mithāl wāw 6, ajwaf wāw 3, ajwaf yāʾ 2, mahmūz 2, nāqiṣ yāʾ 2).
- Smoke gained 7 + 5 = 12 checks: 511 to 523.
- The brief's two examples are in the tests word for word: يَنْصُرْنَ's three readings and its line
  `… · مَعْرُوف · مَبْنِيّ · هُنَّ`.
- *Needs the owner* 2 is right about the merge (finding 1). *Not checked* says the early commits don't pass alone, and
  I didn't run them.

### Against the spec and the JS

- `02-quiz.md:123` ("an exact set match") is now true only of a many-pick row, as *Needs the owner* 3 says. D-74 and the
  ⚠️ rule that the reading lists every valid reading hold: the sheet reads both forms and every mood.
- The Swift is the JS's rule line for line. The Form row: the offered forms filtered by "conjugates to this word". The
  line: مَبْنِيّ when the present's slot is mabnī. The leading reading: the first offered mood when the iʿrāb row is
  asked. The JS's one meaning is Swift's first reading, which is what the twin compares. The one-pick judge is the same,
  but for two picks, where the JS answers wrong and Swift stops (D13), as at the base.
- The JS was committed before the Swift for each ruling (`7460841` before `7783be4`, `2b0f8da` before `25db552`).

### Checklist items checked

1 and 2 (finding 5); 3 (the judgement stays in `grade()`); 4 (mabnī is read off the slot, `mudariEndingClass` and
`SEEGAH_TYPES`); 5 (the property plan stores `.mithalWaw`); 6 (no lexicon file in the diff; snapshot zero); 7; 10
(`ROW_JUDGES`); 11 (every Swift file under 400 lines; `smoke.mjs` long as at the base); 12; 14 (JS first); 16; 17 (no raw
value, `Codable` key or setting in the diff); 18; 19 (finding 8); 20 (no new Swift comment names a decision, a plan or
the JS; the tests name `parse.js` as a source, which 20 allows); 21 (finding 10); 22 (finding 2); 23 (both `FUTURE FIX`es
gone; `git grep` finds them only in older cards and the skeleton page, finding 9; none added); 24; 26; 27; 28 (finding
1); 29 (the exit test is under `#if os(macOS)`); 30 (both fixtures through their scripts); 31. Not applicable: 8, 9, 13,
15, 32.

### Round 1 recheck, at `951ac0a`

*Written by the checker after fix round 1.* The fix round is `003a1e3`, `5888adf`, `c75f953`, `e0845e9` and the card,
`951ac0a`. `e0845e9` changes comments only: no `+` or `-` line in it is code. `git status --short` was empty before the
first break, empty after each of the 12 below (the scripts check it), and empty before this section was written.
Nothing in the code was changed.

**Verdict:** ready to merge once the owner rules on *Needs the owner* 1, as before. Nothing high or medium is open:
finding 1 is answered, the owner's ruling being a decision rather than a defect. Findings 2–5, 7, 8 and 10 are fixed,
and 6 and 9 are answered. The two breaks nothing caught (J4, J12) now fail a smoke check. One new low finding (11) is a
gap at the base, on a line the unit did not touch.

#### Final state of each finding

| # | sev | state | note |
|---|---|---|---|
| 1 | medium | answered | *Needs the owner* 1 now names all four files, and the Files table marks `ParseRows.swift` outside the list. The reason holds. `git merge-tree` at `951ac0a` gives the same result: with `u/derived-fixes` (`9c94638`) it conflicts in `Grading.swift`, `GradingTests.swift` and `grading.js`; with `u/tip-fix` (`ec4d235`), only in `tips.json`. What stays open is the owner's ruling on (a). |
| 2 | low | fixed | A `CHOICE:` now sits where choices 2, 3, 4, 5, 7, 8 and 9 apply, in Swift and in the JS, at the lines the card's *where* column gives (`ParseReadings.swift:64`, `:66`; `ParseQuestion.swift:70`; `ParseAxisRule+Row.swift:37`; `parse-axes.js:92`; `grading.js:47`; `parse.js:97`, `:100`, `:120`; `ParseQuestionPropertyTests.swift:28`; `ParseRows.swift:31`; `smoke.mjs:2113`; `dump-tips.mjs:148`). |
| 3 | low | fixed | J4 re-made: smoke fails "a parse row that declares neither pick throws, rather than be judged one way or the other" (`c75f953`). |
| 4 | low | fixed | J12 re-made: smoke fails "with no iʿrāb row a mabnī muḍāriʿ keeps its drawn chart's reading" (`5888adf`). |
| 5 | low | fixed | `readingSpec()` now throws on an iʿrāb row that offers no mood, as Swift stops (`003a1e3`). Break F5, the throw dropped, fails smoke "a mabnī muḍāriʿ on an iʿrāb row that offers no mood throws". |
| 6 | low | answered | `2b0f8da` stays whole, since a fix round adds commits. *Needs the owner* 1 now says what its grading half is, file by file. That matches `git show 2b0f8da`: `grading.js` and smoke's two grading checks are the grading half. `parse-axes.js` and the other smoke checks are the rule, and the one-chip answer in `dump-tips.mjs` stays under any ruling (choice 9). |
| 7 | low | fixed | `grading.js`'s header now says the kinds grade "by a match on value keys (a parse card row by row, by the pick each row declares)". `matches`' doc says it is the rule for a choice and a many-pick row, and points to `ROW_JUDGES` for one pick. Both are true. |
| 8 | low | fixed | `readingSpec()` has `Used by: parseQuestion(), for the sheet's meaning.` |
| 9 | low | answered | *Needs the owner* 3 now names `question-builders.md:291` with a sentence to put there. It is a shared doc, so it stays for the owner. |
| 10 | low | fixed | `dump-tips.mjs:148` says "a one-pick row". |
| 11 | low | open, new | Break N1 below fails nothing: in `grade()`'s parse branch, a row left blank (`given[row.axis] ?? []`) judged as its right chips (`?? row.correct`). The same break passes all 511 smoke checks on the base's archive, so the gap is older than this unit, and the line is not in its diff. Swift stops on a blank row (D13) and has an exit test for it. A smoke check that a blank row grades wrong belongs with whoever next touches `grading.js`, such as the `PICK_JUDGES` merge (*Needs the owner* 2). It doesn't hold this unit. |

#### Breaks

The JS breaks ran smoke, then the parse and tips dumps' `--check`. The Swift breaks ran the whole SarfQuiz suite. Each
was put back with `git checkout -- <file>`, and the status was checked empty. Scripts, break texts and logs are in
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-parse-fixes/recheck1/`.

Re-made, the breaks the first pass found uncaught, and the one finding 5 asked for:

| # | break | caught by |
|---|---|---|
| J4 | `ROW_JUDGES[row.select] ?? matches`, the throw dropped | smoke "a parse row that declares neither pick throws, rather than be judged one way or the other" |
| J12 | choice 1 undone: with no iʿrāb row a mabnī present leads in rafʿ | smoke "with no iʿrāb row a mabnī muḍāriʿ keeps its drawn chart's reading" |
| F5 | `readingSpec()`'s throw on a row offering no mood dropped | smoke "a mabnī muḍāriʿ on an iʿrāb row that offers no mood throws" |
| J8 | `readingSpec()` drops `spec.tense !== 'mudari'` | nothing, and still nothing can: a past's or a command's iʿrāb row always offers moods, so the new throw isn't reached, and `verbMeaning` reads no mood for them. An equivalent change, not a missing test |
| J9 | `dump-tips.mjs` answers a one-pick row with its last right chip | nothing, and still nothing can: either right chip grades right and draws no tip. An equivalent change, not a missing test |

New, one part over from the fixed ones:

| # | break | caught by |
|---|---|---|
| N1 | next to J4, `judgeRow()`'s input: a blank parse row is judged as its right chips (`given[row.axis] ?? row.correct`) | **nothing**, at the base as well (finding 11) |
| N2 | next to J12, `readingSpec()`'s guard: the mabnī condition dropped, so every present on a card asking its iʿrāb reads in the first offered mood | smoke "a muʿrab muḍāriʿ still reads and names its own mood"; the parse dump's `--check` |
| N3 | next to choice 4's `CHOICE:`: the Form row's `correctKeys` counts every form the root has, not the card's (`Object.keys(drawn.spec.root.forms)`) | smoke "only the forms the card offers count: with I and II, يُكْتَبُ is Form I alone"; the parse dump's `--check` |
| N4 | next to choice 2's new `CHOICE:`, in Swift: the parse line names the drawn mood when no iʿrāb row is asked | `aMabniPresentIsMabniOnItsLineWithNoIrabRow`, `everyDrawnWordGetsTheJSsCard` |
| N5 | the same in the JS's `explain()` | the parse dump's `--check` (the *first open* plan's 12 مَبْنِيّ lines). No smoke check, but the dump's `--check` runs at every merge |
| N6 | next to choice 3's new `CHOICE:`: a mabnī present reads only the mood that leads (`moods.append(first)`) | `aMabniPresentReadsInEveryMoodItsChipNames`, `aMabniPresentLeadsInTheFirstMoodItsRowOffers`, `aMabniPresentIsMabniOnItsLineAndReadsInEveryMood`, `aMabniPresentInTwoFormsReadsEveryFormInEveryMood`, `everyRightChipIsRead` |
| N7 | next to the `.one` judge's `isSubset`: `checkPickCount` no longer stops two picks on a one-pick row, so I and IV together would pass as right | `twoPicksOnAOnePickRowStops`, `twoPicksOnAOnePickQuestionStops` |

#### Gates, re-run by me at `951ac0a`, before the first break

- **SarfQuiz:** 703 tests in 106 suites passed, 8 known issues.
- **SarfCore:** 463 tests in 91 suites passed, 2 known issues.
- **App:** `ios/tools/agent-app-test.sh` on Awzan Agents: 559 tests in 84 suites passed, `** TEST SUCCEEDED **`,
  exit 0.
- **JS smoke:** 526 passed, 0 failed. The base's archive gives 511. Archives of the fix round's commits give 524
  (`003a1e3`), 525 (`5888adf`), 526 (`c75f953`) and 526 (`e0845e9`), as the card says.
- **Corpus:** `export-content.mjs --check` is up to date (`sha256:893a17…`). **All nine dumps' `--check`:** up to date.
- **Parity snapshot:** the base's archive and the worktree, 76,616 lines each, sorted, `diff` prints nothing.
- **Gate 6:** `unit-files.sh` lists the same 20 files in the unit's own commits and 3 in `wiring: parse-fixes`. The fix
  round added no file. The line counts and line numbers in *Files* match the worktree.

## Wiring

`wiring: parse-fixes` changes three shared files.

```diff
--- a/ios/Packages/SarfCore/Sources/SarfCore/Grammar/SharedGrammar.swift
+++ b/ios/Packages/SarfCore/Sources/SarfCore/Grammar/SharedGrammar.swift
@@ -199,7 +199,7 @@ extension PronounSlot {
     /// Used by: the muḍāʿaf engine, to pick a present or command stem; the parse
-    /// card's iʿrāb row, in SarfQuiz, to tell a mabnī muḍāriʿ.
+    /// card's iʿrāb row and its sheet's parse line, in SarfQuiz, to tell a mabnī muḍāriʿ.
```

- `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/parse-questions.json`: +235 −28. Regenerate with
  `node web-prototype/tools/dump-parse-questions.mjs`.
- `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/tips.json`: +152 −103. Regenerate with
  `node web-prototype/tools/dump-tips.mjs`.
- Neither was edited by hand. Both scripts' `--check` say up to date.

## Leaves for later

- **Closed:** `FUTURE FIX, mabnī reading` (`ParseReadings.swift`) and `FUTURE FIX, mabnī parse line`
  (`ParseQuestion.swift`). At merge, this unit also closes derived-fixes' `FUTURE FIX, a one-pick row with two right
  chips`. No `FUTURE FIX` is added.
- **`AxisRow.correctKeys`' `Used by:`** says "grade() (the set a row must match)". For a one-pick row it is now the
  set the pick must come from. `AxisRow.swift` is skeleton-qa's and outside my list. A tidy-up can say so.
- **The II-against-IV tip on يُكْتَبُ.** A Form row of يُكْتَبُ picked as II now wants I and IV, so
  `form-ii-against-iv` fires next to `form-is-the-pattern-not-the-root`. Its point about the shadda helps here. Its
  "Form IV puts a hamza in front" can't be seen in a present passive. That is for a tip-wording pass, if you want one.
  No code changes.
- **Results' miss card** for a Form row of يُكْتَبُ will name both forms, as it names both doers of تَنْصُرُ. That is
  for the Results screen's unit to check when it draws one.
