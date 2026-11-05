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
| `Tests/SarfCoreTests/HamzaSeatingTests.swift` (new, 209 lines) | 18 tests in 6 suites: the steps one suite each, reading the marks, and the corpus | — |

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

The third row has no `CHOICE:` comment, because a name has nowhere to carry one. Every other row has one in the code.

## Proof

- **SarfCore** `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites** before. After:
  **268 tests in 57 suites**, all pass, with 1 known issue (the one `CorpusComparisonTests` expects through
  `withKnownIssue`).
- **SarfQuiz** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **86 tests in 14 suites** pass, with 1
  known issue (the one `FixtureTests` expects).
- **App** `ios/tools/agent-app-test.sh <worktree>`: **110 tests in 9 suites** passed, `TEST SUCCEEDED`. That was run
  once on the code before its last comment edits, and again at `69df546`, the committed code: 110 tests in 9 suites,
  `TEST SUCCEEDED`, exit 0.
- **Against the JS.** Every (input, expected) pair in the test file, 48 in all, was run through the JS `seatHamzas`
  by `$TMPDIR/sprint-r3a/crosscheck.mjs`, with 0 differing. That is 34 typed pairs and 14 built ones (both mark
  orders, the decomposed alif, and five carriers in two positions).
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

**Not checked:** no engine calls the pass yet. So it is proved against the JS on typed words, and against the corpus
by idempotence only. Nothing here seats an unseated word that an engine built; R3's parity test does that. The JS was
not touched, so `smoke.mjs`, `export-content.mjs --check` and a parity snapshot were not run. The app was not driven:
nothing in it changed.

## Checker found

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
