# tip-fix · a part-right iʿrāb row gets a tip, in both twins

*Branch `u/tip-fix` · base `8992601` · kind: Fix (for S4.8's tips and S4.6–4.7's tip sweep) and Wording · merged at
`<commit>` (I fill this in at merge)*

## Needs the owner

1. **The two tips' words are yours to veto.** Each is under *Choices to veto* (rows 1 and 2) with an answer that
   gets it.
2. **D34's example already got a tip at the base.** يَكْتُبَا is manṣūb and majzūm. Picked manṣūb, majzūm and marfūʿ,
   it gets `lam-is-jussive-in-form-past-in-meaning` and `raf-keeps-the-nun`. Picked manṣūb alone, it gets
   `lam-is-jussive…` and `nasb-against-jazm-is-the-last-haraka`. Both twins do this. The answers with no tip were
   three other kinds. I measured them on the Swift sweep's 300 parse cards, with a scratch test I then deleted:

   | the iʿrāb row answered | no tip at the base | now |
   |---|---|---|
   | a word that is marfūʿ only, with manṣūb or majzūm picked too: يَنْصُرُ picked marfūʿ and manṣūb | 134 of 201 | 0 |
   | a mabnī word with manṣūb or majzūm picked too: نَصَرَ picked mabnī and majzūm (nūn al-niswa already had a tip) | 124 of 276 | 0 |
   | a word that is both marfūʿ and manṣūb, with manṣūb left out: يَنْسَى or يُرْمَى picked marfūʿ alone | 6 of 12 | 0 |
   | **every iʿrāb row with its right chips and a wrong one** | **258 of 805** | **0** |
   | **every iʿrāb row with one right chip left out** | **6 of 190** | **0** |

   s4-6-4-7's numbers stand, but its example word was the wrong one. D34's row could say "يَنْصُرُ picked marfūʿ and
   manṣūb" instead. `LEDGER.md` is yours, so I left it.
3. **For the merge, nothing to decide:** JS smoke now has **518** checks (511 at the base). `BRIEF.md` says 511 and
   `CLAUDE.md` 502. The table now has **34 tips** (32 at the base), and two docs still say 29:
   `product-spec/reference/questions.md:175` ("**29 tips** in the prototype") and `docs/ARCHITECTURE.md:134` ("all
   29 tips' `when` clauses"). All four are shared files, so I left them.

## What it is

On a many-pick iʿrāb row, the old tips fire on a state that was confused or missed. They had nothing to say when every
right state was picked and a wrong one sat beside them, or when a right one was left out and nothing wrong was picked.
Two rows now sit at the end of the mood tips, word for word the same in `tips.js` and `Tip+All.swift`:

- `one-ending-one-irab` fires when a wrong state is picked beside the right ones.
- `select-every-matching-irab` fires when a right state is left out.

The first needs a new trigger case, `everyRightPickedAndMore`. The second uses `severalRightFewerPicked`, the trigger
the doer row's `select-every-matching-pronoun` uses. `tips.json` is regenerated. Both sweeps now answer every many-pick
row part right, both ways, and every one of those answers gets a tip: `TipSweepTests` in Swift and the tip block in
`smoke.mjs`.

## Picture

```
 Answer ──Confusion.all(in:)──▶ .keys(category: .mood, picked, wanted)       one per wrong row
                                        │
                     Tip.fitting(_:in:): the mood rows of Tip.all, in order
                                        │
   lam-is-jussive-in-form-past-in-meaning   wanted(jazm)
   raf-keeps-the-nun                        pickedWrongly(raf)
   raf-is-the-default                       missed(raf)
   nasb-against-jazm-is-the-last-haraka     confused(nasb, jazm)
   mabni-takes-no-irab                      missed(mabni)
   nun-al-niswa-is-mabni                    wantedOnSlots(mabni, 3fp 2fp)
   mudari-is-murab                          pickedWrongly(mabni)
   one-ending-one-irab           ← new      everyRightPickedAndMore    every right key picked, and more
   select-every-matching-irab    ← new      severalRightFewerPicked    more than one right, fewer picked
                                        │
                     Tip.shown(for:): every row's tips in card order, the first two
```

The two new triggers never fire together: one needs more picks than right keys, the other fewer.

## Builds on

- From S4.8: `Tip`, `Tip.all`, `TipTrigger`, `Confusion`, `Tip.fitting(_:in:)`, `Tip.shown(for:)`, `TipParityTests`,
  and `dump-tips.mjs`.
- From S4.6–4.7: `TipSweepTests`, `QuestionStream.next(from:)`, `RunPools.walked(_:)` and `QuizRunSamples.nineThirty`.
- From S2.2–2.3: `grade(_:_:answeredAt:)` and `rightPicks(for:)`.

## Files

| file | owns | used by |
|---|---|---|
| `web-prototype/js/tips/tips.js` (295 → 317) | the two rows at the end of the mood section (`:187–208`), their comment and four `CHOICE:`s | `screens/quiz.js`, `dump-tips.mjs`, `smoke.mjs` |
| `web-prototype/test/smoke.mjs` (2179 → 2259) | `partRightJudgements` and its two counts in the tip sweep (`:2012–2016`, `:2046–2062`, `:2094–2099`, `:2122–2128`). A block on real cards (`:2131–2171`), from a nāqiṣ pool and a sālim pool that asks jazm: one check per new tip, and three that `one-ending-one-irab` needs every right state among the picks: a marfūʿ word picked manṣūb and mabnī, and a word both manṣūb and majzūm picked with one of the two, marfūʿ and mabnī, once with manṣūb and once with majzūm | `node test/smoke.mjs` |
| `SarfQuiz/Tips/TipTrigger.swift` (161 → 170) | `everyRightPickedAndMore` (`:48–52`, `CHOICE:`), its test (`:113–114`), and its place in the stop for a typed answer (`:141`) | `Tip.all`, `Tip.fitting(_:in:)` |
| `SarfQuiz/Tips/Tip+All.swift` (318 → 342) | the two rows (`:191–214`), with three `CHOICE:`s: their place, the first row's reach, the second row's trigger | `Tip.fitting(_:in:)` |
| `Tests/…/TipTriggerTests.swift` (221 → 246) | `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`, and `everyRightPickedAndMoreOnATypedWordStops` (Mac only) | `swift test` |
| `Tests/…/TipTests.swift` (179 → 255) | the new case in `everyTriggerReadsWhatItsCategoryIsAnsweredWith`. The *iʿrāb row answered part right* tests: `aRightStateWithAWrongOneBesideIt`, `mabniWithAStateBesideIt`, `aRightStateLeftOut`, `aWrongStateBesideAnotherWrongOne` (the smoke's manṣūb-and-mabnī check), `oneRightStateOfTwoWithWrongOnesBesideIt` (the smoke's two checks of one right state of two, marfūʿ and mabnī), `thePartRightTipsComeAfterTheOtherIrabTips`. The `irab(picked:wanted:)` helper | `swift test` |
| `Tests/…/TipSweepTests.swift` (128 → 209) | `answersWithAWrongChipBesideTheRightOnes(to:)` and `answersWithARightChipLeftOut(to:)`. Three tests: `aWrongChipBesideTheRightOnesGetsATip`, `aRightChipLeftOutGetsATip`, `thePartRightSweepsReachTheIrabRowsThatNeedTheirOwnTips`. The part-right answers also go in `theTipsAreTheSameAskedTwice` | `swift test` |
| `Tests/…/Fixtures/tips.json` | regenerated by `node tools/dump-tips.mjs`, in `wiring: tip-fix` | `TipParityTests` |

`dump-tips.mjs` is unchanged. It already answered each many-pick row with its right chips plus one wrong chip, and with
only its first right chip.

## Read these first

1. **The two new rows**: `Tip+All.swift:191–214` and `tips.js:187–208`. These are the words you may veto, and the
   `CHOICE:`s on where they sit, what the first covers and which trigger the second shares.
2. **`TipTrigger.everyRightPickedAndMore`** (`TipTrigger.swift:48–52`, `:113–114`). The only new logic:
   `wanted.allSatisfy(picked.contains) && picked.count > wanted.count`. The JS has the same test, written as
   `a.expected.every(…) && a.given.length > a.expected.length`. Three answers pin the every-right-key half in each
   twin. A marfūʿ word picked manṣūb and mabnī has none of its right states picked. يَكْتُبَا picked manṣūb, marfūʿ
   and mabnī has one of its two, and so has يَكْتُبَا picked majzūm, marfūʿ and mabnī, so a test that reads only one
   of the two is caught either way. They are the smoke's last three checks (`smoke.mjs:2161–2170`), and
   `aWrongStateBesideAnotherWrongOne` and `oneRightStateOfTwoWithWrongOnesBesideIt`, which answers يَكْتُبَا both
   ways. The trigger test has the two يَكْتُبَا answers, and a marfūʿ word picked manṣūb and majzūm.
3. **The two part-right sweeps**: `answersWithAWrongChipBesideTheRightOnes(to:)` and `answersWithARightChipLeftOut(to:)`
   (`TipSweepTests.swift:56–91`), and the smoke's `partRightJudgements` (`smoke.mjs:2046–2062`). They are the same two
   ways of answering, in each twin.
4. **`thePartRightTipsComeAfterTheOtherIrabTips`** (`TipTests.swift:174`). It pins what the new rows leave alone.

## For this kind of unit

- **Fix, as D34 asks:** a part-right iʿrāb row gets a tip, and the tip sweep takes part-right picks too, in Swift and
  the JS alike. Every new check fails without its change (the breaks are under *Proof*). The exit test stays Mac-only,
  as the others do.
- **Wording, each tip's trigger in one sentence:**
  - `one-ending-one-irab`: on the iʿrāb row, every right state was picked and another was picked beside them.
  - `select-every-matching-irab`: on the iʿrāb row, more than one state was right and fewer were picked.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · **The wrong-state-beside tip.** يَنْصُرُ picked marfūʿ and manṣūb, or نَصَرَ picked mabnī and majzūm, shows: *"An ending names ONE iʿrāb, unless the sign that tells two apart cannot show on it — as when the nūn drops in both naṣb and jazm. Pick only the states the ending can be. Mabnī means none of them, so it is always picked alone."* With the example يَكْتُبُ · لَنْ يَكْتُبَ · لَمْ يَكْتُبْ | your words | no | `Tip+All.swift:195`, `tips.js:192` |
| 2 · **The left-out tip.** يَنْسَى picked marfūʿ alone shows: *"This ending is the same in more than one iʿrāb, so every state it can be is right and each had to be selected. It happens where the sign that would tell them apart cannot show — a nūn dropped in naṣb and jazm alike, an alif that takes no fatḥa, or a doubled letter that cannot rest on a sukūn."* With the example يَنْسَى · لَنْ يَنْسَى. It is built like `voice-collapses-in-writing` and `select-every-matching-pronoun` | your words | no | `Tip+All.swift:206`, `tips.js:202` |
| 3 · Two rows. The first also covers a mabnī word with a state picked beside it, in its last sentence (`CHOICE:`) | a third row for mabnī with a state beside it, which needs one more trigger | no | `Tip+All.swift:193`, `tips.js:195` |
| 4 · The new rows come after the other mood tips (`CHOICE:`). Where one of those fires, it is shown first, so no sheet loses a tip or shows them in a new order. In `tips.json`, 44 wrong verdicts that showed one tip now show a second, 26 that showed none now show one, and the 97 that showed two still show the same two | first among the mood tips, so the part-right tip leads | no | `Tip+All.swift:192`, `tips.js:189` |
| 5 · The trigger is every right key picked plus another (`everyRightPickedAndMore`, `CHOICE:`). It fires only where the extra chip is the one mistake | a count, "more picked than right", which would also fire on يَنْصُرُ picked manṣūb and majzūm | no | `TipTrigger.swift:48`, `tips.js:193` |
| 6 · The left-out row reuses `severalRightFewerPicked`, the doer row's trigger (`CHOICE:`). So it also fires on one wrong state picked for a word with two, where it comes third and the sheet doesn't show it | a new trigger, "every pick right and one left out" | no | `Tip+All.swift:203`, `tips.js:203` |
| 7 · The Swift sweep's part-right answers have two functions and two tests of their own. A third test checks that the sweep reaches the three kinds the old tips missed. `everyWrongAnswer(to:)` stays the smoke's one-wrong-chip set | fold them into `everyWrongAnswer(to:)`, one test | no | `TipSweepTests.swift:56–91`, `:144–172` |
| 8 · smoke.mjs gets seven checks: the sweep counts each way apart (two checks), and five run on real cards, one per new tip and three for choice 5. The smoke's stream is not seeded, and it meets a word that is both marfūʿ and manṣūb in about one card in 300 | the two sweep checks only, which on some runs would never reach the left-out case | no | `smoke.mjs:2122–2171` |
| 9 · Choice 5 is pinned in the JS by three smoke checks, and in Swift by the same three answers in `TipTests`, and the trigger test has their shapes: a marfūʿ word picked **manṣūb and mabnī**, from the nāqiṣ pool, and يَكْتُبَا picked **manṣūb, marfūʿ and mabnī** and **majzūm, marfūʿ and mabnī**, from a second pool, sālim with jazm asked. Each of the two right states is left out once, so a test that reads only one of them is caught. The nāqiṣ pool's plan asks only rafʿ and naṣb, so its iʿrāb row has no majzūm chip, and it keeps meeting the words both marfūʿ and manṣūb that the left-out check waits for | `dump-tips.mjs` judgements of those shapes, which would compare the twins there too but regenerate `tips.json` again; or jazm added to the nāqiṣ pool, which thins those words | no | `smoke.mjs:2140–2143`, `:2161–2170`, `TipTests.swift:151`, `:161`, `TipTriggerTests.swift:106–108` |

## Proof

Logs and dumps are in `$TMPDIR/sprint-tip-fix/`. Every gate below was run twice before the checker, the second time
at `00088e8` (logs in `run2/`), again after fix round 1 at `e806327` (logs in `round1/`), after fix round 2 at
`a575bfe` (logs in `round2/`), and after fix round 3 at `ec4d235`, the tip of the code (logs in `round3/`). The numbers
below are round 3's. The first two runs gave 701 SarfQuiz tests and 515 smoke checks, round 1 gave 702 and 516, and
round 2 gave 703 and 517.

- **SarfCore:** `swift test --package-path …/SarfCore`: **463 tests in 91 suites** passed, 2 known issues.
- **SarfQuiz:** **703 tests in 106 suites** passed, 8 known issues, as at the base: seven in `QuizCoverStopTests`
  (the quiz cover's stop messages) and one in `FixtureTests`. That is 692 at the base plus 11 new tests (2 trigger,
  6 tip, 3 sweep). Round 3 added expectations to two of them, not tests. No `warning:` lines in the build.
- **App:** `agent-app-test.sh`: **559 tests in 84 suites** passed, `TEST SUCCEEDED`.
- **JS smoke:** **518 passed, 0 failed** (511 at the base, run from `git archive 8992601`, plus 7). Run six times
  at the tip, since its stream is not seeded: 518 passed every time. The jazm pool's two checks are not seeded
  either. Over 300 runs of its stream (a read-only probe in `round2/`), a word both manṣūb and majzūm came within 15
  draws every time, against its limit of 300, and its tips were the same list every time. Round 3's check draws a
  stream of its own from the same pool and waits for the same word, so the probe holds for it too.
- **`export-content.mjs --check`:** up to date. **Every `dump-*.mjs --check`** (as-if-in-form, derived-questions,
  draft-plans, from-meaning-questions, meanings, parse-questions, pool, produce-questions, tips): up to date.
- **Parity snapshot** (the `ARCHITECTURE.md` §10 recipe, script in the scratch folder): the base's `web-prototype`
  from `git archive 8992601` against the tip's, **76,616 lines** each, sorted, **zero diff**.
- **`tips.json`** (`node tools/dump-tips.mjs`): **34 tips** (32 + 2). The judgements (4,526) and sheets (751) are the
  same as before. I checked by script that only the `tips` arrays of judgement lines moved. 167 judgements changed
  their tips: 26 had none and now have one, 44 had one and now have two, and 97 had two or three and gained one
  after them, so no tip that was shown first or second moved. All 751 sheets are unchanged. 112 judgements still have no tip, and every one is a blank row, the case s4-6-4-7 ruled is not a
  submission.
- **The Swift measure** (scratch test, deleted, `git status` clean after): the table under *Needs the owner* 2. The
  doer row's part-right answers (742 with a wrong chip, 258 with one left out) and the voice row's (300) had a tip at
  the base and still do.
- **My breaks** (each put back; `git status` clean after). The second run made the Swift one without
  `one-ending-one-irab` again, with `--filter Tip`, and the same six tests failed. `theOlderIrabTipsComeFirst` below
  is the name round 1 changed to `thePartRightTipsComeAfterTheOtherIrabTips`:
  - JS, without `one-ending-one-irab`: 2 smoke checks fail (the wrong-chip sweep, 272 of 1,899 with no tip, and its
    card check).
  - JS, without `select-every-matching-irab`: 2 fail (the left-out sweep, 3 of 402, and its card check).
  - JS, without both: all 4 new checks fail (238 of 1,896, and 4 of 364).
  - Swift, without `one-ending-one-irab`: `aRightStateWithAWrongOneBesideIt`, `mabniWithAStateBesideIt`,
    `theOlderIrabTipsComeFirst`, `aWrongChipBesideTheRightOnesGetsATip`, `theTableIsTheJSTableRowForRow` and
    `everyWrongVerdictGetsTheJSTips`.
  - Swift, without `select-every-matching-irab`: `aRightStateLeftOut`, `theOlderIrabTipsComeFirst`,
    `aRightChipLeftOutGetsATip`, and the same two parity tests.
  - The trigger with `allSatisfy` dropped, with `>` as `>=`, or with the count dropped: each one fails
    `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`. The dump never picks more chips than are right while
    missing a right one, and a right answer never reaches a trigger.
  - **Fix round 1**, each put back, `git status` as before after each: JS, the trigger's `every` dropped (the
    checker's break 14): the smoke's new check fails, *"a marfūʿ word picked manṣūb and mabnī gets no tip for a wrong
    state beside the right one"*, 515 passed and 1 failed. Swift, `allSatisfy` dropped: `aWrongStateBesideAnotherWrongOne`
    now fails beside `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`.
  - **Fix round 2**, each put back, `git status` as before after each: JS, the trigger's `every` as `some` (the
    checker's break 20): the smoke's new check fails, *"a word both manṣūb and majzūm picked manṣūb, marfūʿ and mabnī
    gets no tip for a wrong state beside the right ones"*, 516 passed and 1 failed. Swift, `allSatisfy` as
    `contains(where:)` (break 26), with `--filter Tip`: `oneRightStateOfTwoWithWrongOnesBesideIt` fails beside
    `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`.
  - **Fix round 3**, each put back, `git status` as before after each: JS, the trigger reading only the last right
    state (the checker's break 27): the smoke's new check fails, *"a word both manṣūb and majzūm picked majzūm,
    marfūʿ and mabnī gets no tip for a wrong state beside the right ones"*, 517 passed and 1 failed. `dump-tips
    --check` still says up to date, as the finding said. Swift, only the last right key (break 28), with
    `--filter Tip`: `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` fails on its new `#expect`, and
    `oneRightStateOfTwoWithWrongOnesBesideIt` on its majzūm answer. JS, only the first right state (break 31): still
    caught by round 2's check, 517 passed and 1 failed.
  - The new rows with `tips.json` not yet regenerated: `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips`
    and `everyTipFiresAndIsSilentSomewhere` fail. So a stale fixture is caught.
- **Between commits:** at `24d27db` (the JS rows), `dump-tips.mjs --check` says STALE (run on `git archive 24d27db`).
  At `3c94729` and `bbe3aa7`, `TipParityTests` is red, as the break above with `tips.json` not regenerated shows. Both
  clear at `wiring: tip-fix`, as the brief orders.
- `unit-files.sh <worktree> 8992601`: the seven files above come from the unit's own commits, and `tips.json` from
  `wiring: tip-fix`. Fix rounds 1, 2 and 3 change only files already on that list, and no shared file, so they have
  no `wiring:` commit. Round 2's commit holds `smoke.mjs` and `TipTests.swift` only, and round 3's those two and
  `TipTriggerTests.swift`. `tips.json` is unchanged: since
  `wiring: tip-fix` the JS table changed only in its comments, and `dump-tips.mjs --check` says up to date.
- **Parity snapshot, rounds 1, 2 and 3:** base against `e806327`, base against `a575bfe`, and base against
  `ec4d235` (each from a fresh `git archive 8992601`), 76,616 lines each, zero diff.

**Not checked:** I did not run the full Swift suites at each commit in between, only at the last one. In round 1,
`41d887f` (the comments and the test's new name) was run from a `git archive` with `--filter Tip` only: 54 tests
passed, and smoke 515. The JS breaks of the first run were not made again, only break 14 in round 1, break 20 in
round 2, and breaks 27 and 31 in round 3. The Swift twin of break 31 (only the first right key) was not made: the
answers that catch the JS one are in `oneRightStateOfTwoWithWrongOnesBesideIt` and the trigger test. The exit test
runs only under `swift test` on the Mac, as the others do. No tip was looked at on screen: no screen changed, and the brief rules
out the web preview. The sweeps drive the smoke's four plans. The dump's two extra plans are compared between Swift and
JS, and every part-right pick the dump makes there gets a tip (its 112 tip-less lines are all blank rows). No other plan
was swept.

**Not checked, named by the checker on the last check (ledger D4).** Two gaps were found after fix round 3, so they
get no fix round. The code is right today. Only a regression would go unseen.

- **A right state left out, when it is the first of the two** (breaks 33 and 34, finding 7). Every left-out answer
  in the tests leaves out the last right state. So a left-out row that also asked for the last right state to be
  left out would pass every gate, in either twin. يَنْسَى picked manṣūb alone would then show only
  `raf-is-the-default`.
- **Mabnī picked beside a muʿrab word's right states** (breaks 35 and 36, finding 8). The dump puts only the first
  wrong chip beside the right ones, and none of its answers puts mabnī there. The sweeps check only that some tip follows, and
  `mudari-is-murab` always does. So `one-ending-one-irab` could stop firing on يَنْصُرُ picked marfūʿ and mabnī,
  and nothing would catch it.

*Checker found*, recheck 3, gives the two test lines in each twin that catch all four breaks. *(Closed by tidy-3: the
lines are in `TipTests.aRightStateLeftOut` and `aRightStateWithAWrongOneBesideIt`, and in `smoke.mjs`'s part-right
iʿrāb block.)*

## Checker found

*First pass, 2026-11-10, at `4c0260e`. Status before the first break: clean. After the last: clean. Each break was
put back with `git checkout -- <file>`, and the status was checked after each one. The checker changed no code.*

**Gates, re-run.** SarfQuiz: 701 tests in 106 suites passed, 8 known issues (seven in `QuizCoverStopTests`, one in
`FixtureTests`), no `warning:` lines. That is the base's 692 plus the 9 `@Test`s the diff adds. SarfCore: 463 in 91
suites passed, 2 known issues. App, `agent-app-test.sh` on the agents' simulator: 559 tests in 84 suites passed,
`** TEST SUCCEEDED **`. JS smoke: 515 passed, 0 failed, in four runs at the tip; 511 at the base, run from
`git archive 8992601`. `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date. Parity
snapshot (the `ARCHITECTURE.md` §10 recipe, my own script): base and tip have 76,616 lines each, sorted, and the
diff is zero. Logs and scripts are in `$TMPDIR/sprint-tip-fix/checker/`.

**Gate 6.** `unit-files.sh` lists eight files from the unit's own commits: the card, `Tip+All.swift`,
`TipTrigger.swift`, `TipSweepTests`, `TipTests`, `TipTriggerTests`, `tips.js` and `smoke.mjs`. It lists `tips.json`
from `wiring: tip-fix`. That is the brief's list. `dump-tips.mjs` did not need to change. The commits come in reading
order, JS first, each with its trailer. The two Swift rows are the JS rows: the same ids, category, place, sentence and
example. `everyRightPickedAndMore` is the JS's `a.expected.every(…) && a.given.length > a.expected.length`, and
`severalRightFewerPicked` is the left-out row's `a.expected.length > 1 && a.given.length < a.expected.length`. I
recounted the fixture change with a script. It has 34 tips (32 + 2), 4,526 judgements and 751 sheets. Only the `tips`
arrays of 167 judgements moved: 26 went from none to one, 44 from one to two, and 97 gained one after the tips they
had. Each gained one new id, at the end. No sheet changed. The 112 judgements with no tip are all blank rows. The diff
has 88 hunks. The card's line counts and line references hold. The second tip's reasons hold in the engine: يَنْسَى is
the same in rafʿ and naṣb, and يَمُدَّ is the same in naṣb and jazm. The smoke's nāqiṣ-pool check is not seeded. Over
300 runs of its stream, a word both marfūʿ and manṣūb came within 107 draws every time (18 on average), so its
300-draw limit doesn't make it flaky. `theOlderIrabTipsComeFirst` passes, so يَكْتُبَا did already get two tips each
way at the base, as *Needs the owner* 2 says.

**Checklist items checked:** 1–4, 7, 8, 10–12, 14, 16–30. Items 5 and 6 hold: the tests and the smoke use granular
types (`naqisYa`, `naqis_ya`), and no authored data is touched. Item 17 holds because nothing new is saved. `TipTrigger`
is not `Codable`, and the tip ids are pinned against `tips.json`. Items 9, 13, 15, 31 and 32 don't apply: there is no
grammar file, no view, no plan and no engine here. SarfQuiz imports no SwiftUI. The new exit test sits inside
`#if os(macOS)` with the others. Every new helper has a `Used by:` line.

**Breaks** (19). Each Swift break was applied alone, the whole SarfQuiz suite run, then put back. Each JS break was
applied alone, `smoke.mjs` and `dump-tips.mjs --check` run, then put back.

| # | break | caught by |
|---|---|---|
| 1 | Swift: the `one-ending-one-irab` row dropped | `aRightStateWithAWrongOneBesideIt`, `mabniWithAStateBesideIt`, `theOlderIrabTipsComeFirst`, `aWrongChipBesideTheRightOnesGetsATip`, `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips` |
| 2 | Swift: the `select-every-matching-irab` row dropped | `aRightStateLeftOut`, `aRightChipLeftOutGetsATip`, `theOlderIrabTipsComeFirst`, `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips` |
| 3 | Swift: the two new rows swapped | `theTableIsTheJSTableRowForRow` |
| 4 | Swift: the two new rows moved first among the mood tips | `theOlderIrabTipsComeFirst`, `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips` |
| 5 | Swift trigger: any right key picked, not every one (`contains(where:)` for `allSatisfy`) | `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` |
| 6 | Swift: the left-out row on `.severalRight` | `theOlderIrabTipsComeFirst`, `everyWrongVerdictGetsTheJSTips` |
| 7 | Swift: one word of `one-ending-one-irab`'s sentence changed | `theTableIsTheJSTableRowForRow` |
| 8 | Swift: `select-every-matching-irab`'s example set to `nil` | `theTableIsTheJSTableRowForRow` |
| 9 | Swift: `one-ending-one-irab` in the doer category | break 1's six tests, and `everyTipFiresAndIsSilentSomewhere` |
| 10 | Swift trigger: answers `false` on a typed word instead of stopping | `everyRightPickedAndMoreOnATypedWordStops` |
| 11 | Swift: `tips.json` put back to the base's, with the new rows in place | `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips`, `everyTipFiresAndIsSilentSomewhere` |
| 12 | JS: the `one-ending-one-irab` row dropped | smoke's wrong-chip sweep (240 of 1,861 with no tip) and its card check. `dump-tips --check` says regenerate |
| 13 | JS: the `select-every-matching-irab` row dropped | smoke's left-out sweep (7 of 401) and its card check. `dump-tips --check` says regenerate |
| 14 | JS: the wrong-state-beside trigger without its `every`, so more picks than right keys is enough | **nothing** (finding 1) |
| 15 | JS: that trigger's `>` as `>=` | nothing, and nothing can. With every right key picked and no more, the row is right, and `tipsFor` returns before any trigger is read. The change makes no difference, so no test is missing |
| 16 | JS: one word of `select-every-matching-irab`'s sentence changed | `dump-tips --check` says regenerate. Smoke passes |
| 17 | JS: `one-ending-one-irab` in the doer category | smoke's wrong-chip sweep (244 of 1,885) and its card check. `dump-tips --check` says regenerate |
| 18 | JS: the left-out row without `a.expected.length > 1` | `dump-tips --check` says regenerate, because the dump's blank rows now get the tip. Smoke passes |
| 19 | JS: the two new rows moved first among the mood tips | `dump-tips --check` says regenerate. Smoke passes |

Breaks 1, 2, 12 and 13 undo the fix's rows in each twin. Breaks 5 and 14 undo the new trigger's every-right-key test
in each twin.

**Findings** (first pass).

1. **Medium · in the JS, no check pins the new trigger's every-right-key test (break 14).** Take
   `a.expected.every((k) => picked(a, k))` out of `one-ending-one-irab`'s `when` (`tips.js:191`) and every gate stays
   green: smoke 515, `dump-tips --check` up to date. The tip then fires on any row with more picks than right keys,
   such as يَنْصُرُ picked manṣūb and majzūm, which choice 5 rules out. The Swift twin is pinned (break 5,
   `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`). The parity test can't see the JS drift, though, because the
   dump never answers a row with more chips than are right while one right chip is missing. The card says so under
   *Proof*, but only for the Swift breaks. The brief asks for a test that fails without each change. Two ways to fix
   it: a smoke check that a marfūʿ word picked manṣūb and majzūm doesn't get `one-ending-one-irab` (the `irabTips`
   helper already draws one), or a `dump-tips.mjs` judgement of that shape, so `everyWrongVerdictGetsTheJSTips`
   compares the twins there too. The second changes `tips.json` again, in the `wiring:` commit.
2. **Low · four comments lean on history (checklist 20).** The `CHOICE:` at `Tip+All.swift:192` and the comment at
   `tips.js:188–189` say the rows come last "so a miss an earlier row already answers keeps the tips it had".
   `TipTests.swift:149–150` says the sheet "shows the two it showed before", and the test is named
   `theOlderIrabTipsComeFirst`. `TipSweepTests.swift:165` says "the iʿrāb rows the older tips left bare". A reader
   who wasn't here has no "before", and can't tell which tips are the older ones. Each comment can say it about the
   table instead: these rows come after the other mood tips, so where one of those fires, it is shown first.
3. **Low · two choices have no `CHOICE:` comment (checklist 22).** Choice 6 is at `Tip+All.swift:204` with no
   comment: the left-out row reuses the doer row's `severalRightFewerPicked`, so it also fires, third, on a single
   wrong state picked for a word with two. Choice 3 (one row for a state beside the right ones, mabnī included, in its
   last sentence) has none at `:194`. The `CHOICE:` at `:192` is choice 4's, about where the rows sit. Also, the card
   names `tips.js:187` as where choice 4 is. The comment there gives the reason, but without the `CHOICE:` mark the
   Swift has.
4. **Low · the spec's tip count is out of date, and the card doesn't say so.** `product-spec/reference/questions.md:175`
   says "29 tips in the prototype". The base had 32, and there are now 34. The spec is a shared file, so the unit is
   right to leave it. But *Needs the owner* 3 lists the other out-of-date counts (`BRIEF.md`'s 511, `CLAUDE.md`'s 502),
   so it should name this one too.

Checked and fine: the two new triggers can never both fire, since one needs more picks than right keys and the other
fewer. *Leaves for later*'s note holds: نَصَرَ picked mabnī and marfūʿ shows `raf-keeps-the-nun` first and the new tip
second. `mabniWithAStateBesideIt` tries only naṣb and jazm beside mabnī. That leaves the order of those two tips to the
owner (choices 3 and 4), so it isn't a missing test.

**Not checked by me:** the breakdown in *Needs the owner* 2 (134 of 201, 124 of 276, 6 of 12) was not measured again.
Its totals at the base, 258 of 805 and 6 of 190, are the ones s4-6-4-7's checker measured, and the new zeros are what
the two sweep tests assert. I did not run the Swift tests at each commit in between.

### Recheck, round 1

*2026-11-10, at `424a241` (fix commits `41d887f` and `e806327`). Status before the first break: clean. After the
last: clean. Each break was put back with `git checkout -- <file>`, and the status was checked after each one. The
checker changed no code. Logs and probes are in `$TMPDIR/sprint-tip-fix/checker/round1/`.*

**Gates, re-run.** SarfQuiz: 702 tests in 106 suites passed, 8 known issues (seven in `QuizCoverStopTests`, and
`aMissingFixtureFailsTheTest`), no `warning:` lines. That is the base's 692 plus the 10 new `@Test`s. SarfCore: 463
in 91 suites passed, 2 known issues. App, `agent-app-test.sh` on the agents' simulator: 559 tests in 84 suites
passed, `** TEST SUCCEEDED **`. JS smoke: 516 passed, 0 failed, in four runs; 511 at the base, from a fresh
`git archive 8992601`. `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date. Parity
snapshot, base against tip: 76,616 lines each, sorted, zero diff. The fix round touched only files already on the
brief's list, and no shared file. Each of its two commits holds only those files and ends with the trailer.

**The findings, final state.**

| # | finding | state | how |
|---|---|---|---|
| 1 | Medium · no JS check pins the trigger's every-right-key test | **fixed** | `e806327` adds a smoke check: a marfūʿ word picked manṣūb and mabnī gets `raf-is-the-default,mudari-is-murab` and nothing more. I made break 14 again: smoke gives 515 passed, 1 failed, on that check. That pool's iʿrāb row has the chips rafʿ, naṣb and mabnī, so the answer is one the screen can make (choice 9). `aWrongStateBesideAnotherWrongOne` holds the same answer in Swift |
| 2 | Low · four comments lean on history | **fixed** | `41d887f`: each says it about the table now ("these two come after the other iʿrāb tips, so where one of those fires, it is shown first"). The test is now `thePartRightTipsComeAfterTheOtherIrabTips`. `TipSweepTests` says "the iʿrāb rows the part-right tips are for". No old name or "older"/"before" is left in the unit's lines |
| 3 | Low · two choices without a `CHOICE:` | **fixed** | Choice 3 at `Tip+All.swift:193` and `tips.js:195`. Choice 6 at `Tip+All.swift:203` and `tips.js:203`. Choice 4 has its mark at `tips.js:189`, and choice 5 now has one at `tips.js:193` too. The card's *where* column points at each |
| 4 | Low · the spec's tip count isn't named on the card | **fixed** | *Needs the owner* 3 names `questions.md:175` and also `ARCHITECTURE.md:134`, which says 29 too. Both lines say 29 |
| 5 | Low · in the JS, `some` for `every` in the trigger is caught by nothing (break 20, new) | **open** | below |

**Breaks re-made.** Break 14 (the trigger without its `every`) is now caught by the smoke check above. Break 15 (`>`
as `>=`) still changes nothing: smoke 516, `dump-tips --check` up to date. `tipsFor` returns `[]` for a right row
before it reads any `when`, and every right key picked with no more is a right row. So no test is missing. Breaks
1–13 and 16–19 were not made again. Since `4c0260e` the code they touch has changed only in comments, and every test
that caught them is still there (`theOlderIrabTipsComeFirst` under its new name).

**New breaks**, one part over from the fixed ones (7):

| # | break | caught by |
|---|---|---|
| 20 | JS: `one-ending-one-irab`'s `every` as `some`, so any right key picked is enough on a word with two | **nothing** (finding 5) |
| 21 | JS: the left-out row's `<` as `<=` | `dump-tips --check` says regenerate: its "last right chip swapped for a wrong one" answers have as many picks as right states. Smoke passes |
| 22 | JS: the left-out row only where every pick is right (choice 6's alternative), so it no longer fires on one wrong state | `dump-tips --check` says regenerate. Smoke passes |
| 23 | JS: `one-ending-one-irab` skips a mabnī word (choice 3 undone) | smoke's wrong-chip sweep (124 of 1,848 with no tip). `dump-tips --check` says regenerate |
| 24 | Swift: `everyRightPickedAndMore` skips a mabnī word | `mabniWithAStateBesideIt`, `aWrongChipBesideTheRightOnesGetsATip`, `everyWrongVerdictGetsTheJSTips` |
| 25 | Swift: `severalRightFewerPicked`, on the iʿrāb row only, fires only where every pick is right | `everyWrongVerdictGetsTheJSTips` |
| 26 | Swift: break 5 again, `contains(where:)` for `allSatisfy` (break 20's twin) | `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` |

**Finding 5 (new) · Low · in the JS, nothing tells `every` from `some` (break 20).** The new smoke check uses a word
with one right state. There `some` and `every` are the same test, so it can't tell them apart. They differ only on a
word with two right states, picked with one of them left out and two wrong ones beside it: يَكْتُبَا picked
manṣūb, marfūʿ and mabnī. Neither the smoke's sweeps nor the dump answer a row that way. The Swift twin is pinned
(break 26). The parity test can't see the JS drift, for the same reason as finding 1. It is low, not medium, because
no sheet would show the drift. I probed 2,964 such answers on the sweep's first plan and an all-muḍāriʿ plan
(`probe-some.mjs`, read-only, run from the scratch folder). The table gave at least two other tips for every one, so
the extra tip would come third or later, and a sheet shows the first two. Only `tipsFor`'s list would differ.
There are three ways to close it:

- a smoke check that يَكْتُبَا picked manṣūb, marfūʿ and mabnī gets no `one-ending-one-irab`. The sweep's first plan
  has all four chips.
- a `dump-tips.mjs` judgement of that shape (the first right chip and every wrong one), so the Swift is compared
  there too. This regenerates `tips.json` in a `wiring:` commit.
- or a line under *Not checked* that says why: no sheet shows the difference, and the Swift is pinned.

**Checklist items checked this round,** on the fix commits: 18–23 (the new comments and `CHOICE:`s; no history, no
decision ids), 24 and 25 (the new test sits in `TipTests`, and the new smoke check fails without its change), 26,
27 and 28 (no stray file in either commit, no shared file), and 29–31. The card's line counts, line references and numbers
match the tree.

**Not checked by me this round:** breaks 1–13 and 16–19 at this tip (reason above). The Swift tests at `41d887f` on
its own. No tip was looked at on screen, since no screen changed and the brief rules out the web preview.

### Recheck, round 2

*2026-11-10, at `1616980` (fix commit `a575bfe`). Status before the first break: clean. After the last: clean. Each
break was put back with `git checkout -- <file>`, and the status was checked after each one. The checker changed no
code. Logs and probes are in `$TMPDIR/sprint-tip-fix/checker/round2/`.*

**Gates, re-run.** SarfQuiz: 703 tests in 106 suites passed, 8 known issues (seven in `QuizCoverStopTests`, and
`aMissingFixtureFailsTheTest`), no `warning:` lines. That is round 1's 702 plus `oneRightStateOfTwoWithWrongOnesBesideIt`.
SarfCore: 463 in 91 suites passed, 2 known issues. App, `agent-app-test.sh` on the agents' simulator: 559 tests in 84
suites passed, `** TEST SUCCEEDED **`. JS smoke: 517 passed, 0 failed, in 57 runs at the tip (5 in the worktree, 52
from `git archive HEAD`). `export-content.mjs --check`: up to date. All nine `dump-*.mjs --check`: up to date. Parity
snapshot, a fresh `git archive 8992601` against the tip: 76,616 lines each, sorted, zero diff. `unit-files.sh` lists
the same eight files and `tips.json`. The fix commit holds `smoke.mjs` and `TipTests.swift` only, no shared file, and
ends with the trailer.

**The findings, final state.**

| # | finding | state | how |
|---|---|---|---|
| 1 | Medium · no JS check pins the trigger's every-right-key test | **fixed** | round 1 |
| 2 | Low · four comments lean on history | **fixed** | round 1 |
| 3 | Low · two choices without a `CHOICE:` | **fixed** | round 1 |
| 4 | Low · the spec's tip count isn't named on the card | **fixed** | round 1 |
| 5 | Low · in the JS, `some` for `every` in the trigger is caught by nothing (break 20) | **fixed** | `a575bfe` adds a smoke check on a second pool, sālim with jazm asked: a word both manṣūb and majzūm picked manṣūb, marfūʿ and mabnī gets the four other iʿrāb tips and not `one-ending-one-irab`. I made break 20 again: smoke gives 516 passed, 1 failed, on that check. That pool's iʿrāb row has all four chips, so the screen can make the answer. The check is not seeded. Over 300 runs of its stream, the word came within 16 draws every time (2.8 on average), against a limit of 300. A run that drew none would fail the check, not pass it. Break 26, the Swift twin, now also fails `oneRightStateOfTwoWithWrongOnesBesideIt` |
| 6 | Low · in both twins, a trigger that reads only the last right state is caught by nothing (breaks 27 and 28, new) | **open** | below |

**Breaks re-made.** Break 20 is caught now (finding 5). Break 26 fails `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`
and `oneRightStateOfTwoWithWrongOnesBesideIt`. Break 15 (`>` as `>=`) still changes nothing: smoke 517,
`dump-tips --check` up to date. A row with every right key picked and no more is right, and `tipsFor` returns `[]`
for it before it reads any `when`. So no test is missing. Breaks 1–14, 16–19 and 21–25 were not made again. Since
`b210bb5` only `smoke.mjs` and `TipTests.swift` have changed, and only by additions. Every test that caught those
breaks is still there.

**New breaks**, one part over from the fixed ones (5):

| # | break | caught by |
|---|---|---|
| 27 | JS: `one-ending-one-irab`'s `every` reads only the last right state, `picked(a, a.expected[a.expected.length - 1])` | **nothing** (finding 6). Smoke 517, `dump-tips --check` up to date |
| 28 | Swift: `everyRightPickedAndMore` reads only the last right key, `wanted.last.map(picked.contains) == true` (break 27's twin) | **nothing** (finding 6). 703 passed |
| 29 | JS: the left-out row (`tips.js:205` only) fires on any right state left out, not on fewer picks | smoke's new check (516 passed, 1 failed). `dump-tips --check` says regenerate |
| 30 | Swift: `severalRightFewerPicked`, on the iʿrāb row only, fires on any right key left out (break 29's twin) | `oneRightStateOfTwoWithWrongOnesBesideIt`, `everyWrongVerdictGetsTheJSTips` |
| 31 | JS: `one-ending-one-irab`'s `every` reads only the first right state, `picked(a, a.expected[0])` | smoke's new check (516 passed, 1 failed). `dump-tips --check` up to date |

**Finding 6 (new) · Low · in both twins, nothing tells "every right state" from "the last right state" (breaks 27
and 28).** Each test answer that leaves one of two right states out, with more picks than right states, leaves out
the second: majzūm of manṣūb and majzūm, in the smoke's new check, `oneRightStateOfTwoWithWrongOnesBesideIt` and
`everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`. There a trigger that reads only the last key gives the same
answer as `every`. They differ only where the second is picked and the first left out, with more picks than right
states: يَكْتُبَا picked majzūm, marfūʿ and mabnī. No test, sweep or dump answer has that shape, so the parity test
can't see it either. It is low for the same reason as finding 5: no sheet would show it. I probed 1,393 such answers
on the two plans of round 1's probe (`probe-last-only.mjs`, read-only). Each already gets at least three other tips,
so the extra tip would come fourth or later. Three ways to close it:

- the reversed answer, يَكْتُبَا picked majzūm, marfūʿ and mabnī, as one more smoke check on the jazm pool, and as
  one more `#expect` in `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` or a `TipTests` test.
- a `dump-tips.mjs` judgement of that shape, so `everyWrongVerdictGetsTheJSTips` compares the twins there. This
  regenerates `tips.json` in a `wiring:` commit.
- or a line under *Not checked* that gives this reason: no sheet shows the difference.

**Checklist items checked this round,** on `a575bfe`: 18–22 (the new comments are one plain line each, with no
history and no decision ids), 24 and 25 (the new test sits in `TipTests`, and the new smoke check fails without the
trigger's `every`), 26, 27 and 28 (two files staged by name, no shared file), and 29–31. The card's line counts
(`smoke.mjs` 2,256, `TipTests.swift` 251), line references (`smoke.mjs:2131–2168`, `:2140–2143`, `:2161–2167`,
`TipTests.swift:151`, `:160`, `:170`) and gate numbers match the tree. The card says the jazm pool's word came within
15 draws over 300 runs. In my 300 it came within 16. Both are far under the limit.

**Not checked by me this round:** breaks 1–14, 16–19 and 21–25 at this tip (reason above). At the base, one of 56
smoke runs gave 510 passed and 1 failed. I didn't keep that log, so I can't name the check. The other 55 gave 511, and
all 57 runs at the tip gave 517. No tip was looked at on screen, since no screen changed and the brief rules out the
web preview.

### Recheck 3, at `befaefd`: the last (ledger D4)

*2026-11-10, fix commit `ec4d235`. `git status --short` was empty before the first break and is empty after the
last. Each break was put back with `git checkout -- <file>`, and the status was checked after each one. One probe
test file was added for two runs and then deleted. The checker changed no code. Logs and probes are in
`$TMPDIR/sprint-tip-fix/checker/round3/`.*

**Gates, re-run.** SarfQuiz: 703 tests in 106 suites passed, 8 known issues (seven in `QuizCoverStopTests`, and
`aMissingFixtureFailsTheTest`), no `warning:` lines. That is round 2's 703: the round adds expectations, not tests.
SarfCore: 463 in 91 suites passed, 2 known issues. App, `agent-app-test.sh` on the agents' simulator: 559 tests in 84
suites passed, `** TEST SUCCEEDED **`. JS smoke: 518 passed, 0 failed, in six runs. `export-content.mjs --check`: up
to date. All nine `dump-*.mjs --check`: up to date. Parity snapshot, a fresh `git archive 8992601` against the tip:
76,616 lines each, sorted, zero diff. `unit-files.sh` lists the same eight files and `tips.json`. The fix commit
holds `smoke.mjs`, `TipTests.swift` and `TipTriggerTests.swift`, all on the brief's list. It touches no shared file
and ends with the trailer.

**The findings, final state.**

| # | finding | state | how |
|---|---|---|---|
| 1 | Medium · no JS check pins the trigger's every-right-key test | **fixed** | round 1 |
| 2 | Low · four comments lean on history | **fixed** | round 1 |
| 3 | Low · two choices without a `CHOICE:` | **fixed** | round 1 |
| 4 | Low · the spec's tip count isn't named on the card | **fixed** | round 1 |
| 5 | Low · in the JS, `some` for `every` in the trigger is caught by nothing | **fixed** | round 2 |
| 6 | Low · in both twins, a trigger that reads only the last right state is caught by nothing (breaks 27 and 28) | **fixed** | `ec4d235` adds the reversed answer, يَكْتُبَا picked majzūm, marfūʿ and mabnī, in each twin: one smoke check on the jazm pool, one `#expect` in `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`, and a second answer in `oneRightStateOfTwoWithWrongOnesBesideIt`. Breaks 27 and 28, re-made, are now caught (below) |
| 7 | Low · in both twins, a left-out row that fires only when the last right state is left out is caught by nothing (breaks 33 and 34, new) | **open, named under *Not checked*** | below |
| 8 | Low · in both twins, a wrong-state-beside row that skips mabnī picked beside a muʿrab word is caught by nothing (breaks 35 and 36, new) | **open, named under *Not checked*** | below |

**The breaks nothing caught before, re-made.**

| # | break | now |
|---|---|---|
| 27 | JS: `one-ending-one-irab` reads only the last right state, `picked(a, a.expected[a.expected.length - 1])` | caught: smoke 517 passed, 1 failed, on *"a word both manṣūb and majzūm picked majzūm, marfūʿ and mabnī gets no tip for a wrong state beside the right ones"*. `dump-tips --check` still says up to date |
| 28 | Swift: `everyRightPickedAndMore` reads only the last right key, `wanted.last.map(picked.contains) == true` | caught: `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` (`TipTriggerTests.swift:107`) and `oneRightStateOfTwoWithWrongOnesBesideIt` (`TipTests.swift:165`, the majzūm answer) |
| 31 | JS: only the first right state, `picked(a, a.expected[0])` | still caught: smoke 517 passed, 1 failed, on round 2's manṣūb check |

**New breaks**, one part over from the fixed ones (5):

| # | break | caught by |
|---|---|---|
| 32 | Swift: `everyRightPickedAndMore` reads only the first right key, `wanted.first.map(picked.contains) == true` (break 31's twin, which the card says was not made) | `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother` (`TipTriggerTests.swift:106`) and `oneRightStateOfTwoWithWrongOnesBesideIt` (the manṣūb answer) |
| 33 | JS: the left-out row (`tips.js:205` only) also needs the last right state left out: `&& !picked(a, a.expected[a.expected.length - 1])` | **nothing** (finding 7). Smoke 518 in five runs, `dump-tips --check` up to date |
| 34 | Swift: `severalRightFewerPicked`, on the iʿrāb row only, also needs the last right key left out (break 33's twin) | **nothing** (finding 7). 703 passed |
| 35 | JS: `one-ending-one-irab` skips mabnī picked beside a muʿrab word: `&& (wanted(a, 'mabni') \|\| !picked(a, 'mabni'))` | **nothing** (finding 8). Smoke 518 in two runs, `dump-tips --check` up to date |
| 36 | Swift: `everyRightPickedAndMore` skips the same answers (break 35's twin) | **nothing** (finding 8). 703 passed |

**Finding 7 (new) · Low · nothing tells "fewer picks" from "fewer picks, the last right state among those left
out" (breaks 33 and 34).** This is finding 6 again, on the other new row. Every left-out answer the tests give
leaves out the last right state: the smoke's يَنْسَى picked marfūʿ alone, `aRightStateLeftOut`, the manṣūb answer
in `thePartRightTipsComeAfterTheOtherIrabTips`, and the dump's "only its first right chip". Both sweeps check only
that some tip follows. Unlike finding 6, a sheet would show this drift. With only the iʿrāb row wrong, يَنْسَى
picked manṣūb alone shows `raf-is-the-default` and `select-every-matching-irab`. Under the break it shows only the
first. A read-only probe (`probe-left-out-first.mjs`, on round 1's two plans) found 1,379 answers that leave out
the first right state and pick the last. The break takes a shown tip from 136 of them, the words both marfūʿ and
manṣūb. On the other 1,243 the tip is third, behind `lam-is-jussive…` and `nasb-against-jazm…`. I count it low
because every part of the row's real test is pinned (breaks 18, 21, 22, 29 and 30 are caught), the break adds a
condition the row never had, and every such answer still gets a tip, so D34 holds.

**Finding 8 (new) · Low · nothing pins the wrong-state-beside tip on mabnī picked beside a muʿrab word (breaks 35
and 36).** The tip's last sentence is for this answer: *"Mabnī means none of them, so it is always picked alone."*
But the dump puts only the first wrong chip beside the right ones, such as manṣūb for a marfūʿ word. None of its 394
iʿrāb judgements has mabnī beside a muʿrab word's right states. Both sweeps put mabnī there, but they check only that some tip follows, and `mudari-is-murab` always
does. A sheet would show this drift too. يَنْصُرُ picked marfūʿ and mabnī shows `mudari-is-murab` and
`one-ending-one-irab`, and under the break only the first. The probe (`probe-mabni-beside.mjs`) found 3,031 such
answers, and the break takes a shown tip from 1,354 of them. I count it low because the tip that stays,
`mudari-is-murab`, already says the word is inflected and a state must be picked. That is the same correction.

**The lines that catch all four** (a probe, run and then deleted). In Swift, in `TipTests`:

```swift
#expect(Tip.fitting(Self.irab(picked: [.nasb], wanted: [.raf, .nasb]), in: card).map(\.id)
    == ["raf-is-the-default", "select-every-matching-irab"])
#expect(Tip.fitting(Self.irab(picked: [.raf, .mabni], wanted: [.raf]), in: card).map(\.id)
    == ["mudari-is-murab", "one-ending-one-irab"])
```

The first fails under break 34, the second under break 36, and both pass on the tip. In the JS, the smoke's
`irabTips` gives the same lists on the nāqiṣ pool: `irabTips(naqisPool, ['raf', 'nasb'], ['nasb'])` is
`raf-is-the-default,select-every-matching-irab`, and `irabTips(naqisPool, ['raf'], ['raf', 'mabni'])` is
`mudari-is-murab,one-ending-one-irab`. Under break 33 the probe gives the first as `raf-is-the-default`, and under
break 35 the second as `mudari-is-murab`. Ledger D4 gives these no fourth round, so I named both under *Not
checked*.

**Checklist items checked this round,** on `ec4d235`: 18–22 (the new doc comments and the smoke's comment are one
plain line or two, with no history and no decision ids), 24 and 25 (the new expectations sit in `TipTests` and
`TipTriggerTests`, and each fails without the trigger's `every`, as breaks 27, 28 and 32 show), 26, 27 and 28 (three
files staged by name, all on the list, no shared file), and 29–31. The card's line counts (`smoke.mjs` 2,259,
`TipTests.swift` 255, `TipTriggerTests.swift` 246), line references (`smoke.mjs:2131–2171`, `:2161–2170`,
`TipTests.swift:151`, `:161`, `TipTriggerTests.swift:106–108`) and gate numbers match the tree.

**Not checked by me this round:** breaks 1–26, 29 and 30 at this tip. Since `5829625` only three test files have
changed, and every test that caught those breaks is still there. Break 15 (`>` as `>=`) changed nothing in rounds 1
and 2, and the trigger is the same. No tip was looked at on screen, since no
screen changed and the brief rules out the web preview.

**Where it stands.** This was the last check. Findings 1–6 are fixed. Findings 7 and 8 are open, both low, and named
under *Not checked*. Nothing high or medium is open. Every break is caught, changes nothing (break 15), or is named
under *Not checked* (breaks 33–36).

## Wiring

`wiring: tip-fix` (`00088e8`): one generated file, `tips.json`, from `node tools/dump-tips.mjs`. The diff has 88 hunks:
two added lines and 167 changed ones. These are the two table rows and one changed judgement of each kind. Every other changed line
differs only in its `tips` array (`git show 00088e8`):

```diff
@@ -22,0 +23,2 @@
+    {"id":"one-ending-one-irab","category":"mood","en":"An ending names ONE iʿrāb, unless the sign that tells two apart cannot show on it — as when the nūn drops in both naṣb and jazm. Pick only the states the ending can be. Mabnī means none of them, so it is always picked alone.","ar":"يَكْتُبُ · لَنْ يَكْتُبَ · لَمْ يَكْتُبْ"},
+    {"id":"select-every-matching-irab","category":"mood","en":"This ending is the same in more than one iʿrāb, so every state it can be is right and each had to be selected. It happens where the sign that would tell them apart cannot show — a nūn dropped in naṣb and jazm alike, an alif that takes no fatḥa, or a doubled letter that cannot rest on a sukūn.","ar":"يَنْسَى · لَنْ يَنْسَى"},
@@ -49 +51 @@
-    {"category":"mood","word":{"rootKey":"خوف","form":"II","tense":"mudari","voice":"majhul","mood":"raf","slot":"2fd","derivedNounType":null},"picked":["raf","nasb"],"wanted":["raf"],"tips":[]},
+    {"category":"mood","word":{"rootKey":"خوف","form":"II","tense":"mudari","voice":"majhul","mood":"raf","slot":"2fd","derivedNounType":null},"picked":["raf","nasb"],"wanted":["raf"],"tips":["one-ending-one-irab"]},
…
-    {"category":"mood","word":{"rootKey":"نسي","form":"I","tense":"mudari","voice":"malum","mood":"nasb","slot":"1s","derivedNounType":null},"picked":["raf"],"wanted":["raf","nasb"],"tips":[]},
+    {"category":"mood","word":{"rootKey":"نسي","form":"I","tense":"mudari","voice":"malum","mood":"nasb","slot":"1s","derivedNounType":null},"picked":["raf"],"wanted":["raf","nasb"],"tips":["select-every-matching-irab"]},
```

## Leaves for later

- **No `FUTURE FIX` added.**
- **One thing I noticed and left, for you to judge:** a mabnī word picked mabnī and marfūʿ already got
  `raf-keeps-the-nun` at the base ("Rafʿ keeps the nūn…"), which is beside the point for نَصَرَ. It still shows first,
  and the new tip second (choice 4). To have the mabnī sentence lead there, move the new row up, or give mabnī its own
  row (choice 3).
- s4-6-4-7's *Needs the owner* 2 is now answered by D34 and this unit. Its `CHOICE` in `TipSweepTests` has been
  rewritten to say the part-right picks are swept.
