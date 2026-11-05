# r3a · hamza seating, the pass that puts each hamza on its carrier

*Branch `u/r3a` · base `c812716` · kind: Engine · merged at `<commit>` (I fill this in at merge)*

## What it is

`HamzaSeating.seatHamzas(_:)`, ported from `hamza-seating.js`. It is the pass over a finished word that puts each
hamza on its carrier: أ, إ, ؤ, ئ, or bare ء. It is not an engine and not a verb type, so there is no engine switch and
no chart audit. The mahmūz, mithāl and nāqiṣ engines will each call it, in their own order beside `Templates.norm`.
Nothing calls it yet.

## Picture

```
 MahmuzConjugator   norm(seatHamzas(word))                          (not built: R3)
 MithalConjugator   seatHamzas(unmarkMaddLetters(norm(word)))       (not built)
 NaqisConjugator    seatHamzas(naqisWeakLetterSwap(norm(word)))     (not built)
        │            the same order for each engine's derived nouns
        ▼
 HamzaSeating.seatHamzas(String) -> String          no normalising inside
   ArabicText.clusters(word) → [[Unicode.Scalar]]   every carrier read as bare ء
   ├─ two hamzas    vowelled hamza + sākin hamza → the first's long vowel      أَءْخُذُ → أَاخُذُ
   ├─ the seat      stronger of own and the letter in front: kasra ئ > ḍamma ؤ > fatḥa أ > sukūn ء
   │                  first letter: always an alif (أ, إ for kasra)
   │                  last letter: only the letter in front votes                 يَقْرَأُ
   │                  a long vowel in front votes as its ḥaraka; a carrier that repeats it → bare  جَاءَ
   └─ the madd      أ + fatḥa + ا → آ, over the joined scalars                    أَاخُذُ → آخُذُ

   haraka(of:) → Vocalization  .vowel(h) · .sukun · .unmarked    (the JS's FATHA · DAMMA · KASRA · SUKUN · '')
   tables       carriers · harakaMarks · seat(for:) · strength(of:) · longVowels · lengthensTo · carrierShape
```

## Builds on

`ArabicText.clusters(_:)`, `Mark` (`fatha`, `sukun`), `Haraka`, and `Vocalization` from `GrammarTypes.swift`. The
tests use `GoldenCorpus`, `CorpusBlock` and `resource(_:)`.

## Files

| file | owns | used by |
|---|---|---|
| `Sources/SarfCore/Conjugation/Engines/HamzaSeating.swift` (new, 210 lines) | `HamzaSeating.seatHamzas(_:)`, internal, and its private tables and cluster readers | the mahmūz, mithāl and nāqiṣ engines, none built yet |
| `Tests/SarfCoreTests/HamzaSeatingTests.swift` (new, 219 lines) | 19 tests in 6 suites: the steps one suite each, reading the marks, and the corpus | — |

All paths are under `ios/Packages/SarfCore/`. No shared file changed, so there is no `wiring:` commit.

## Read these first

1. **`HamzaSeating.seatHamzas(_:)`**. The JS's three loops, in its order, each with its examples. Read it beside
   `hamza-seating.js:116–165`.
2. **`HamzaSeating.haraka(of:)`**. It searches the marks rather than reading the last one, because shadda and kasra
   come in either order. It returns a `Vocalization`, which is the first choice below.
3. **The madd loop at the end of `seatHamzas`**. A scalar scan for `[أ, fatḥa, ا]`. It replaces the JS's
   `replaceAll`, and it is why the pass never matches a `String`.
4. **`ReadingTheMarksTests.aHamzaSpelledAsAlifWithHamzaAboveIsNotRead`**. The canonical-equivalence trap, pinned.
   It is the one test that catches a madd done with `String` or `Character` matching.
5. **`HamzaSeatingCorpusTests`**. The smoke.mjs invariant, ported.

## For this kind of unit

- **Engine:** there is no audit. Hamza seating is not a verb type and has no chart of its own, as the brief says. In
  `KNOWN_CONJUGATION_ERRORS.md`, this is the pass behind §1.1, which is fixed: يءس seated, 197 cells, and أدي, 86
  cells. Its guard, "every word every engine produces must already be seated", is ported as
  `everyChartWordIsAlreadySeated`. No recorded decision in that file is about the seating.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A cluster's ḥaraka is read as a `Vocalization`: `.unmarked` where the JS has `''`. So `seat(for:)` and `strength(of:)` are switches with a row for every case, nothing written included. | raw `Unicode.Scalar?`, the way `Templates.unmarkMaddLetters` reads marks, with `?? 0` and `?? bare` for no ḥaraka, as the JS does | no | `HamzaSeating.haraka(of:)` |
| `seatHamzas` takes and returns `String`. The JS's "null in, null out" has no caller, so an engine with no word just doesn't call it. | `String?` → `String?`, as the JS does | yes: R3, mithāl, nāqiṣ | `HamzaSeating.seatHamzas(_:)` |
| The JS name `seatHamzas` is kept, under a `HamzaSeating` enum that works like `Templates` | `HamzaSeating.seat(_:)` | yes: the same three | `HamzaSeating.swift` |
| The corpus check compares the pass's output as it is, not after NFC as smoke.mjs does, and it checks the derived nouns too | chart words only, after NFC | no | `HamzaSeatingCorpusTests` |
| A hamza spelled ا + hamza-above (U+0627 U+0654) is not read as a hamza, as in the JS, and a test pins that | read it as أ, which no engine needs: they all write U+0623 | no | `aHamzaSpelledAsAlifWithHamzaAboveIsNotRead` |
| `Used by:` on `HamzaSeating` and `seatHamzas` names the three engines that will call the pass, though none is built yet. `Templates.unmarkMaddLetters` already does the same with "Used by: MithalConjugator". | name only `HamzaSeatingTests` until an engine calls it, and let each engine unit add itself | no | `HamzaSeating.swift`, lines 13 and 24 |

The third row has no `CHOICE:` comment, because a name has nowhere to carry one. The last has none because it follows
what `Templates` already does. Every other row has one in the code.

## Proof

- **SarfCore** `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites** before. After
  the fix round: **269 tests in 57 suites**, all pass, with 1 known issue (the one `CorpusComparisonTests` expects
  through `withKnownIssue`). The first round had 268; the fix round added `nothingWrittenIsAsWeakAsASukun`.
- **SarfQuiz** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **86 tests in 14 suites** pass, with 1
  known issue (the one `FixtureTests` expects).
- **App** `ios/tools/agent-app-test.sh <worktree>`: **110 tests in 9 suites** passed, `TEST SUCCEEDED`. That was run
  once on the code before its last comment edits, and again at `69df546`, the committed code: 110 tests in 9 suites,
  `TEST SUCCEEDED`, exit 0. After the fix round, at `7cd8787`: the same, 110 tests in 9 suites, `TEST SUCCEEDED`,
  exit 0.
- **Against the JS.** Every (input, expected) pair in the test file, 53 in all, was run through the JS `seatHamzas`
  by `$TMPDIR/sprint-r3a/crosscheck.mjs`, with 0 differing. That is 39 typed pairs and 14 built ones (both mark
  orders, the decomposed alif, and five carriers in two positions). The fix round added five typed pairs: `يَسْءلُ`,
  `رَءس`, `بءَل`, `شَيْء` and the header's `يَءْخُذُ` → `يَأْخُذُ`.
- **The corpus numbers** were counted again by the JS `seatHamzas` over `golden-corpus.json`
  (`$TMPDIR/sprint-r3a/probe.mjs`): 54,566 chart words, 9,074 of them with a hamza letter, and 1,490 derived nouns.
  None changed, either as returned or after NFC.
- **Deliberate breaks**, made by me one at a time and put back by script (`$TMPDIR/sprint-r3a/breaks.py`). Each run
  covered the six new suites.

  | # | break | caught by |
  |---|---|---|
  | 1 | kasra seats on ؤ | 8 tests, among them `theStrongerHarakaPicksTheCarrier`, `aStrongerOwnVowelKeepsItsSeat` and both corpus tests |
  | 2 | kasra and ḍamma strengths swapped | `theStrongerHarakaPicksTheCarrier`, `theHarakaIsFoundInEitherOrderOfMarks`, both corpus tests |
  | 3 | a last hamza votes with its own ḥaraka | `aLastHamzaReadsOnlyTheLetterBeforeIt`, `everyChartWordIsAlreadySeated` |
  | 4 | a first hamza always on أ | `aFirstHamzaIsAlwaysOnAnAlif`, `aSakinHamzaAfter…`, `everyCarrierIsReadAsAHamza`, `everyDerivedNounIsAlreadySeated` |
  | 5 | a carrier that repeats a long vowel kept | `aCarrierThatRepeatsTheLongVowelIsDropped`, `theLongVowelVotesWithItsHaraka`, both corpus tests |
  | 6 | the madd never contracts | `hamzaWithFathaThenAlifIsWrittenAsMadd`, `aSakinHamzaAfter…` |
  | 7 | two hamzas: the second need not be sākin | `aVowelledSecondHamzaKeepsItsSeat`, `everyChartWordIsAlreadySeated` |
  | 8 | two hamzas: the first need not be a hamza | `aSukunNeverWins`, `aLastHamzaReadsOnlyTheLetterBeforeIt`, both corpus tests |
  | 9 | the ḥaraka read from the last mark only | `theHarakaIsFoundInEitherOrderOfMarks`, both corpus tests |
  | 10 | a marked ا, و or ي counted as a long vowel | `aMarkedLetterIsNotALongVowel`, `theStrongerHarakaPicksTheCarrier`, `anotherSeatBeforeAnAlifStaysApart`, both corpus tests |
  | 11 | ḍamma lengthens to ي | `aSakinHamzaAfterAVowelledOneBecomesTheLongVowelOfItsHaraka` |
  | 12 | ئ dropped from the carriers | `everyCarrierIsReadAsAHamza` |
  | 13 | the madd by Foundation's `replacingOccurrences` | `aHamzaSpelledAsAlifWithHamzaAboveIsNotRead` |
  | 14 | the madd by `Character` matching | `aHamzaSpelledAsAlifWithHamzaAboveIsNotRead` |
  | 15 | ؤ drawn on a yāʾ | `aCarrierThatRepeatsTheLongVowelIsDropped`, `theLongVowelVotesWithItsHaraka`, both corpus tests |
  | 16 | sukūn not read as a ḥaraka | `aSakinHamzaAfterAVowelledOneBecomesTheLongVowelOfItsHaraka` |
  | 17 | a long vowel in front gets no vote | `theLongVowelVotesWithItsHaraka`, both corpus tests |
  | 18 | the seat compares with `>`, not `>=` | **nothing, and nothing can.** On a tie, both sides have the same ḥaraka, so they ask for the same carrier. |
  | 19 | the opening reset to bare dropped | **nothing, and nothing can.** The seat step writes every hamza's carrier again. |

  Breaks 18 and 19 change no output for any input. Both lines are kept because the port is literal. Five breaks
  are caught by one typed test and not by the corpus: 11, 12, 13, 14 and 16. The corpus words are already seated and
  in NFC. So none holds two unmerged hamzas or a decomposed أ, and a hamza on a carrier the pass no longer knows is
  just left as it was.

- **The fix round's breaks.** The checker's breaks 2, 3 and 4, made again one at a time and put back by
  `$TMPDIR/sprint-r3a/breaks-fix.py`. Each run covered the five typed suites only, leaving the corpus out, to show a
  typed test now catches each one. `git status` was the same before and after.

  | # | break | caught by |
  |---|---|---|
  | 2 | `seat(for:)`: a sukūn asks for أ | `aLastHamzaReadsOnlyTheLetterBeforeIt` (`شَيْء`) |
  | 3 | `seat(for:)`: nothing written asks for أ | `nothingWrittenIsAsWeakAsASukun` (`يَسْءلُ`) |
  | 4 | `strength(of:)`: nothing written as strong as a ḍamma | `nothingWrittenIsAsWeakAsASukun` (`رَءس`, `بءَل`) |

**Not checked:** no engine calls the pass yet. So it is proved against the JS on typed words, and against the corpus
by idempotence only. Nothing here seats an unseated word that an engine built; R3's parity test does that. The JS was
not touched, so `smoke.mjs`, `export-content.mjs --check` and a parity snapshot were not run. The app was not driven:
nothing in it changed.

## Checker found

*Checked at `5c61a29` against base `c812716`, then again at `33ffe48` after the fix round. Both times `git status
--short` was empty before the first break and empty after the last.*

**Findings**

| # | severity | finding | state |
|---|---|---|---|
| 1 | medium | **No test pins the "nothing written" rows** of `seat(for:)` and `strength(of:)`. Breaks 3 and 4 below pass every test, so gate 2 is not met. These are the rows the first choice on this card is about. The corpus can't reach them, because every hamza in it has a mark, or is decided by the letter in front. The JS gives these, for typed words: `يَسْءلُ` → `يَسْءلُ` (its own nothing against a sukūn: bare), `رَءس` → `رَأس` (nothing against a fatḥa in front), `بءَل` → `بأَل` (its own fatḥa against nothing in front). Those three pairs catch both breaks. | **fixed** in `7cd8787`. `nothingWrittenIsAsWeakAsASukun` holds the three pairs. I made breaks 3 and 4 again, and both fail it now (second pass below). |
| 2 | low | **One worked example in the JS header is not tested:** `يَ + ءْخُذُ → يَأْخُذُ` (header lines 5 and 11). The brief asks for every one. `رَءْس → رَأْس` covers the same row, and the JS gives `يَأْخُذُ`. | **fixed** in `7cd8787`. `يَءْخُذُ` → `يَأْخُذُ` is in `aSukunNeverWins`, and the JS gives the same. |
| 3 | low | **`Used by:` names callers that don't exist yet.** On `HamzaSeating` and `seatHamzas` it lists three conjugators, none built. Today only `HamzaSeatingTests` calls the pass. `Templates.unmarkMaddLetters` already does the same ("Used by: MithalConjugator"), and the card says nothing calls it yet, so this may be the house convention. The owner decides. | **answered.** The code is unchanged, and the choice is now the last row under *Choices to veto*, so the owner decides it there. The precedent is real: `Templates.swift:101` has "Used by: MithalConjugator", and no `MithalConjugator` exists yet. |

**Second pass, at `33ffe48`**

- **What changed:** `7cd8787` adds 10 lines to `HamzaSeatingTests.swift`: the test `nothingWrittenIsAsWeakAsASukun`,
  plus `يَءْخُذُ` in `aSukunNeverWins` and `شَيْء` in `aLastHamzaReadsOnlyTheLetterBeforeIt`. `33ffe48` is the card.
  `HamzaSeating.swift` is the same as at the first pass.
- **Against the JS:** I ran the five new pairs through the JS `seatHamzas`, and none differ. Then my script read every
  `seated("…") == scalars("…")` pair from the test file, 39 in all, and ran each through the JS. None differ.
- **The breaks nothing caught, made again.** One at a time, each in the five typed suites and then the corpus suite.
  Each time I put the file back from `HEAD`, and `git status --short` was empty.

  | # | break | typed suites | corpus suite |
  |---|---|---|---|
  | 3 | `seat(for:)`: nothing written asks for أ | fails `nothingWrittenIsAsWeakAsASukun`, 1 issue (`يَسْءلُ`) | passes |
  | 4 | `strength(of:)`: nothing written is as strong as a ḍamma | fails `nothingWrittenIsAsWeakAsASukun`, 2 issues (`رَءس`, `بءَل`) | passes |
  | 2 | `seat(for:)`: a sukūn asks for أ (caught before, by the corpus only) | fails `aLastHamzaReadsOnlyTheLetterBeforeIt` (`شَيْء`) | fails `everyDerivedNounIsAlreadySeated` |

  Break 20 (the opening reset dropped) still changes no output, so no test can catch it. Every other break fails a
  test now, so **gate 2 is met**.
- **The gates, re-run:** SarfCore has 269 tests in 57 suites, all passing, with 1 known issue. SarfQuiz has 86 tests
  in 14 suites, all passing, with 1 known issue. `agent-app-test.sh` ran 110 tests in 9 suites on Awzan Agents:
  `TEST SUCCEEDED`, exit 0. Gate 4 still does not apply. Gate 6: `unit-files.sh` lists the same three files, and
  there is no `wiring:` commit.
- **The card matches the diff:** 19 tests in 6 suites, 219 lines, 269 tests in all, and the fix round's break table
  is the same as mine.
- **Checklist, for the new lines:** items 20, 21 and 24 hold. The new test's doc comment is one plain sentence, and
  each inline note is one short line.

**Final state:** findings 1 and 2 are fixed, and finding 3 is answered. Nothing is open. Gates 1, 2, 3 and 6 pass,
and gate 4 does not apply.

**The gates, re-run by me (first pass)**

- **SarfCore:** 268 tests in 57 suites pass, with 1 known issue. That is the 250 from before plus the 18 new tests, in
  6 new suites.
- **SarfQuiz:** 86 tests in 14 suites pass, with 1 known issue.
- **App** (`agent-app-test.sh`): 110 tests in 9 suites, `TEST SUCCEEDED`, exit 0.
- **Against the JS**, with my own script: the test file's 34 `seated("…") == scalars("…")` pairs, plus 15 built ones
  (five carriers in two positions, both mark orders, the decomposed alif, the empty word). I ran all 49 through the
  JS `seatHamzas`, and none differ. The Swift literals are the same scalars the JS uses: ء U+0621, آ U+0622, أ U+0623,
  ؤ U+0624, إ U+0625, ئ U+0626.
- **The corpus**, counted by my own script with the JS pass: 54,566 chart words, 9,074 of them with a hamza, and
  1,490 derived nouns. None changes, either as returned or after NFC, and every word is already in NFC. The card's
  numbers hold.
- **Gate 4** does not apply: no JS file changed, so I ran neither the smoke tests nor `export-content.mjs --check`,
  and took no parity snapshot.

**Gate 2: the deliberate breaks (first pass).** There were 22, made one at a time. After each, I ran the six new suites and put
the file back from `HEAD`, and `git diff` was clean every time. Nothing outside these two files uses the pass.

| # | break | caught by |
|---|---|---|
| 1 | `harakaMarks`: a ḍamma read as a fatḥa | `aSakinHamzaAfter…`, `theStrongerHarakaPicksTheCarrier`, `anotherSeatBeforeAnAlifStaysApart`, both corpus tests |
| 2 | `seat(for:)`: a sukūn asks for أ | only `everyDerivedNounIsAlreadySeated`. No typed word has a sākin hamza after a sākin letter (شَيْء). Now a typed test catches it too: see the second pass |
| 3 | `seat(for:)`: nothing written asks for أ | **nothing** (finding 1, fixed: see the second pass) |
| 4 | `strength(of:)`: nothing written is as strong as a ḍamma | **nothing** (finding 1, fixed: see the second pass) |
| 5 | `strength(of:)`: a fatḥa is as weak as a sukūn | `aSukunNeverWins`, both corpus tests |
| 6 | two hamzas: the second need not be sākin | `aVowelledSecondHamzaKeepsItsSeat`, `everyChartWordIsAlreadySeated` |
| 7 | two hamzas: a kasra lengthens to ى | `aSakinHamzaAfter…` |
| 8 | first letter: إ and أ swapped | 7 tests, including `aFirstHamzaIsAlwaysOnAnAlif` and both corpus tests |
| 9 | last letter: `count - 2` instead of `count - 1` | 9 tests, including `aLastHamzaReadsOnlyTheLetterBeforeIt` and both corpus tests |
| 10 | `longVowels`: و read as a long fatḥa | `aCarrierThatRepeatsTheLongVowelIsDropped`, `theLongVowelVotesWithItsHaraka`, both corpus tests |
| 11 | `carrierShape`: ئ drawn on ى | `aCarrierThatRepeatsTheLongVowelIsDropped`, both corpus tests |
| 12 | `carriers`: ؤ dropped | `everyCarrierIsReadAsAHamza` |
| 13 | the madd matches a ḍamma, not a fatḥa | `hamzaWithFathaThenAlifIsWrittenAsMadd`, `aSakinHamzaAfter…` |
| 14 | the madd keeps the alif after آ | the same two |
| 15 | the seat drops the hamza's first mark | 16 of the 18 |
| 16 | the weaker ḥaraka wins | 11 tests, including both corpus tests |
| 17 | `longLetter(of:)` answers for any letter | both corpus tests |
| 18 | `haraka(of:)` reads only the first mark | `theHarakaIsFoundInEitherOrderOfMarks` |
| 19 | the madd done by `Character` matching, as a scan over `Array(String)` | `aHamzaSpelledAsAlifWithHamzaAboveIsNotRead` |
| 20 | the opening reset to bare dropped | nothing, and nothing can, as the writer says. Between the reset and the seat, only `isHamza` reads a hamza's first scalar, and it is true for every carrier. Then every carrier is written again |
| 21 | two hamzas: the first need not be a hamza | `aLastHamzaReadsOnlyTheLetterBeforeIt`, `aSukunNeverWins`, both corpus tests |
| 22 | a long vowel in front gets no vote | `theLongVowelVotesWithItsHaraka`, both corpus tests |

My first try at 19 used the standard library's `replacing(_:with:)`. It did not build, because that needs macOS 13,
so I wrote the scan above instead. I agree that the writer's break 18 (`>` instead of `>=`) changes nothing. Two
different ḥarakāt tie only as a sukūn against nothing written, and both seat the hamza bare.

**Gate 6**

- **The files:** `unit-files.sh` lists `HamzaSeating.swift`, `HamzaSeatingTests.swift` and this card. There is no
  `wiring:` commit. That matches the brief's list.
- **Against the JS, step by step:** the reset to bare, the two hamzas, the seat (with the first and last positions
  and the long vowel in front), then the madd. Same order, same conditions. The only differences are the three
  choices on the card: a `String` instead of a `String?`, `.unmarked` for `''`, and the tables as switches. Both
  split clusters the same way (`PORT_INVENTORY` §1.1).
- **Against the brief:** the pass works over scalars and splits words with `ArabicText.clusters`. It keeps the JS's
  single function, with no switch and no audit. The tests cover every header example but one (finding 2), and the
  smoke.mjs check over every group.
- **The checklist:** I checked items 1, 2, 4, 7–12, 14, 16 and 18–31; item 25 is finding 1. Items 3, 5, 6, 13, 15 and
  17 don't apply: there is no precondition, verb type, authored data, view state, plan or stored name.
  - 1 and 2: `.unmarked` means a letter with nothing written on it, which is what `Vocalization` says.
    `seat(for: .unmarked)` → bare is the JS's own `?? BARE`, not an invented default.
  - 7 and 14: `isHamza`, `longVowel(of:)` and `longLetter(of:)` each wrap one lookup. They are the JS's own helpers,
    ported literally.
  - 20: the source never mentions the JS. The tests name the JS and smoke.mjs only as where expected values came
    from.
  - 22: both code choices and both test choices have a `CHOICE:` comment. The naming row has none, as the card says.
- **The card matches the diff:** the files and line counts, 18 tests in 6 suites, the corpus counts, no wiring, and
  the choices.

## Wiring

None. No shared file changed, so there is no `wiring:` commit.

## Leaves for later

- **Each engine's order** around the pass, from the JS:
  - mahmūz: `norm(seatHamzas(x))`
  - mithāl: `seatHamzas(unmarkMaddLetters(norm(x)))`
  - nāqiṣ: `seatHamzas(naqisWeakLetterSwap(norm(x)))`

  In mithāl and nāqiṣ, the pass's output is the finished word, unnormalised. The corpus test shows the pass keeps an
  NFC word NFC.
- **The JS header is out of date.** It says "Called by: MahmuzConjugator … Nothing else calls it". Mithāl and nāqiṣ
  call it too (`mithal-conjugator.js:215`, `:234`; `naqis-conjugator.js:372`, `:391`). The JS is not this unit's, so it
  is unchanged.
- No `FUTURE FIX` added.
