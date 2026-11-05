# prep-engines · what the engine agents share, so none edits another's file

*Branch `u/prep-engines` · merged into `max` at `<commit>` · kind: Prep*

## What it is

Three things the muḍāʿaf, ajwaf, mahmūz, mithāl and nāqiṣ engine agents would otherwise each write, or edit in the
same file. A test-only corpus comparison any engine's parity test calls for its own group. A test-only way to run an
engine before the app uses it. And the verb-ending classes and the mood-bearing slots, ported from `vocabulary.js`
into `SharedGrammar.swift`. No engine code.

## Picture

```
 an engine's parity test            SalimParityTests        WithEngineTests · CorpusComparisonTests
        │                                  │                               │
        ├─ ConjugationService.withEngine(engine, for: group, corpus:)  ◀───┤        (test target only)
        │     └─ ConjugationService(conjugators:)   checks every group against engineBacking
        │           group under test   →  the engine given
        │           .engine  (sālim)   →  ConjugationService.engines[g]
        │           .corpus            →  CorpusConjugator(corpus)
        │           .unbuilt (lafīf)   →  nothing
        │
        └─ CorpusComparison.compareEveryRootForm(of: group, service:, lexicon:, corpus:)  ◀── SalimParityTests (roots)
              └─ compare(block, label, word:, noun:, citation:)                          ◀── SalimParityTests (patterns)
                    →  blocks · words · nouns · citations · problems

 SharedGrammar.swift (SarfCore, internal)
   PronounSlot.madiEndingClass         → MadiEndingClass    .sakin | .mutaharrik   ◀── muḍāʿaf, ajwaf: the past stem
   PronounSlot.mudariEndingClass       → MudariEndingClass  .murab | .mabni        ◀── muḍāʿaf: present and command stem
                                                                                   ◀── parse card iʿrāb row (needs public)
   PronounSlot.marksMoodOnLastRadical  → Bool   true for 3ms 3fs 2ms 1s 1p         ◀── nāqiṣ: naṣb fatḥa, jazm drop
```

## Builds on

`ConjugationService.init(conjugators:)`, `ConjugationService.engines`, `engineBacking(for:)`, `CorpusConjugator`,
`GoldenCorpus` / `CorpusBlock`, `LexiconService`, `StubConjugator` (ServiceFixtures), `SalimGrammar.ending(_:_:)`,
`PronounSlot`, `Tense.slots`. All from S0.5–S0.8; nothing from this wave.

## Files

| file | owns | used by |
|---|---|---|
| `Tests/SarfCoreTests/CorpusComparison.swift` (new) | `CorpusComparison`: the counts and one problem line per differing answer, compared scalar by scalar | `SalimParityTests`, `WithEngineTests`, `CorpusComparisonTests`, every engine's parity test |
| `Tests/SarfCoreTests/ConjugationService+WithEngine.swift` (new) | `ConjugationService.withEngine(_:for:corpus:)` | `WithEngineTests`, `CorpusComparisonTests`, every engine's parity test until its switch |
| `Tests/SarfCoreTests/WithEngineTests.swift` (new) | proofs of `withEngine`; `corpusCounts`, each group's target numbers | — |
| `Tests/SarfCoreTests/CorpusComparisonTests.swift` (new) | proofs of what the comparison reports | — |
| `Tests/SarfCoreTests/SalimParityTests.swift` (edited) | now calls `CorpusComparison`; its private `Tally`, `compare` and `scalars` are gone | — |
| `Sources/SarfCore/Grammar/SharedGrammar.swift` (edited, +109) | `MadiEndingClass`, `MudariEndingClass`, `PronounSlot.madiEndingClass`, `.mudariEndingClass`, `.marksMoodOnLastRadical` | the muḍāʿaf, ajwaf and nāqiṣ engines (R2, R5, R6); the parse axes (S3.2) once public |
| `Tests/SarfCoreTests/EndingClassTests.swift` (new) | every slot of the three facts, typed from the JS, and each checked against the sālim endings | — |

All paths are under `ios/Packages/SarfCore/`.

### Who reads the two JS tables, and what answers each in Swift

Every reader under `web-prototype/`, from `grep -rn -e SEEGAH_TYPES -e MOOD_DISTINCT_SLOTS` and a grep for the four
class names.

| JS reader | its question | Swift answer |
|---|---|---|
| `js/conjugation/mudaaf-conjugator.js:32` `SEEGAH_TYPES[tense][slot]` (the command already mapped to `mudari` at :25) | which stem variant does this slot take? | `slot.madiEndingClass` in the past; `slot.mudariEndingClass` in the present and the command |
| `js/grammar/mudaaf-grammar.js:17–176` (62 keys) | stem tables keyed `sakin` / `mutaharrik` (past) and `murab` / `mabni` (present) | the same four case names, so the Swift tables can hold one stem per case |
| `js/conjugation/ajwaf-conjugator.js:66` `SEEGAH_TYPES.madi[slot]` | which past stem? | `slot.madiEndingClass` |
| `js/grammar/ajwaf-grammar.js:22–153` | past stems keyed `sakin` / `mutaharrik` (its present keys `with_sukun` / `wo_sukun` are its own) | `MadiEndingClass` |
| `js/quiz/parse-axes.js:74` `SEEGAH_TYPES.mudari[slot] === 'mabni'` in `isMabni` | does this muḍāriʿ word bear iʿrāb? | `slot.mudariEndingClass == .mabni`; internal for now, see *Leaves for later* |
| `js/conjugation/naqis-conjugator.js:330` | does this slot take the naṣb fatḥa on the weak letter? | `slot.marksMoodOnLastRadical` |
| `js/conjugation/naqis-conjugator.js:341`, `:345` | does this slot drop the weak letter in the jazm, and in the command? | `slot.marksMoodOnLastRadical` |
| `js/glossary.js:92`, `js/quiz/parse-axes.js:66`, `:112`, `test/smoke.mjs:686` | comments and an assertion message only | — |

**Different from the brief:** the nāqiṣ grammar and conjugator do not read `SEEGAH_TYPES`. Nāqiṣ reads only
`MOOD_DISTINCT_SLOTS`; `naqis-grammar.js:383` mentions the mabnī slots in a comment, and nāqiṣ keeps its own
`NAQIS_DROPPING_SLOTS_MADI` / `_MUDARI` (`naqis-grammar.js:342`, `:346`), which are the nāqiṣ unit's to port.

## Read these first

1. **`CorpusComparison.compareEveryRootForm(of:service:lexicon:corpus:)`.** The one call an engine's parity test
   makes. It walks a `VerbTypeGroup`, because that is what a conjugator is registered for, so ajwaf's test covers
   `ajwafWaw` and `ajwafYa` in one call. A root-form missing from the corpus fails through `#require`, as in sālim.
2. **`ConjugationService.withEngine(_:for:corpus:)`.** How an engine runs before its switch. It repeats `load`'s
   three-line wiring switch, because `load` takes no engine and its file is not this unit's.
3. **`PronounSlot.madiEndingClass` and `.mudariEndingClass`** (`SharedGrammar.swift:178`, `:204`). The names and the
   two-enum shape the muḍāʿaf and ajwaf grammars will key their stems by.
4. **`PronounSlot.marksMoodOnLastRadical`** (`SharedGrammar.swift:233`). The Swift name for `MOOD_DISTINCT_SLOTS`:
   named after why the five slots differ, not after what a student sees.
5. **`WithEngineTests.corpusCounts`.** The numbers each engine's parity test must reach with zero difference.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| Two enums, one per tense: `MadiEndingClass` (`.sakin`, `.mutaharrik`) and `MudariEndingClass` (`.murab`, `.mabni`), read as `slot.madiEndingClass` / `slot.mudariEndingClass`. The command has none: an engine reads the muḍāriʿ one for it, as the JS does. | one `SeegahType` with four cases and `slot.seegahType(in: tense)`, which would have to decide what the command means inside | yes — R2, R5, S3.2 |
| `MOOD_DISTINCT_SLOTS` is `PronounSlot.marksMoodOnLastRadical`, named for the mechanism (the mood is the last radical's ḥaraka) | `hasDistinctMoods`, named for what a student sees, as the JS comment does | yes — R6 |
| The muḍāriʿ class and the mood-bearing slots stay two facts, as in the JS | one three-case "how this slot marks its mood": on the last radical (3ms 3fs 2ms 1s 1p), by its nūn (duals, 3mp 2mp 2fs), not at all (3fp 2fp). It holds both facts, but the muḍāʿaf tables would then map two cases to one | yes — R2, R6 |
| All three are internal, as `PORT_INVENTORY` §3.4 says for `SEEGAH_TYPES`, with a `FUTURE FIX` for the parse card | public now, ahead of the parse axes needing it | yes — S3.2 |
| They live in `SharedGrammar.swift` beside `StemChart` and `EndingSet`, as the brief said | `MadiEndingClass.swift` and `MudariEndingClass.swift`, one type per file | no |
| `withEngine` wires every other group the way `engineBacking` says: sālim on its own engine, lafīf on nothing | the corpus stand-in for every other group, as the brief's words read. Sālim would then lose its patterns (`waznCitation` answers nil) and lafīf would not build | yes — every engine's parity test |
| `withEngine` takes a group already on `.engine` too, so an engine's parity test still passes after its switch. It refuses only what the service refuses: lafīf. | refuse any group not on `.corpus`, so each engine's test has to move to `load()` at its switch | yes — every engine's parity test |
| `withEngine` takes the decoded corpus as an argument, so a test decodes it once and the stand-in and the comparison read the same one | decode the bundled corpus itself | yes — every engine's parity test |
| The comparison walks a `VerbTypeGroup` | a list of `VerbType`s | yes — every engine's parity test |

## Proof

- **SarfCore** `swift test --package-path <worktree>/ios/Packages/SarfCore`: 234 tests in 48 suites before, **249 tests
  in 51 suites** after, all pass. The run reports "1 known issue": it is the one `aRootFormMissingFromTheCorpusFailsTheTest`
  expects, through `withKnownIssue`.
- **Sālim's numbers are unchanged:** 116 blocks, 11,150 words, 304 nouns, 115 citations, 15 patterns, 0 differ.
- **Each group's corpus counts** in `corpusCounts`, counted again by a separate Python script over `golden-corpus.json`
  and `roots.json` (scratch, not committed), which agrees on all six:

  | group | blocks | words | nouns | citations |
  |---|---|---|---|---|
  | sālim | 116 | 11,150 | 304 | 115 |
  | mahmūz | 39 | 3,588 | 98 | 38 |
  | muḍāʿaf | 101 | 9,622 | 262 | 101 |
  | mithāl | 104 | 9,864 | 269 | 104 |
  | ajwaf | 88 | 8,368 | 228 | 88 |
  | nāqiṣ | 130 | 11,974 | 329 | 129 |

- **SarfQuiz** `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: 45 tests in 7 suites, all pass.
- **App tests** `ios/tools/agent-app-test.sh <worktree>`: **102 tests in 6 suites passed**, `TEST SUCCEEDED`, 78 s.
  That run used the script from `c81e332`, which the orchestrator committed to this branch at 20:21 (it builds
  outside `~/Desktop` and boots the simulator first). The run before it, on the old script, built the app and then
  hung at test launch until it was killed at 20:21 (exit 143, `BUILD INTERRUPTED`).
- **Deliberate breaks**, one at a time, each put back:

  | # | break | caught by |
  |---|---|---|
  | 1 | `withEngine` never registers the engine given | `aWrongWordIsReportedAndNothingElse`, `aWrongPastThirdPersonIsReportedInTheCitationToo`, `aWrongNounIsReportedAndNothingElse`, `theSameWordWithItsMarksInAnotherOrderIsReported`, `theEngineTriedAnswersItsGroupAndNothingElseChanges`, `aGroupWithNothingBehindItRefusesAnEngine` |
  | 2 | `withEngine` puts sālim on the stand-in, not its engine | `theEngineTriedAnswersItsGroupAndNothingElseChanges` |
  | 3 | `withEngine` leaves the corpus groups with nothing | `theStandInTriedForAnyGroupMatchesTheCorpus`, the four one-answer tests, `theEngineTriedAnswers…`, `aGroupWithNothingBehind…` |
  | 4 | the walk takes `verbType == .salim` instead of the group | `theStandInTriedForAnyGroupMatchesTheCorpus`, the four one-answer tests, `theEngineTriedAnswers…` |
  | 5 | the comparison stops comparing nouns | `aWrongNounIsReportedAndNothingElse` |
  | 6 | the comparison stops comparing citations | `aWrongPastThirdPersonIsReportedInTheCitationToo` |
  | 7 | words compared with `String ==` instead of scalar by scalar | `theSameWordWithItsMarksInAnotherOrderIsReported` |
  | 8 | a root-form missing from the corpus is skipped, not `#require`d | `aRootFormMissingFromTheCorpusFailsTheTest` |
  | 9 | every cell counted as a word, even one the corpus leaves empty | `everySalimRootFormMatchesTheCorpus`, `theStandInTriedForAnyGroupMatchesTheCorpus`, `theEngineTriedAnswers…` |
  | 10 | a problem line drops the slot | `aWrongWordIsReported…`, `aWrongPastThirdPerson…`, `theSameWordWithItsMarks…` |
  | 11 | past 3fd (مَدَّتَا) made mutaḥarrik | `thePastClassOfEverySlot`, `aPastSlotIsMutaharrikExactlyWhereItsEndingPutsASukunOnTheLastRadical` |
  | 12 | present 2fp (تَمْدُدْنَ) made muʿrab | `thePresentClassOfEverySlot`, `aPresentSlotIsMabniExactlyWhereItsEndingIsTheSameInEveryMood` |
  | 13 | 2fs made to mark its mood on the last radical | `theFiveSlotsThatMarkTheMoodOnTheLastRadical`, `theCommandMarksItsMoodOnTheLastRadicalOnlyInTheSecondMasculineSingular`, `theMoodIsOnTheLastRadicalExactlyWhereNoMoodHasASuffix` |

  The first run of break 5 was caught by nothing, which is how `CorpusComparisonTests` came to be written.

**Not checked:** the JS was not touched, so `smoke.mjs`, `export-content.mjs --check` and a parity snapshot were not
run. No engine reads the ending classes yet, so they are proved against the JS and the sālim endings, not against a
muḍāʿaf, ajwaf or nāqiṣ word. The app was not driven by hand: nothing in it changed, and only its tests ran.

## Checker found

## Wiring

None. `SharedGrammar.swift` and `SalimParityTests.swift` are shared files, edited directly because this unit's brief
lists them. `c81e332` (`ios/tools/agent-app-test.sh`) is on this branch but is the orchestrator's, not this unit's;
it matches `max` and drops out on rebase.

## Leaves for later

- `FUTURE FIX` on `PronounSlot.mudariEndingClass`: the parse card's iʿrāb row asks from `SarfQuiz` whether a muḍāriʿ
  word is mabnī, so S3.2 needs a public way in. Whether that is this property made public, or a narrower public fact
  ("does this word bear iʿrāb?"), is S3.2's call.
- The comparison doesn't compare `fullTable`. An engine that overrides `conjugateTable` should keep a one-by-one test
  like sālim's `aWholeChartIsItsWordsOneByOne`.
- When lafīf gets an engine, `aGroupWithNothingBehindItRefusesAnEngine` changes, and `corpusCounts` needs a lafīf row
  once the corpus holds it. Add both to the R7-Swift list of lafīf tests.
- `withEngine` repeats `load`'s wiring switch. If `load` ever wires by more than `engineBacking`, change both, or
  expose `load`'s wiring in a `wiring:` change.
- `corpusCounts` and sālim's pins move with any lexicon edit.
