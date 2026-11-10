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
3. **For the merge, nothing to decide:** JS smoke now has **515** checks (511 at the base). `BRIEF.md` says 511 and
   `CLAUDE.md` 502. Both are shared files, so I left them.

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
| `web-prototype/js/tips/tips.js` (295 → 310) | the two rows at the end of the mood section (`:187–201`) and their one comment | `screens/quiz.js`, `dump-tips.mjs`, `smoke.mjs` |
| `web-prototype/test/smoke.mjs` (2179 → 2244) | `partRightJudgements` and its two counts in the tip sweep (`:2012–2016`, `:2046–2062`, `:2094–2099`, `:2122–2128`). A block with one check per new tip, on a real card from a nāqiṣ pool (`:2131–2156`) | `node test/smoke.mjs` |
| `SarfQuiz/Tips/TipTrigger.swift` (161 → 170) | `everyRightPickedAndMore` (`:48–52`, `CHOICE:`), its test (`:113–114`), and its place in the stop for a typed answer (`:141`) | `Tip.all`, `Tip.fitting(_:in:)` |
| `SarfQuiz/Tips/Tip+All.swift` (318 → 339) | the two rows (`:191–211`), with the `CHOICE:` on their place | `Tip.fitting(_:in:)` |
| `Tests/…/TipTriggerTests.swift` (221 → 244) | `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`, and `everyRightPickedAndMoreOnATypedWordStops` (Mac only) | `swift test` |
| `Tests/…/TipTests.swift` (179 → 232) | the new case in `everyTriggerReadsWhatItsCategoryIsAnsweredWith`. The *iʿrāb row answered part right* tests: `aRightStateWithAWrongOneBesideIt`, `mabniWithAStateBesideIt`, `aRightStateLeftOut`, `theOlderIrabTipsComeFirst`. The `irab(picked:wanted:)` helper | `swift test` |
| `Tests/…/TipSweepTests.swift` (128 → 209) | `answersWithAWrongChipBesideTheRightOnes(to:)` and `answersWithARightChipLeftOut(to:)`. Three tests: `aWrongChipBesideTheRightOnesGetsATip`, `aRightChipLeftOutGetsATip`, `thePartRightSweepsReachTheIrabRowsThatNeedTheirOwnTips`. The part-right answers also go in `theTipsAreTheSameAskedTwice` | `swift test` |
| `Tests/…/Fixtures/tips.json` | regenerated by `node tools/dump-tips.mjs`, in `wiring: tip-fix` | `TipParityTests` |

`dump-tips.mjs` is unchanged. It already answered each many-pick row with its right chips plus one wrong chip, and with
only its first right chip.

## Read these first

1. **The two new rows**: `Tip+All.swift:191–211` and `tips.js:187–201`. These are the words you may veto, and the
   `CHOICE:` on where they sit.
2. **`TipTrigger.everyRightPickedAndMore`** (`TipTrigger.swift:48–52`, `:113–114`). The only new logic:
   `wanted.allSatisfy(picked.contains) && picked.count > wanted.count`. The JS has the same test, written as
   `a.expected.every(…) && a.given.length > a.expected.length`.
3. **The two part-right sweeps**: `answersWithAWrongChipBesideTheRightOnes(to:)` and `answersWithARightChipLeftOut(to:)`
   (`TipSweepTests.swift:56–91`), and the smoke's `partRightJudgements` (`smoke.mjs:2046–2062`). They are the same two
   ways of answering, in each twin.
4. **`theOlderIrabTipsComeFirst`** (`TipTests.swift:151`). It pins what the new rows leave alone.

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
| 1 · **The wrong-state-beside tip.** يَنْصُرُ picked marfūʿ and manṣūb, or نَصَرَ picked mabnī and majzūm, shows: *"An ending names ONE iʿrāb, unless the sign that tells two apart cannot show on it — as when the nūn drops in both naṣb and jazm. Pick only the states the ending can be. Mabnī means none of them, so it is always picked alone."* With the example يَكْتُبُ · لَنْ يَكْتُبَ · لَمْ يَكْتُبْ | your words | no | `Tip+All.swift:194`, `tips.js:191` |
| 2 · **The left-out tip.** يَنْسَى picked marfūʿ alone shows: *"This ending is the same in more than one iʿrāb, so every state it can be is right and each had to be selected. It happens where the sign that would tell them apart cannot show — a nūn dropped in naṣb and jazm alike, an alif that takes no fatḥa, or a doubled letter that cannot rest on a sukūn."* With the example يَنْسَى · لَنْ يَنْسَى. It is built like `voice-collapses-in-writing` and `select-every-matching-pronoun` | your words | no | `Tip+All.swift:203`, `tips.js:197` |
| 3 · Two rows. The first also covers a mabnī word with a state picked beside it, in its last sentence | a third row for mabnī with a state beside it, which needs one more trigger | no | `Tip+All.swift:191` |
| 4 · The new rows come last among the mood tips (`CHOICE:`). Where an older tip fires, it keeps its place, so no sheet loses a tip or shows them in a new order. In `tips.json`, 44 wrong verdicts that showed one tip now show a second, 26 that showed none now show one, and the 97 that showed two still show the same two | first among the mood tips, so the part-right tip leads | no | `Tip+All.swift:192`, `tips.js:187` |
| 5 · The trigger is every right key picked plus another (`everyRightPickedAndMore`, `CHOICE:`). It fires only where the extra chip is the one mistake | a count, "more picked than right", which would also fire on يَنْصُرُ picked manṣūb and majzūm | no | `TipTrigger.swift:48` |
| 6 · The left-out row reuses `severalRightFewerPicked`, the doer row's trigger. So it also fires on one wrong state picked for a word with two, where it comes third and the sheet doesn't show it | a new trigger, "every pick right and one left out" | no | `Tip+All.swift:204` |
| 7 · The Swift sweep's part-right answers have two functions and two tests of their own. A third test checks that the sweep reaches the three kinds the old tips missed. `everyWrongAnswer(to:)` stays the smoke's one-wrong-chip set | fold them into `everyWrongAnswer(to:)`, one test | no | `TipSweepTests.swift:56–91`, `:144–172` |
| 8 · smoke.mjs gets four checks: the sweep counts each way apart (two checks), and one check per new tip runs on a real card from a nāqiṣ pool. The smoke's stream is not seeded, and it meets a word that is both marfūʿ and manṣūb in about one card in 300 | the two sweep checks only, which on some runs would never reach the left-out case | no | `smoke.mjs:2122–2156` |

## Proof

Logs and dumps are in `$TMPDIR/sprint-tip-fix/`. Every gate below was run twice, the second time at `00088e8`, the
tip of the code, after the work was picked up again; those logs are in `run2/`. Both runs gave the same numbers.

- **SarfCore:** `swift test --package-path …/SarfCore`: **463 tests in 91 suites** passed, 2 known issues.
- **SarfQuiz:** **701 tests in 106 suites** passed, 8 known issues, as at the base: seven in `QuizCoverStopTests`
  (the quiz cover's stop messages) and one in `FixtureTests`. That is 692 at the base plus 9 new tests (2 trigger,
  4 tip, 3 sweep). No `warning:` lines in the build.
- **App:** `agent-app-test.sh`: **559 tests in 84 suites** passed, `TEST SUCCEEDED`.
- **JS smoke:** **515 passed, 0 failed** (511 at the base, run from `git archive 8992601`, plus 4). Run seven times
  in a row at the tip, since its stream is not seeded: 515 passed every time.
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
  `one-ending-one-irab` again, with `--filter Tip`, and the same six tests failed:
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
    `everyRightPickedAndMoreNeedsEveryRightKeyAndAnother`, and only that test. The dump never picks more chips than
    are right while missing a right one, and a right answer never reaches a trigger.
  - The new rows with `tips.json` not yet regenerated: `theTableIsTheJSTableRowForRow`, `everyWrongVerdictGetsTheJSTips`
    and `everyTipFiresAndIsSilentSomewhere` fail. So a stale fixture is caught.
- **Between commits:** at `24d27db` (the JS rows), `dump-tips.mjs --check` says STALE (run on `git archive 24d27db`).
  At `3c94729` and `bbe3aa7`, `TipParityTests` is red, as the break above with `tips.json` not regenerated shows. Both
  clear at `wiring: tip-fix`, as the brief orders.
- `unit-files.sh <worktree> 8992601`: the seven files above come from the unit's own commits, and `tips.json` from
  `wiring: tip-fix`.

**Not checked:** I did not run the Swift tests at each commit in between, only at the last one. The JS breaks were
made once, in the first run, and not again. The exit test runs only
under `swift test` on the Mac, as the others do. No tip was looked at on screen: no screen changed, and the brief rules
out the web preview. The sweeps drive the smoke's four plans. The dump's two extra plans are compared between Swift and
JS, and every part-right pick the dump makes there gets a tip (its 112 tip-less lines are all blank rows). No other plan
was swept.

## Checker found

*Written by the checker.*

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
