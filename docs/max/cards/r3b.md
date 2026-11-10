# r3b · the yāʾ-seat hamza, in both engines

*Branch `u/r3b` · base `5e54cc3` · kind: Fix (for r3a's hamza seating) · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **How far does D17 reach? I built the wider reading.** D17 says "a fatḥa hamza after a long ī sits on a yāʾ
   seat". I built: *every* hamza inside the word after a long ī keeps its yāʾ seat, whatever its own vowel. Only a
   last-letter hamza drops to bare. **Today both readings change the same eight cells**, because every hamza inside a
   word after a long ī in the lexicon has a fatḥa. They part only when a ḍamma or kasra one arrives:
   - **wider (built):** يَجِيئُونَ، مَجِيئِهِ. This is how handouts write them. In this pass a long ī already counts as
     a kasra, so the seat it picks is ئ whatever the hamza's own vowel. D17 just stops the step that then deleted it.
   - **fatḥa only (D17's words):** يَجِيءُونَ، مَجِيءِهِ. The pass would have one extra condition (`own === FATHA`).
   - *Side note:* جاء is the root that would bring يَجِيئُونَ. It is ajwaf, and ajwaf doesn't run this pass today.
   - **Recommend: keep the wider reading.** Either way it is a one-line change, and parity is unaffected. Both
     test suites now pin both rows (smoke.mjs gained the kasra one in fix round 1). On "fatḥa only", those two
     checks in each suite flip. The last-letter rows (تَبْرِيء، يَجِيءُ، يَجِيءَ، مَجِيءِ، بَرِيءْ) stay as they are:
     both readings leave a last hamza bare.
2. **The sākin yāʾ: يَيْأَسُ stays on an alif.** That yāʾ has a sukūn on it, so it is a consonant (a *līn* letter),
   not a long ī. D17 doesn't reach it, and `smoke.mjs` pins it ("يَيْأَسُ, not يَيْئَسُ"). Some handouts follow the
   textbook line "a fatḥa hamza after any sākin yāʾ goes on a yāʾ" (هَيْئَة). They would write يَيْئَسُ، أَيْئَسَ،
   اِسْتَيْئَسَ. That is **70 more يءس cells**, in I's present, IV's past and X's past. Dictionaries and the modern
   printing of the Qurʾān write يَيْأَسُ and اِسْتَيْأَسُوا. **Recommend: keep the alif.** Say if your handout writes
   يَيْئَسُ.
3. **One generated file outside my list changed:** `ios/Packages/SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json`.
   It holds the same two masdars, so `dump-derived-nouns-as-if-in-form.mjs --check` went stale. I regenerated it in
   the `wiring:` commit with the corpus.
4. **The JS header's `Called by:` line: fixed in fix round 1, the checker's recommendation** (its question 3). It
   now names all three callers, and the `FUTURE FIX, stale callers` is gone (`7a56298`, doc lines only). Fix round 2
   reworded it to say they call the pass on every word they build, as Swift's header does (`5fec71d`). Say "revert"
   if you'd rather keep the `FUTURE FIX` for later.
5. **For the merge, nothing to decide:** the smoke count is now **511** (502 at the base), and `CLAUDE.md` and
   `docs/max/BRIEF.md` say 502. They are shared docs, so I left them. `KNOWN_CONJUGATION_ERRORS.md` doesn't name
   these cells (§1.1 lists only يَئِسَ، يَيْأَسُ، يَائِس), so it is unchanged.

## What it is

The pass that seats a hamza dropped a yāʾ seat after a long ī ("the same letter twice is not written"). It did that
inside a word too, so eight يءس cells came out with a bare hamza. Now the drop after a long ī happens only at the
end of a word. Both engines change the same way, JS then Swift. The parity snapshot moves by exactly those eight
cells, and the corpus, the as-if fixture and the mithāl audit are regenerated.

**The rule I apply:** after a long ī, a hamza inside the word sits on a yāʾ (اِيئَسْ، إِيئَاس), and only a last-letter
one is bare (يَجِيءُ، تَبْرِيء). *Source:* ledger D17 (the owner, 2026-11-09), with the handout spellings بَرِيئَة،
خَطِيئَة quoted on r4's card. Neither `product-spec/reference` nor `KNOWN_CONJUGATION_ERRORS.md` covers this case.
`hamza-seating.js`'s rule 2 gave only a last-letter example (يَجِيءُ).

## Picture

```
 MahmuzConjugator · MithalConjugator · NaqisConjugator      (JS and Swift, unchanged)
   │  every word and derived noun
   ▼
 seatHamzas(word)
   0 · two hamzas
   1 · the seat: the stronger ḥaraka, own or in front      (a long ī in front votes kasra → ئ)
   2 · same letter twice → bare
        ا + أ   anywhere          جَاءَ، تَسَاءَلَ
        و + ؤ   anywhere          مُرُوءَة، مَقْرُوء
        ي + ئ   last letter only  يَجِيءُ، تَبْرِيء   ← new: inside the word ئ stays (keepsYaSeat)
   3 · أَ + ا → آ
```

## Builds on

From r3a: `HamzaSeating.seatHamzas(_:)` and its tests. From r4: `MithalConjugator` calling it, and
`MithalChartAuditTests` writing `docs/audit/mithal-charts.md`. From prep-engines: `CorpusComparison`, which
`MithalParityTests` uses.

## Files

| file | owns | used by |
|---|---|---|
| `web-prototype/js/conjugation/hamza-seating.js` (165 → 173) | `isFinal` and `keepsYaSeat` in rule 2 (`:154`, `:163–166`, `CHOICE:`); rule 2's header lines; the header's `Called by:`, now all three callers, on every word they build (`:17–22`) | the three JS conjugators |
| `web-prototype/test/smoke.mjs` (2156 → 2179) | nine checks in the يءس block (`:1357–1379`): اِيئَسْ, إِيئَاس, a ḍamma and a kasra hamza (`CHOICE:`), and five last-letter controls, one per ending: تَبْرِيء (none), يَجِيءُ, يَجِيءَ, مَجِيءِ and بَرِيءْ | `node test/smoke.mjs` |
| `ios/Packages/SarfCore/Sources/SarfCore/Conjugation/Engines/HamzaSeating.swift` (210 → 214) | the same `isLast` and `keepsYaSeat` (`:58`, `:70–73`, `CHOICE:`) | the three Swift conjugators |
| `ios/Packages/SarfCore/Tests/SarfCoreTests/HamzaSeatingTests.swift` (219 → 251) | three tests in *a long vowel in front*: the eight words and خَطِيئَة (`:123`), ḍamma and kasra (`:138`, `CHOICE:`), five last-letter rows, no ending, fatḥa, kasra and sukūn (`:144`; the ḍamma one, يَجِيءُ, is in `aCarrierThatRepeatsTheLongVowelIsDropped`) | `swift test` |
| `docs/audit/mithal-charts.md` (1186 → 1186) | regenerated: 16 lines, the eight cells in both sections | you |
| `golden-corpus.json`, `derived-nouns-as-if-in-form.json` | regenerated, in `wiring: r3b` | every parity test; `DerivedNounAsIfInFormTests` |

`roots.json` is unchanged (same hash, `sha256:893a17…`). No other audit and no other fixture changed.

## Read these first

1. **`seatHamzas`, rule 2** (`hamza-seating.js:160–166`, `HamzaSeating.swift:68–73`). Three lines in each: the
   `CHOICE:` and `keepsYaSeat`.
2. **`isFinal` / `isLast`** (`hamza-seating.js:154`, `HamzaSeating.swift:58`). Named once now, because rule 1's
   "the last letter's ending gets no vote" and the new drop both read it.
3. **`LongVowelInFrontTests`** (`HamzaSeatingTests.swift:92–151`). The eight words, the ḍamma and kasra rows, and the
   last-letter rows, one per ending. Each expected word was checked against the JS `seatHamzas` by script.
4. **The يءس block in smoke.mjs** (`:1340–1380`). The new checks sit beside the existing يَيْأَسُ control. The ḍamma
   and kasra rows, and the last-letter يَجِيءُ، يَجِيءَ، مَجِيءِ and بَرِيءْ, are the same inputs the Swift tests use,
   so the twins pin the same rule.

## For this kind of unit

- **Fix, for r3a, named in the brief:** the eight cells D17 names, in both engines, with a parity proof. The
  mithāl audit's opening section is unchanged. Only its Form I · bāb ia · يءس amr column (`:179–184`, `:694–699`) and
  the IV and X noun lines (`:342`, `:469`, `:933`, `:1117`) change.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| Every hamza inside the word after a long ī keeps ئ, whatever its vowel (*Needs the owner* 1) | only a fatḥa one, D17's words. Same eight cells today. | no | `hamza-seating.js:163`, `HamzaSeating.swift:70`, `smoke.mjs:1362`, `HamzaSeatingTests.swift:137` |
| The test is `carrier === 'ئ' && !isFinal`, inside rule 2's existing line | a table of long letters and where each drops (anywhere / last letter only): more structure for one case | no | rule 2 |
| `isFinal` / `isLast` is a named constant, and rule 1's condition reads it too | repeat `i === parts.length - 1` in the new line | no | `hamza-seating.js:154`, `HamzaSeating.swift:58` |
| smoke.mjs gets nine checks, not two: a ḍamma and a kasra hamza through `seatHamzas` directly (no lexicon word has one), and five last-letter controls, one per ending: تَبْرِيء from the lexicon, and يَجِيءُ، يَجِيءَ، مَجِيءِ، بَرِيءْ through `seatHamzas` | only the two words the brief asked for. Then a fatḥa-only break, a kasra-only drop, dropping `!isFinal`, or keeping ئ on a last hamza with an ending, passes the JS suite | no | `smoke.mjs:1362–1379` |
| The Swift rows include inputs from outside the corpus (خَطِيءَة، يَجِيءُونَ، مَجِيءِهِ، تَهْنِيئ، يَجِيءَ، مَجِيءِ، بَرِيءْ), each checked against the JS | corpus words only, which can't pin the ḍamma, kasra or last-letter ending cases | no | `HamzaSeatingTests.swift:123–150` |
| The JS header's `Called by:` now names all three callers, fixed here in fix rounds 1 and 2 (*Needs the owner* 4) | leave it as a `FUTURE FIX`, as first built | no | `hamza-seating.js:17–22` |

## Proof

The first pass is at `9b35a91` (the code and the wiring; only the card came after). Fix rounds 1, 2 and 3 are below.
Logs and dumps are in `$TMPDIR/sprint-r3b/`.

- **JS parity snapshot** (the `ARCHITECTURE.md` §10 recipe, `snapshot-parity.mjs` in the scratch folder): **76,616
  lines**, sorted, before and after. `diff` prints exactly **8 changed lines**:

  | cell | before | after |
  |---|---|---|
  | يءس I amr 2ms | اِيءَسْ | اِيئَسْ |
  | يءس I amr 2md | اِيءَسَا | اِيئَسَا |
  | يءس I amr 2mp | اِيءَسُوا | اِيئَسُوا |
  | يءس I amr 2fs | اِيءَسِي | اِيئَسِي |
  | يءس I amr 2fd | اِيءَسَا | اِيئَسَا |
  | يءس I amr 2fp | اِيءَسْنَ | اِيئَسْنَ |
  | يءس IV masdar | إِيءَاس | إِيئَاس |
  | يءس X masdar | اِسْتِيءَاس | اِسْتِيئَاس |

  The meanings are unchanged. **No word outside the eight changed.** A scan of the before dump finds only two other
  hamzas after a long ī, تَبْرِيء and تَهْنِيء (Form II masdars of برأ and هنأ). Both are last-letter hamzas and stay
  bare.
- **The corpus** (`export-content.mjs`): the same 8 cells and nothing else, out of 56,162 words. **The as-if fixture**:
  2 nouns, يءس IV and X masdar. Its made-up forms of يءس (اِنْيِئَاس، اِتِّئَاس …) are unchanged.
- **The Swift pass, before the corpus moved:** `HamzaSeatingCorpusTests` against the old corpus flagged exactly the
  six commands and the two masdars, and nothing else. So the Swift change reaches the same cells as the JS one.
- **Gates:**
  - JS smoke: **506 passed, 0 failed** (502 at the base, plus 4). v1-parity 112 passed.
  - `export-content.mjs --check`: up to date. All five dump tools' `--check` (as-if-in-form, draft-plans, meanings,
    pool, tips): up to date.
  - SarfCore: **463 tests in 91 suites** passed, with the 1 known issue (`aRootFormMissingFromTheCorpusFailsTheTest`).
    That is 460 at the base plus 3.
  - Every engine's parity test is at zero against the new corpus, with its pinned counts: sālim 116 root-forms /
    11,150 words · muḍāʿaf 101 / 9,622 · mahmūz 39 / 3,588 · mithāl 104 / 9,864 · ajwaf 88 / 8,368 · nāqiṣ 130 /
    11,974. `everyCellMatchesTheCorpus` passes.
  - Chart audits: `AWZAN_WRITE_AUDIT=1 … --filter ChartAuditTests`, 16 tests in 6 suites. Only `mithal-charts.md`
    changed.
  - SarfQuiz: **451 tests in 71 suites** passed, with the 1 known issue (`aMissingFixtureFailsTheTest`).
  - App (`agent-app-test.sh`): **523 tests in 79 suites**, `TEST SUCCEEDED`.
  - `unit-files.sh <worktree> 5e54cc3`: the five files above in the unit's commits, and the two generated files in
    `wiring: r3b`.
- **My own breaks** (each put back; `git status` clean after):
  - JS `keepsYaSeat = false`: 2 smoke fails (اِيئَسْ, إِيئَاس).
  - JS drop `!isFinal`: 1 fail (تَبْرِيء).
  - JS add `own === FATHA`: 1 fail (the ḍamma check).
  - Swift add `own == .vowel(.fatha)`: `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI`.
  - Swift drop `!isLast`: `aLastHamzaAfterALongIIsBare`, `aCarrierThatRepeatsTheLongVowelIsDropped` and
    `everyDerivedNounIsAlreadySeated`.
  - Swift `keepsYaSeat = false`: `aHamzaInsideTheWordKeepsItsYaSeatAfterALongI`, the two corpus-seating tests,
    `MithalParityTests` (the 8 cells) and `theMithalAuditIsWhatTheEngineMakes`.
- **Between commits:** at `45f5ab1` (Swift) and `6464a34` (audit), the corpus-wide seating tests and mithāl parity
  are red, because the corpus changes only in the `wiring:` commit, as the brief orders. At the JS commit `045df49`,
  smoke is green, but `export-content.mjs --check` and `dump-derived-nouns-as-if-in-form.mjs --check` say
  *Regenerate*, for the same reason.

**Fix round 1** (`3370e17`, `7a56298`; the card after). Logs are `*-3.log` in the scratch folder.

- **The kasra row in smoke.mjs** (finding 1): `seatHamzas('مَجِيءِهِ')` → `مَجِيئِهِ`, the Swift test's input. The
  checker's uncaught break J8 (JS `keepsYaSeat` with `&& own !== KASRA`) now fails it: 506 passed, 1 failed ("and so
  does a kasra one — got مَجِيءِهِ"). Put back; `git status` clean after.
- **The header's `Called by:`** (finding 2): doc lines only. It names the three JS callers, which I checked with
  `grep seatHamzas` (mahmūz, mithāl and nāqiṣ, each from `conjugate()` and `derivedNoun()`). Its "no other engine"
  line still holds: the only lexicon roots with a hamza radical are the 15 mahmūz ones, يءس and أدي.
- **Gates, re-run at `7a56298`:**
  - JS smoke: **507 passed, 0 failed** (502 at the base, plus 5). v1-parity 112 passed.
  - `export-content.mjs --check`: up to date (`sha256:893a17…`). All five dump tools' `--check`: up to date.
  - Parity snapshot: 76,616 lines, **0 changed** against the first pass's after dump, and still the same 8 against
    the before dump.
  - SarfCore: **463 tests in 91 suites** passed, 1 known issue. Every parity suite and `everyCellMatchesTheCorpus`
    pass. Chart audits (`AWZAN_WRITE_AUDIT=1`): 16 tests in 6 suites, nothing rewritten.
  - SarfQuiz: **451 tests in 71 suites** passed, 1 known issue.
  - App (`agent-app-test.sh`): **523 tests in 79 suites**, `TEST SUCCEEDED`.
  - `unit-files.sh <worktree> 5e54cc3`: the same files as the first pass.

**Fix round 2** (`1e954c4`, `5fec71d`; the card after). Logs are `*-4.log` in the scratch folder.

- **Two last-letter rows in smoke.mjs** (finding 4): `seatHamzas('يَجِيءُ')` → `يَجِيءُ` and `seatHamzas('يَجِيءَ')` →
  `يَجِيءَ`, beside تَبْرِيء. They are the inputs of Swift's `aCarrierThatRepeatsTheLongVowelIsDropped` and
  `aLastHamzaAfterALongIIsBare`. The checker's break N3 (JS `keepsYaSeat` with `|| own === DAMMA || own === FATHA`)
  now fails both: 507 passed, 2 failed. With only `own === DAMMA` it fails the يَجِيءُ check, and with only
  `own === FATHA` the يَجِيءَ one (508 passed, 1 failed each). Each was put back; `git status` clean after.
- **The header's `Called by:`** (finding 5): doc lines only. It now says the three conjugators call the pass on every
  word and derived noun they build, and that in mithāl and nāqiṣ it changes only يءس and أدي. `grep seatHamzas`
  finds the calls at `mithal-conjugator.js:215, :234` and `naqis-conjugator.js:372, :391`, with no root check.
- **Gates, re-run at `5fec71d`:**
  - JS smoke: **509 passed, 0 failed** (502 at the base, plus 7). v1-parity 112 passed.
  - `export-content.mjs --check`: up to date (`sha256:893a17…`). All five dump tools' `--check`: up to date.
  - Parity snapshot: 76,616 lines, **0 changed** against fix round 1's dump, and still the same 8 against the before
    dump.
  - SarfCore: **463 tests in 91 suites** passed, 1 known issue. Every "against the corpus" suite (sālim, muḍāʿaf,
    mahmūz, mithāl, ajwaf, nāqiṣ) and `everyCellMatchesTheCorpus` pass. Chart audits (`AWZAN_WRITE_AUDIT=1`): 16 tests
    in 6 suites, nothing rewritten.
  - SarfQuiz: **451 tests in 71 suites** passed, 1 known issue.
  - App (`agent-app-test.sh`): **523 tests in 79 suites**, `TEST SUCCEEDED`.
  - `unit-files.sh <worktree> 5e54cc3`: the same files as the first pass.

**Fix round 3, the last under ledger D4** (`65e8618`, `f231c9b`; the card after). Logs are `*-6.log` in the scratch
folder.

- **A kasra and a sukūn ending, in both suites** (finding 6): `مَجِيءِ` → `مَجِيءِ` and `بَرِيءْ` → `بَرِيءْ`, beside
  يَجِيءَ, as smoke checks and as two rows in Swift's `aLastHamzaAfterALongIIsBare`. Before adding them I ran both
  through the JS `seatHamzas`: it gives both bare today, and drops ئ from مَجِيئِ and بَرِيئْ too. So every ending a
  last letter can carry now has a row in each suite: none, ḍamma, fatḥa, kasra and sukūn. Test rows only; neither
  engine's code changed.
- **The checker's four uncaught breaks, re-made**, each alone and put back (`git status` clean after):
  - B1, JS `(!isFinal || own === KASRA)`: smoke 510 passed, 1 failed ("and مَجِيءِ with a kasra one … got مَجِيئِ").
  - B4, JS `(!isFinal || own === SUKUN)`: smoke 510 passed, 1 failed ("and بَرِيءْ with a sukūn … got بَرِيئْ").
  - B2, Swift `(!isLast || own == .vowel(.kasra))`: `aLastHamzaAfterALongIIsBare`, at the مَجِيءِ row.
  - B5, Swift `(!isLast || own == .sukun)`: `aLastHamzaAfterALongIIsBare`, at the بَرِيءْ row.
- **Gates, re-run at `f231c9b`:**
  - JS smoke: **511 passed, 0 failed** (502 at the base, plus 9). v1-parity 112 passed.
  - `export-content.mjs --check`: up to date (`sha256:893a17…`). All five dump tools' `--check`: up to date.
  - Parity snapshot: 76,616 lines, **0 changed** against fix round 2's dump, and still the same 8 against the before
    dump.
  - SarfCore: **463 tests in 91 suites** passed, 1 known issue (the rows went into an existing test, so the count
    holds). Every "against the corpus" suite and `everyCellMatchesTheCorpus` pass. Chart audits
    (`AWZAN_WRITE_AUDIT=1`): 16 tests in 6 suites, nothing rewritten.
  - SarfQuiz: **451 tests in 71 suites** passed, 1 known issue.
  - App (`agent-app-test.sh`): **523 tests in 79 suites**, `TEST SUCCEEDED`.
  - `unit-files.sh <worktree> 5e54cc3`: the same files as the first pass.

**Not checked:** the eight spellings against a paper chart (D17 and the handout spellings on r4's card are the
source). The ḍamma and kasra rows (يَجِيئُونَ، مَجِيئِهِ) follow standard spelling and match the JS, but no source in
the repo states them. The kasra and sukūn last-letter rows (مَجِيءِ، بَرِيءْ) are pinned through `seatHamzas` only:
no engine builds either word today, because no engine writes a noun's case ending and a jussive or command shortens
the ī (يَجِئْ، جِئْ). The app was not driven, and no screen changed. A Swift parity dump of every engine was not
made separately: the six parity tests and `everyCellMatchesTheCorpus` compare every cell with the new corpus.

*Added by the checker, recheck 4, under ledger D4 (finding 7):* a last hamza after a long ā or ū with an ending. Swift
pins only ā (جَاءَ), and the JS pins neither, so keeping أ or ؤ there (جَاأَ، يَسُوؤُ) passes in the JS, and for ū in
Swift too. No engine builds such a word today: the corpus's long-vowel-then-last-hamza words are nouns with no ending
(مَقْرُوء، إِنْشَاء), and the verbs that would bring one (جاء، ساء) are ajwaf, which doesn't run the pass. This is
r3a's rule, and this unit leaves it unchanged.

## Checker found

### Recheck 4, at `c517336`

*Fix round 3 is `65e8618` (smoke.mjs) and `f231c9b` (HamzaSeatingTests.swift), test rows only, then the card.
`git status --short` was empty before the first break and is empty after the last. Scratch:
`$TMPDIR/sprint-r3b-checker/r4/`.*

**Verdict: it merges.** Finding 6 is fixed: all four of its breaks, re-made, now fail a test in their own engine. I
made three new breaks one part over, each in both engines. The suffix one is caught in both. The other two are an
older gap in r3a's tests, outside this unit's change, and I rate it low (finding 7). The writer used all three fix
rounds, so under ledger D4 I named finding 7 under *Not checked* and *Leaves for later*, marked as mine.

**Every finding, final state.**

| # | from | how bad | what | final state |
|---|---|---|---|---|
| 1 | first pass | medium | The kasra row in smoke.mjs. | **fixed** |
| 2 | first pass | low | The JS `Called by:` contradicted itself. | **fixed** |
| 3 | first pass | low | The card's "Between commits" line. | **fixed** |
| 4 | recheck 1 | medium | N3 passed every JS check. | **fixed** |
| 5 | recheck 1 | low | The JS header's wording on who calls the pass. | **fixed** |
| 6 | recheck 3 | medium | No suite pinned a kasra or sukūn ending on a last hamza after a long ī. Each suite now has `مَجِيءِ` → `مَجِيءِ` and `بَرِيءْ` → `بَرِيءْ` (`smoke.mjs:1376–1379`, `HamzaSeatingTests.swift:148–149`). B1, B2, B4 and B5, re-made as R1 to R4, each fail on that row. | **fixed** |
| 7 | recheck 4 | low | **Gate 2: a gap one part over, older than this unit.** Rule 2 also drops the carrier after a long ā or ū at the last letter. Only Swift pins that with an ending, and only for ā (جَاءَ in `aCarrierThatRepeatsTheLongVowelIsDropped`). No suite pins ū with an ending, and the JS doesn't pin ā with one. So N1, N1s and N2 pass. N1 and N2 also pass every smoke check at the base `5e54cc3` (502 passed), so the gap comes from r3a's tests. Why low: this unit doesn't change the ā or ū drop, and no cell moves. Every corpus word with a long vowel before its last hamza is a noun with no ending (مَقْرُوء، إِنْشَاء). The verbs that would bring one (جاء، ساء) are ajwaf, and ajwaf doesn't run the pass. The fix, for later: smoke rows `seatHamzas('جَاءَ')` → `جَاءَ` and `seatHamzas('يَسُوءُ')` → `يَسُوءُ`, and the يَسُوءُ row in Swift. | **open**, named under *Not checked* (ledger D4) |

**Breaks, recheck 4.** Each was made alone, run, then copied back from a saved original, and `git status` was checked
empty each time. Every JS break was also run through `export-content --check` and all five `dump-*.mjs --check`.

| # | break | caught by |
|---|---|---|
| R1 | B1 re-made: JS `keepsYaSeat` with `(!isFinal \|\| own === KASRA)` | smoke: "and مَجِيءِ with a kasra one" (510 passed, 1 failed). **Caught now.** |
| R2 | B2 re-made: Swift `(!isLast \|\| own == .vowel(.kasra))` | `aLastHamzaAfterALongIIsBare`, at `:148` (مَجِيءِ). **Caught now.** |
| R3 | B4 re-made: JS `(!isFinal \|\| own === SUKUN)` | smoke: "and بَرِيءْ with a sukūn" (510 passed, 1 failed). **Caught now.** |
| R4 | B5 re-made: Swift `(!isLast \|\| own == .sukun)` | `aLastHamzaAfterALongIIsBare`, at `:149` (بَرِيءْ). **Caught now.** |
| N1 | JS: after a long ū, a last hamza with an ending keeps ؤ (`&& !(carrier === 'ؤ' && isFinal && own !== '')` on rule 2's drop): يَسُوءُ → يَسُوؤُ، مَقْرُوءِ → مَقْرُوؤِ | **nothing: finding 7** (511 passed, every `--check` up to date) |
| N1s | Swift: the same (`!(carrier == "ؤ" && isLast && own != .unmarked)`) | **nothing: finding 7** (463 tests passed) |
| N2 | JS: the same after a long ā, keeping أ: جَاءَ → جَاأَ، سَمَاءِ → سَمَاأِ | **nothing: finding 7** (511 passed, every `--check` up to date) |
| N2s | Swift: the same after a long ā | `aCarrierThatRepeatsTheLongVowelIsDropped` (جَاءَ، جَاأَ) |
| N3 | JS: a hamza counts as last when only a long vowel follows it (`isFinal` also true at `parts.length - 2` before ا، و، ي): تَقْرَئِي → تَقْرَأِي، بَرِيئَا → بَرِيءَا | `export-content --check` (*Regenerate*), and `dump-pool --check` (stale export). Smoke itself passes. |
| N3s | Swift: the same, on `isLast` | `everyMahmuzRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`, `theMahmuzAuditIsWhatTheEngineMakes`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |

10 breaks: 7 caught, 3 not (N1, N1s and N2, all finding 7).

**The gates, re-run at `c517336`.**

- JS smoke: **511 passed, 0 failed** (v1-parity 112). `export-content.mjs --check`: up to date (`sha256:893a17…`).
  All five `dump-*.mjs --check`: up to date.
- Parity snapshot, from a fresh `git archive 5e54cc3`: 76,616 lines on each side. The diff is exactly the card's
  eight lines, with the meanings unchanged. The head dump is byte-identical to recheck 3's.
- `golden-corpus.json`, the as-if fixture, `docs/audit` and `web-prototype/data` are unchanged since `wiring: r3b`.
  The lexicon is untouched.
- SarfCore: **463 tests in 91 suites** passed, 1 known issue. Chart audits (`AWZAN_WRITE_AUDIT=1`): 16 tests in 6
  suites, nothing rewritten. SarfQuiz: **451 tests in 71 suites**, 1 known issue. App (`agent-app-test.sh`, Awzan
  Agents): **523 tests in 79 suites**, `TEST SUCCEEDED`.
- `unit-files.sh <worktree> 5e54cc3`: the same files as recheck 3. Fix round 3's commits touch one file each, and
  each message ends with the co-author line.
- The card matches the diff: smoke at 511, the line counts 173, 2179, 214, 251 and 1186, and the line references
  `smoke.mjs:1357–1379, :1362` and `HamzaSeatingTests.swift:92–151, :123, :137, :138, :144`. The two new inputs give
  themselves back through the JS `seatHamzas`, as the card says. The writer left *Checker found* untouched.

**Checklist, recheck 4** (fix round 3's lines): 19 to 21 (no new comment; "whatever its ending" in both suites is now
true of what they pin), 24 (the rows sit in the existing test and block), 25 (finding 7), 27 and 28 (one file per
commit, all on the list). Nothing else found.

**Questions for the owner**, the two from recheck 2 unchanged:

1. *Needs the owner* 1, how far D17 reaches: wider (built) or fatḥa only. Recommend wider.
2. *Needs the owner* 2, the līn yāʾ: keep يَيْأَسُ on an alif. Recommend keeping the alif.

Recheck 3's question 3 is answered: fix round 3 ran. Finding 7 needs no decision for this merge. Its three rows can
go in with the next unit that touches hamza seating, or with the first hamzated ajwaf root.

### Recheck 3, at `495555a`

*No writer commit came after recheck 2. `495555a` is recheck 2's own card commit, so the code is `e9bc475`'s.
`git status --short` was empty before the first break and is empty after the last. Scratch:
`$TMPDIR/sprint-r3b-checker/r3/`.*

**Verdict: one more pair of test rows, then it merges.** This replaces recheck 2's verdict. Findings 1 to 5 stay
fixed, and J8 and N3, the two breaks that once went uncaught, still fail smoke. I made five new breaks one part over
from finding 4. The corpus one is caught. The other four are one gap, the same in both engines (finding 6).

**Every finding, final state.**

| # | from | how bad | what | final state |
|---|---|---|---|---|
| 1 | first pass | medium | The kasra row in smoke.mjs. J8 re-made (R1) still fails it. | **fixed** |
| 2 | first pass | low | The JS `Called by:` contradicted itself. | **fixed** |
| 3 | first pass | low | The card's "Between commits" line. | **fixed** |
| 4 | recheck 1 | medium | N3 passed every JS check. N3 re-made (R2) fails the يَجِيءُ and يَجِيءَ checks. | **fixed** |
| 5 | recheck 1 | low | The JS header's wording on who calls the pass. | **fixed** |
| 6 | recheck 3 | medium | `smoke.mjs:1368–1375`, `HamzaSeatingTests.swift:143–148`. **Gate 2: a break nothing catches, in either engine.** Both suites say a last hamza after a long ī is bare "whatever its ending". They pin three endings: none (تَبْرِيء), ḍamma (يَجِيءُ) and fatḥa (يَجِيءَ). Neither suite pins a kasra or a sukūn ending. Keeping ئ for either (B1, B2, B4, B5) leaves smoke at 509 passed, every `--check` up to date, and SarfCore at 463 passed. The breaks do change words: `seatHamzas('مَجِيءِ')` gives مَجِيئِ, and `seatHamzas('يَجِيءْ')` gives يَجِيئْ. No engine builds either kind of word today, so no cell moves: no engine writes a noun's case ending, and a jussive or command shortens the ī (يَجِئْ، جِئْ). It is the same kind of gap as findings 1 and 4, one ending over. Fix: in each suite, beside يَجِيءَ, one row per ending: `مَجِيءِ` → `مَجِيءِ` (the genitive, as in بَعْدَ مَجِيءِ) and `بَرِيءْ` → `بَرِيءْ` (بَرِيء in pause). The JS gives both today. Or name the two endings under *Not checked*, with that reason. | **open** |

**Breaks, recheck 3.** Each was made alone, run, then copied back from a saved original, and `git status` was checked
empty each time. Every JS break was also run through `export-content --check` and all five `dump-*.mjs --check`.

| # | break | caught by |
|---|---|---|
| R1 | JS J8 re-made: `keepsYaSeat` with `&& own !== KASRA` | smoke: "and so does a kasra one" (508 passed, 1 failed) |
| R2 | JS N3 re-made: `(!isFinal \|\| own === DAMMA \|\| own === FATHA)` | smoke: يَجِيءُ and يَجِيءَ (507 passed, 2 failed) |
| B1 | JS: a last hamza with a kasra ending keeps ئ (`\|\| own === KASRA`) | **nothing: finding 6** (509 passed, every `--check` up to date) |
| B2 | Swift: the same (`\|\| own == .vowel(.kasra)`) | **nothing: finding 6** (463 tests passed) |
| B3 | corpus: the IV masdar back to إِيءَاس, in the derived nouns (recheck 2's E1 was a chart cell) | `everyMithalRootFormMatchesTheCorpus`, `everyDerivedNounIsAlreadySeated`, `everyCellMatchesTheCorpus`, `theEngineTriedAnswersItsGroupAndNothingElseChanges`; `export-content --check` |
| B4 | JS: a last hamza with a sukūn ending keeps ئ (`\|\| own === SUKUN`) | **nothing: finding 6** (509 passed, every `--check` up to date) |
| B5 | Swift: the same (`\|\| own == .sukun`) | **nothing: finding 6** (463 tests passed) |

7 breaks: 3 caught, 4 not (B1, B2, B4 and B5, all finding 6).

**The gates, re-run at `495555a`.**

- JS smoke: **509 passed, 0 failed** (v1-parity 112). `export-content.mjs --check`: up to date (`sha256:893a17…`).
  All five `dump-*.mjs --check`: up to date.
- Parity snapshot, from a fresh `git archive 5e54cc3`: 76,616 lines on each side. The diff is exactly the card's
  eight lines. The meanings and citations are unchanged. The head dump is byte-identical to recheck 2's.
- Corpus and as-if fixture, value by value against the base: 8 values and 2, the card's. `roots.json` and
  `web-prototype/data` are unchanged.
- SarfCore: **463 tests in 91 suites** passed, 1 known issue. All six "against the corpus" suites,
  `everyCellMatchesTheCorpus`, the corpus seating tests and the six audit tests pass. Chart audits
  (`AWZAN_WRITE_AUDIT=1`): 16 tests in 6 suites, nothing rewritten. SarfQuiz: **451 tests in 71 suites**, 1 known
  issue. App (`agent-app-test.sh`, Awzan Agents): **523 tests in 79 suites**, `TEST SUCCEEDED`.
- `unit-files.sh <worktree> 5e54cc3`: the same files as recheck 2.

**Checklist, recheck 3:** 25 (finding 6). 19 and 21 hold: "whatever its ending" is true of the code, because
`!isFinal` reads no ending. The gap is only in what the tests pin. No code changed since recheck 2.

**Questions for the owner**, the two from recheck 2 unchanged, plus one:

1. *Needs the owner* 1, how far D17 reaches: wider (built) or fatḥa only. Recommend wider.
2. *Needs the owner* 2, the līn yāʾ: keep يَيْأَسُ on an alif. Recommend keeping the alif.
3. New: finding 6. Either fix round 3, the last one under ledger D4, for two rows in each suite (recommended, a few
   minutes; the rows would be مَجِيءِ and بَرِيءْ), or merge now with the two endings named under *Not checked*
   ("a kasra or sukūn ending on a last hamza after a long ī: no engine builds one").

### Recheck 2, at `e9bc475`

*`git status --short` was empty before the first break and is empty after the last. Scratch:
`$TMPDIR/sprint-r3b-checker/r2/`.*

**Verdict: it merges.** Both recheck-1 findings are fixed. N3 now fails smoke, and so does each half of it, on the
row the card names. I made 18 breaks across both engines and the three generated files, and every one fails a test.
No new finding. Two of the three fix rounds were used (ledger D4).

**Every finding, final state.**

| # | from | how bad | what | final state |
|---|---|---|---|---|
| 1 | first pass | medium | The kasra row in smoke.mjs (`3370e17`). K7 below re-makes J8 and it still fails. | **fixed** |
| 2 | first pass | low | The JS `Called by:` contradicted itself (`7a56298`). | **fixed** |
| 3 | first pass | low | The card's "Between commits" line. | **fixed** |
| 4 | recheck 1 | medium | N3 passed every JS check. Two smoke checks are in (`1e954c4`): `seatHamzas('يَجِيءُ')` and `seatHamzas('يَجِيءَ')` stay bare, the inputs of Swift's two last-letter tests. N3 re-made (K2): 507 passed, 2 failed. Its ḍamma half (K3) fails the يَجِيءُ check, its fatḥa half (K4) the يَجِيءَ one. | **fixed** |
| 5 | recheck 1 | low | The JS header now says the three conjugators call the pass on every word and derived noun they build, and that in mithāl and nāqiṣ it changes only يءس and أدي (`5fec71d`, doc lines only). `grep seatHamzas` agrees: `mahmuz-conjugator.js:117, :140`, `mithal-conjugator.js:215, :234`, `naqis-conjugator.js:372, :391`, none behind a root check. The only lexicon roots with a hamza radical are the 15 mahmūz ones, يءس and أدي. | **fixed** |

**Breaks, recheck 2.** Each was made alone, run, then copied back from a saved original, and `git status` was checked
empty each time. Every JS break was also run through `export-content --check` and all five `dump-*.mjs --check`.

| # | break | caught by |
|---|---|---|
| K1 | JS `keepsYaSeat = false` (the fix undone, re-made) | smoke: اِيئَسْ، إِيئَاس، the ḍamma and the kasra checks (505 passed, 4 failed); `export-content --check`, `dump-derived-nouns-as-if-in-form --check` |
| K2 | JS N3 re-made: a last hamza with a ḍamma or fatḥa ending keeps ئ | smoke: يَجِيءُ and يَجِيءَ (507 passed, 2 failed). **Caught now.** |
| K3 | JS N3, the ḍamma ending only | smoke: يَجِيءُ |
| K4 | JS N3, the fatḥa ending only | smoke: يَجِيءَ |
| K5 | JS a last hamza with no ending keeps ئ (`\|\| own === ''`) | smoke: تَبْرِيء; both `--check` |
| K6 | JS `CARRIER_SHAPE` draws ئ on ى, so the drop never fires after ī | smoke: تَبْرِيء، يَجِيءُ، يَجِيءَ; both `--check` |
| K7 | JS J8 re-made: a kasra hamza inside the word drops | smoke: the kasra check |
| K8 | JS a ḍamma hamza inside the word drops | smoke: the ḍamma check |
| K9 | JS off by one: `keepsYaSeat` reads `i < parts.length - 2` | smoke: اِيئَسْ and the kasra check; `export-content --check` |
| T1 | Swift `keepsYaSeat = false` (re-made) | `aHamzaInsideTheWordKeepsItsYaSeatAfterALongI`, `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI`, `everyMithalRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`, `everyDerivedNounIsAlreadySeated`, `theMithalAuditIsWhatTheEngineMakes`, `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
| T2 | Swift N3 re-made | `aCarrierThatRepeatsTheLongVowelIsDropped`, `aLastHamzaAfterALongIIsBare` |
| T3 | Swift a last hamza with no ending keeps ئ (`\|\| own == .unmarked`) | `aLastHamzaAfterALongIIsBare`, `everyMahmuzRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `everyDerivedNounIsAlreadySeated`, `theMahmuzAuditIsWhatTheEngineMakes`, `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
| T4 | Swift `carrierShape` draws ئ on ى | `aCarrierThatRepeatsTheLongVowelIsDropped`, `aLastHamzaAfterALongIIsBare`, mahmūz parity and audit, `everyCellMatchesTheCorpus`, `everyDerivedNounIsAlreadySeated`, `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
| T5 | Swift off by one: `index < parts.count - 2` | `aHamzaInsideTheWordKeepsItsYaSeatAfterALongI`, `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI`, mithāl parity and audit, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
| T6 | Swift a ḍamma hamza inside the word drops | `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI` |
| E1 | corpus: the 2fp command back to اِيءَسْنَ | `everyMithalRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`, `theEngineTriedAnswersItsGroupAndNothingElseChanges`; `export-content --check` |
| E2 | as-if fixture: the X masdar back to اِسْتِيءَاس | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`; `dump-derived-nouns-as-if-in-form --check` |
| E3 | mithāl audit: the full chart's 2mp command (`:696` only) back to اِيءَسُوا | `theMithalAuditIsWhatTheEngineMakes` |

18 breaks: 18 caught.

**The gates, re-run at `e9bc475`.**

- JS smoke: **509 passed, 0 failed** (v1-parity 112). `export-content.mjs --check`: up to date (`sha256:893a17…`).
  All five `dump-*.mjs --check`: up to date.
- Parity snapshot, from a fresh `git archive 5e54cc3`: 76,616 lines on each side. The diff is exactly the card's
  eight lines, with the meanings unchanged. It is byte-identical to my recheck-1 dump of the head.
- Corpus and as-if fixture, value by value against the base: 8 values and 2, the card's. `roots.json` and
  `web-prototype/data` are unchanged.
- SarfCore: **463 tests in 91 suites** passed, 1 known issue. All six "against the corpus" suites,
  `everyCellMatchesTheCorpus` and the six audit tests pass. SarfQuiz: **451 tests in 71 suites**, 1 known issue. App
  (`agent-app-test.sh`): **523 tests in 79 suites**, `TEST SUCCEEDED`. Chart audits (`AWZAN_WRITE_AUDIT=1`): 16 tests
  in 6 suites, nothing rewritten.
- `unit-files.sh <worktree> 5e54cc3`: the brief's five files and the card in the unit's commits, `golden-corpus.json`
  and `derived-nouns-as-if-in-form.json` in `wiring: r3b`. Fix round 2's commits touch one file each: `1e954c4`
  smoke.mjs, `5fec71d` the JS header, `e9bc475` the card. No Swift file changed after the first pass.
- The card matches the diff: smoke at 509, the line counts 173, 2175, 214, 249 and 1186, and the line references I
  checked (`smoke.mjs:1357–1375, :1362`, `HamzaSeatingTests.swift:123, :137, :138, :144`, the audit's six hunks). The
  writer left *Checker found* untouched.

**Checklist, recheck 2** (fix round 2's lines): 19 and 20 (the header's `Called by:` now matches the code and
Swift's `Used by:`, with no history), 21 (the new smoke comment is one line), 25 (18 of 18 caught), 27 and 28 (one
file per commit, all on the list). Nothing found.

**Questions for the owner**, two left:

1. *Needs the owner* 1, how far D17 reaches: wider (built) or fatḥa only. Recommend wider. Neither moves a cell
   today.
2. *Needs the owner* 2, the līn yāʾ: keep يَيْأَسُ on an alif. Recommend keeping the alif.

Recheck 1's question 3 (another fix round, or merge now) is answered: fix round 2 ran.

### Recheck 1, at `468dc89`

*`git status --short` was empty before the first break and is empty after the last. Scratch:
`$TMPDIR/sprint-r3b-checker/r1/`.*

**Verdict: one more one-line test, then it merges.** All three first-pass findings are fixed, and J8 now fails
smoke. I made three new breaks one part over, in both engines. Five of the six are caught. The sixth, N3, passes every
JS check, and Swift catches it. It is the same kind of gap as finding 1, at the last letter instead of inside the
word (finding 4).

| # | how bad | where | what | final state |
|---|---|---|---|---|
| 1 | medium | `smoke.mjs:1366–1367` | The kasra row is in: `seatHamzas('مَجِيءِهِ')` → `مَجِيئِهِ`, the Swift test's input (`3370e17`). J8 re-made now fails it: 506 passed, 1 failed, "and so does a kasra one — got مَجِيءِهِ". | **fixed** |
| 2 | low | `hamza-seating.js:17–21` | `Called by:` names all three conjugators, and the `FUTURE FIX` is gone (`7a56298`, doc lines only). `grep seatHamzas` finds exactly those three callers, each from `conjugate()` and `derivedNoun()`. The owner's question 3 is answered by the fix; it was my recommendation. | **fixed** |
| 3 | low | the card, *Proof*, "Between commits" | It now says smoke is green at `045df49`, and that `export-content --check` and `dump-derived-nouns-as-if-in-form --check` say *Regenerate*. | **fixed** |
| 4 | medium | `smoke.mjs:1368–1370` | **Gate 2: a break nothing catches.** The JS pins only a last hamza with no vowel after a long ī (تَبْرِيء). Break N3 keeps ئ on a last hamza with a ḍamma or fatḥa ending. It leaves smoke at 507 passed and every `--check` up to date. Swift fails it twice: يَجِيءُ in `aCarrierThatRepeatsTheLongVowelIsDropped`, and يَجِيءَ in `aLastHamzaAfterALongIIsBare`. So the twins can drift on this row. يَجِيءُ is the card's own example of the rule. Fix: one smoke check, `seatHamzas('يَجِيءُ')` → `يَجِيءُ`, beside تَبْرِيء, and `يَجِيءَ` too if you want both of Swift's rows. Owner question 1 doesn't affect it, because both readings leave a last hamza bare. | fixed (recheck 2) |
| 5 | low | `hamza-seating.js:18–19` | "the last two for their roots with a hamza radical" reads as if mithāl and nāqiṣ call the pass only for يءس and أدي. They call it on every word (`mithal-conjugator.js:215, :234`, `naqis-conjugator.js:372, :391`), and it changes only those roots' words. Swift's header says "on every word and derived noun they build". Optional: fold the wording into the fix round. | fixed (recheck 2) |

**Breaks, recheck 1.** Each was made alone, run, and then copied back from a saved original, and each time the diff
was checked to be empty.

| # | break | caught by |
|---|---|---|
| J8 | JS `keepsYaSeat` with `&& own !== KASRA` (re-made) | smoke: "and so does a kasra one". **Caught now.** |
| N1 | JS: a wāw seat inside the word is kept too (`carrier === 'ئ' \|\| carrier === 'ؤ'`) | `export-content --check` and `dump-derived-nouns-as-if-in-form --check`: 43 يءس IV cells move (مُوءَس → مُوؤَس, the jussive passive تُوءَسْ → تُوؤَسْ …). Smoke itself doesn't fail. |
| N2 | JS: a sākin yāʾ in front counts as a long ī (the līn case, owner question 2) | smoke: "يَيْأَسُ, not يَيْئَسُ"; `export-content --check` |
| **N3** | **JS: a last hamza with a ḍamma or fatḥa ending keeps ئ** | **nothing: finding 4** |
| N1s | Swift, the same as N1 | `theLongVowelVotesWithItsHaraka` (مُرُوءَة), `everyMithalRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, both corpus-seating tests, `theMithalAuditIsWhatTheEngineMakes`, `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
| N2s | Swift, the same as N2 | `aMarkedLetterIsNotALongVowel`, `yaisaSeatsItsHamza`, `aLastHamzaReadsOnlyTheLetterBeforeIt`, mithāl parity, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`, the mithāl audit |
| N3s | Swift, the same as N3 | `aCarrierThatRepeatsTheLongVowelIsDropped`, `aLastHamzaAfterALongIIsBare` |

7 breaks: 6 caught, 1 not (N3). Every first-pass break other than J8 was caught then, and the fix round changed
neither engine's code, so I didn't re-make them.

**The gates, re-run at `468dc89`.**

- JS smoke: **507 passed, 0 failed** (v1-parity 112). `export-content.mjs --check`: up to date. All five
  `dump-*.mjs --check`: up to date.
- Parity snapshot (my first-pass script): 76,616 lines. **0 changed** against my first-pass after dump, and
  exactly the 8 cells against the base.
- SarfCore: **463 tests in 91 suites** passed, 1 known issue. Every "against the corpus" suite passes, and so does
  `everyCellMatchesTheCorpus`. SarfQuiz: **451 tests in 71 suites**, 1 known issue. App (`agent-app-test.sh`):
  **523 tests in 79 suites**, `TEST SUCCEEDED`. Chart audits (`AWZAN_WRITE_AUDIT=1`): 16 tests in 6 suites, nothing
  rewritten.
- `unit-files.sh <worktree> 5e54cc3`: the same files as the first pass. The fix round's commits touch one file each:
  `3370e17` smoke.mjs, `7a56298` the JS header, `468dc89` the card. The writer left *Checker found* untouched.
- The card matches the diff: smoke at 507, and the line counts 172, 2170, 214, 249 and 1186. Its claim that the
  only lexicon roots with a hamza radical are the 15 mahmūz ones, يءس and أدي, holds (`grep` over `lexicon/roots/`).

**Checklist, recheck 1:** 19 and 20 (the header is consistent now, and it has no history; see finding 5 for one
phrase), 22 (the smoke `CHOICE:` now says "ḍamma or kasra"), 25 (finding 4), 27 and 28 (one file per commit, all on
the list).

**Questions for the owner**, unchanged from the first pass plus one:

1. *Needs the owner* 1, how far D17 reaches: wider (built) or fatḥa only. Recommend wider.
2. *Needs the owner* 2, the līn yāʾ: keep يَيْأَسُ on an alif. Recommend keeping the alif.
3. New: finding 4. Either a second fix round for one smoke check (recommended, a couple of minutes), or merge now
   with N3 named under *Not checked*.

### First pass, at `9ddca56`

*`git status --short` was empty before the first break and is empty after the last.*

**Verdict: one fix, then it merges.** The fix does what D17 asks, in both engines, and only the eight cells move.
One break in the JS goes uncaught (finding 1). It is a one-line test, and what it pins depends on the owner's answer
to *Needs the owner* 1.

#### Findings

| # | how bad | where | what | state |
|---|---|---|---|---|
| 1 | medium | `smoke.mjs:1362–1365` | **Gate 2: a break nothing catches.** Making the JS drop the yāʾ seat for a kasra hamza (`&& own !== KASRA`) leaves smoke at 506 passed and every `--check` up to date. The JS pins the ḍamma case (يَجِيئُونَ) but not the kasra case. Swift pins both (`مَجِيئِهِ` in `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI`), so the twins can drift on this row. Fix: one smoke check, `seatHamzas('مَجِيءِهِ')` → `مَجِيئِهِ`, beside the ḍamma one. If the owner picks fatḥa only, both checks flip instead. | fixed (recheck 1) |
| 2 | low | `hamza-seating.js:17–22` | The header still says "Nothing else calls it and nothing else should". The new `FUTURE FIX` two lines below says two more conjugators call it. So the file contradicts itself. The file is on the brief's list, and fixing the `Called by:` line is a one-line doc change (checklist 19). The card lists this as a choice to veto. I'd fix it now and drop the `FUTURE FIX`. | fixed (recheck 1) |
| 3 | low | the card, *Proof*, "Between commits" | "The JS commit `045df49` is green by itself" is true for smoke only. At `045df49`, `export-content.mjs --check` and `dump-derived-nouns-as-if-in-form.mjs --check` both say *Regenerate*. That is expected, because the brief puts the corpus in the `wiring:` commit, but the line should say "smoke is green". | fixed (recheck 1) |

#### The gates, re-run

- **JS smoke:** 506 passed, 0 failed. **`export-content.mjs --check`:** up to date (56,162 words, roots.json
  `sha256:893a17…`). **All five `dump-*.mjs --check`:** up to date.
- **Parity snapshot, my own:** the base's `web-prototype` came from `git archive 5e54cc3`, and both dumps are in
  `$TMPDIR/sprint-r3b-checker/`. **76,616 lines** on both sides. The diff is **exactly the card's eight lines**: six
  `WORD يءس I amr` cells and two `DERV يءس IV/X masdar`. Meanings are unchanged. A scan of the new dump finds only two
  other hamzas after a long ī, تَبْرِيء and تَهْنِيء, both final and bare, as before.
- **Corpus and fixture, compared value by value:** the corpus moves in 8 values (the six commands and the IV and X
  masdars), and `derived-nouns-as-if-in-form.json` in 2 (IV and X masdar). Nothing else changes.
- **SarfCore:** 463 tests in 91 suites passed, with 1 known issue. Every parity suite passes, and so does
  `everyCellMatchesTheCorpus`. **SarfQuiz:** 451 tests in 71 suites, 1 known issue. **App**
  (`agent-app-test.sh`): 523 tests in 79 suites, `TEST SUCCEEDED`.
- **Chart audits:** `AWZAN_WRITE_AUDIT=1 … --filter ChartAuditTests` gave 16 tests in 6 suites and rewrote nothing.
  The committed audits are what the engines write.
- **Unit files** (`unit-files.sh <worktree> 5e54cc3`): the unit's commits touch `hamza-seating.js`, `smoke.mjs`,
  `HamzaSeating.swift`, `HamzaSeatingTests.swift`, `mithal-charts.md` and the card. `wiring: r3b` touches
  `golden-corpus.json` and `derived-nouns-as-if-in-form.json`. That matches the brief. The one extra file is a
  generated fixture. It went in the `wiring:` commit, and the card says so (*Needs the owner* 3). `roots.json`,
  the lexicon and `KNOWN_CONJUGATION_ERRORS.md` are untouched. That doc doesn't name these cells.
- **Swift rows against the JS:** I ran every input in the three new Swift tests, and the يَيْأَسُ control, through
  the JS `seatHamzas`. All 15 match.

#### Deliberate breaks

Each break was made alone, run, then copied back from a saved original, and the diff was checked empty.

| # | break | caught by |
|---|---|---|
| J1 | JS `keepsYaSeat = false` (the fix undone) | smoke: اِيئَسْ, إِيئَاس, the ḍamma check; `export-content --check` |
| J2 | JS drop `!isFinal` | smoke: تَبْرِيء; `export-content --check` |
| J3 | JS add `&& own === FATHA` | smoke: the ḍamma check |
| J4 | JS `carrier !== BARE` (keep any seat inside the word) | smoke: سءل VI تَسَاءَلَ; `export-content --check` |
| J5 | JS inverted, `&& isFinal` | smoke: 4 checks; `export-content --check` |
| J6 | JS `isFinal = i === parts.length - 2` | smoke: 8+ seating checks; `export-content --check` |
| J7 | JS rule 1 reads `false` for `isFinal` | smoke: قرأ muḍāriʿ, "a final hamza reads only what is BEHIND it"; `export-content --check` |
| **J8** | **JS add `&& own !== KASRA`** | **nothing: finding 1** |
| S1 | Swift `keepsYaSeat = false` | `aHamzaInsideTheWordKeepsItsYaSeatAfterALongI`, `aDammaOrKasra…`, the two corpus-seating tests, `everyMithalRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `theMithalAuditIsWhatTheEngineMakes`, `aTypeOnItsEngineGivesTheMadeUpRootsNoun` |
| S2 | Swift drop `!isLast` | `aLastHamzaAfterALongIIsBare`, `aCarrierThatRepeatsTheLongVowelIsDropped`, `everyDerivedNounIsAlreadySeated`, mahmūz parity and audit |
| S3 | Swift add `&& own == .vowel(.fatha)` | `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI` |
| S4 | Swift `carrier != bare` | `aCarrierThatRepeatsTheLongVowelIsDropped`, `theLongVowelVotesWithItsHaraka`, mahmūz and mithāl parity |
| S5 | Swift inverted, `&& isLast` | 4 `LongVowelInFrontTests`, mahmūz and mithāl parity, both corpus-seating tests |
| S6 | Swift `isLast = index == parts.count - 2` | 12+ tests, 38 issues |
| S7 | Swift rule 1 `if false` for `isLast` | `aLastHamzaReadsOnlyTheLetterBeforeIt`, `aFinalHamzaReadsOnlyWhatIsBehindIt`, mahmūz parity and audit |
| S8 | Swift add `&& own != .vowel(.kasra)` | `aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI` |
| D1 | corpus: the 2ms command back to اِيءَسْ | `everyMithalRootFormMatchesTheCorpus`, `everyCellMatchesTheCorpus`, `everyChartWordIsAlreadySeated`; `export-content --check` |
| D2 | as-if fixture: IV masdar back to إِيءَاس | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`; `dump-derived-nouns-as-if-in-form --check` |
| D3 | mithāl audit: X masdar back to اِسْتِيءَاس | `theMithalAuditIsWhatTheEngineMakes` |

19 breaks: 18 caught, 1 not (J8).

#### Checklist, item by item

- **Checked, nothing found:** 1, 2, 3 and 4 (no default, no nil stand-in; `keepsYaSeat` is read beside the shape
  test, which is what says the letter in front is a long ī). 6 (no authored data touched). 7, 8 and 10 (one
  condition, no walker; the table alternative is on the card as a choice). 9. 11 (173, 214 and 249 lines). 14 (the
  Swift line is a literal port of the JS line). 16 (`isFinal` in JS and `isLast` in Swift each follow their own
  file's existing words, "FINAL" and "Last in the word"). 18. 21 (each `CHOICE:` is two lines). 22 (`CHOICE:` in both
  engines and both test files, rows on the card). 23. 24. 26 (no dump in the repo). 27 to 30 (generated files only
  through their generators: every `--check` is up to date, and the audit rewrite is a no-op).
- **Checked, finding:** 19 and 20 (finding 2: the JS `Called by:` contradicts itself). 25 (finding 1).
- **Not applicable:** 5, 12, 13, 15, 17, 31, 32.

#### Against the spec and D17

The eight new spellings are D17's own examples: اِيئَسْ and إِيئَاس, with اِيئَسَا، اِيئَسُوا، اِيئَسِي، اِيئَسْنَ and
اِسْتِيئَاس by the same rule. The wider reading (any vowel, not only fatḥa) goes further than D17's words. It
changes no cell today, and it matches the usual school rule for a medial hamza after a sākin yāʾ (مَجِيئِه،
بَرِيئُون). Side note for *Needs the owner* 2: that same school rule is what gives هَيْئَة and would give يَيْئَسُ.
So answering "wider" to 1 and "keep the alif" to 2 means following the handouts after a long ī and the
dictionaries after a līn yāʾ. That is defensible, because D17 names only the long ī, but it is a mixed stance.
`KNOWN_CONJUGATION_ERRORS.md` never listed these cells, so it doesn't need to change.

**Not checked:** the spellings against a paper chart. I didn't drive the app either: no screen changed, and the app
tests pass.

## Wiring

`wiring: r3b` (`9b35a91`), generated files only, both from their generators:

```diff
--- a/ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json
+++ b/ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json
@@ -3774 +3774 @@
-        {"tense":"amr","voice":"malum","mood":null,"words":{"2ms":"اِيءَسْ","2md":"اِيءَسَا","2mp":"اِيءَسُوا","2fs":"اِيءَسِي","2fd":"اِيءَسَا","2fp":"اِيءَسْنَ"}}
+        {"tense":"amr","voice":"malum","mood":null,"words":{"2ms":"اِيئَسْ","2md":"اِيئَسَا","2mp":"اِيئَسُوا","2fs":"اِيئَسِي","2fd":"اِيئَسَا","2fp":"اِيئَسْنَ"}}
@@ -3787 +3787 @@
-      "IV":{"citation":"أَيْأَسَ يُوئِسُ","derived":{"ismFail":"مُوئِس","ismMaful":"مُوءَس","masdar":"إِيءَاس"},"charts":[
+      "IV":{"citation":"أَيْأَسَ يُوئِسُ","derived":{"ismFail":"مُوئِس","ismMaful":"مُوءَس","masdar":"إِيئَاس"},"charts":[
@@ -3798 +3798 @@
-      "X":{"citation":"اِسْتَيْأَسَ يَسْتَيْئِسُ","derived":{"ismFail":"مُسْتَيْئِس","ismMaful":null,"masdar":"اِسْتِيءَاس"},"charts":[
+      "X":{"citation":"اِسْتَيْأَسَ يَسْتَيْئِسُ","derived":{"ismFail":"مُسْتَيْئِس","ismMaful":null,"masdar":"اِسْتِيئَاس"},"charts":[
```

`ios/Packages/SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json`, line 91 (يءس's row, 877 characters, one
line), two values:

```diff
-"IV":{…,"masdar":"إِيءَاس"}   …   "X":{…,"masdar":"اِسْتِيءَاس"}
+"IV":{…,"masdar":"إِيئَاس"}   …   "X":{…,"masdar":"اِسْتِيئَاس"}
```

## Leaves for later

- The two owner questions above (1 and 2). If either goes the other way, it is a one-line change in each engine.
  "Fatḥa only" flips the ḍamma and kasra checks in both suites and moves no cell. The sākin-yāʾ one needs a
  regeneration and would also turn smoke.mjs's يَيْأَسُ control around.
- The smoke count (511) in `CLAUDE.md` and `docs/max/BRIEF.md`, at merge.
- No `FUTURE FIX` is left by this unit: the one first logged (`stale callers`) was fixed in fix round 1.
- *From the checker, recheck 4 (finding 7):* r3a's ā and ū drop at the last letter needs three test rows. They are
  `seatHamzas('جَاءَ')` → `جَاءَ` and `seatHamzas('يَسُوءُ')` → `يَسُوءُ` in smoke.mjs, and the يَسُوءُ row in Swift's
  `aCarrierThatRepeatsTheLongVowelIsDropped`. They are due before a hamzated ajwaf root (جاء، ساء) runs the pass.
