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
| `Tests/SarfCoreTests/ConjugationService+WithEngine.swift` (new) | `ConjugationService.withEngine(_:for:corpus:)` | `WithEngineTests`, `CorpusComparisonTests`, every engine's parity test, before and after its switch |
| `Tests/SarfCoreTests/WithEngineTests.swift` (new) | proofs of `withEngine`; `corpusCounts`, each group's target numbers | — |
| `Tests/SarfCoreTests/CorpusComparisonTests.swift` (new) | proofs of what the comparison reports, and that its counts are what the corpus holds when an engine leaves an answer out | — |
| `Tests/SarfCoreTests/SalimParityTests.swift` (edited) | now calls `CorpusComparison`; its private `Tally`, `compare` and `scalars` are gone | — |
| `Sources/SarfCore/Grammar/SharedGrammar.swift` (edited, +111) | `MadiEndingClass`, `MudariEndingClass`, `PronounSlot.madiEndingClass`, `.mudariEndingClass`, `.marksMoodOnLastRadical` | the muḍāʿaf, ajwaf and nāqiṣ engines (R2, R5, R6); the parse axes (S3.2) and the tips, once public |
| `Tests/SarfCoreTests/EndingClassTests.swift` (new) | every slot of the three facts, typed from the JS, and each checked against the sālim endings | — |

All paths are under `ios/Packages/SarfCore/`.

### Who reads the two JS tables, and what answers each in Swift

Every reader under `web-prototype/`, from `grep -rn -e SEEGAH_TYPES -e MOOD_DISTINCT_SLOTS`, a grep for the four
class names, and a grep for the slot lists typed by hand (`'3fp'`), which the checker's review added.

| JS reader | its question | Swift answer |
|---|---|---|
| `js/conjugation/mudaaf-conjugator.js:32` `SEEGAH_TYPES[tense][slot]` (the command already mapped to `mudari` at :25) | which stem variant does this slot take? | `slot.madiEndingClass` in the past; `slot.mudariEndingClass` in the present and the command |
| `js/grammar/mudaaf-grammar.js:17–176` (62 keys) | stem tables keyed `sakin` / `mutaharrik` (past) and `murab` / `mabni` (present) | the same four case names, so the Swift tables can hold one stem per case |
| `js/conjugation/ajwaf-conjugator.js:66` `SEEGAH_TYPES.madi[slot]` | which past stem? | `slot.madiEndingClass` |
| `js/grammar/ajwaf-grammar.js:22–153` | past stems keyed `sakin` / `mutaharrik` (its present keys `with_sukun` / `wo_sukun` are its own) | `MadiEndingClass` |
| `js/quiz/parse-axes.js:74` `SEEGAH_TYPES.mudari[slot] === 'mabni'` in `isMabni` | does this muḍāriʿ word bear iʿrāb? | `slot.mudariEndingClass == .mabni`; internal for now, see *Leaves for later* |
| `js/tips/tips.js:178` `['3fp', '2fp'].includes(q.identity.slot)` in the `nun-al-niswa-is-mabni` tip | is this the muḍāriʿ's one mabnī case? It types the two slots by hand rather than reading `SEEGAH_TYPES` | `slot.mudariEndingClass == .mabni`; internal for now, the same `FUTURE FIX` as the parse card |
| `js/conjugation/naqis-conjugator.js:330` | does this slot take the naṣb fatḥa on the weak letter? | `slot.marksMoodOnLastRadical` |
| `js/conjugation/naqis-conjugator.js:341`, `:345` | does this slot drop the weak letter in the jazm, and in the command? | `slot.marksMoodOnLastRadical` |
| `js/glossary.js:92`, `js/quiz/parse-axes.js:66`, `:112`, `test/smoke.mjs:686` | comments and an assertion message only | — |
| `js/tips/tips.js:57` `FEM_PLURAL_SLOTS`, read at `:125` by the `nun-al-niswa` tip | did the student pick or miss a feminine-plural doer? The same two slots, but a question about the pronoun, not the ending | not an ending class; the tips unit's call |

**Different from the brief:** the nāqiṣ grammar and conjugator do not read `SEEGAH_TYPES`. Nāqiṣ reads only
`MOOD_DISTINCT_SLOTS`; `naqis-grammar.js:383` mentions the mabnī slots in a comment, and nāqiṣ keeps its own
`NAQIS_DROPPING_SLOTS_MADI` / `_MUDARI` (`naqis-grammar.js:342`, `:346`), which are the nāqiṣ unit's to port.

## Read these first

1. **`CorpusComparison.compareEveryRootForm(of:service:lexicon:corpus:)`.** The one call an engine's parity test
   makes. It walks a `VerbTypeGroup`, because that is what a conjugator is registered for, so ajwaf's test covers
   `ajwafWaw` and `ajwafYa` in one call. A root-form missing from the corpus fails through `#require`, as in sālim.
2. **`ConjugationService.withEngine(_:for:corpus:)`.** How an engine runs before its switch. It repeats `load`'s
   three-line wiring switch, because `load` takes no engine and its file is not this unit's; a `FUTURE FIX` there
   says so.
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

- **SarfCore** `swift test --package-path <worktree>/ios/Packages/SarfCore`: 234 tests in 48 suites before, **250 tests
  in 51 suites** after, all pass (249 at `ecd31cf`; the fixes after the check add
  `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus`). The run reports "1 known issue": it is the one `aRootFormMissingFromTheCorpusFailsTheTest`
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
- **App tests** `ios/tools/agent-app-test.sh <worktree>`: **102 tests in 6 suites passed**, `TEST SUCCEEDED`, 78 s,
  and again after the fixes at `20041d6`, 19 s. That first run used the script from `c81e332`, which the orchestrator committed to this branch at 20:21 (it builds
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
  | 14 | words counted from the service's answer, not the corpus's (the checker's break 14) | `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` |
  | 15 | nouns counted from the service's answer | `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` |
  | 16 | citations counted from the service's answer | `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` |

  The first run of break 5 was caught by nothing, which is how `CorpusComparisonTests` came to be written. Breaks
  14–16 were made after the check, at `f95f24a`, each with the whole suite run and the file put back.

**Not checked:** the JS was not touched, so `smoke.mjs`, `export-content.mjs --check` and a parity snapshot were not
run. No engine reads the ending classes yet, so they are proved against the JS and the sālim endings, not against a
muḍāʿaf, ajwaf or nāqiṣ word. The app was not driven by hand: nothing in it changed, and only its tests ran.

## Checker found

*Written by the checker.* Nothing was fixed. The code is as the writer left it. Verdict: **passes gates 1, 2 and 6**,
with six low findings and one note. None of them blocks the merge.

**Gates, re-run by the checker at `ecd31cf`:**

- SarfCore: **249 tests in 51 suites pass**, with 1 known issue (the one `aRootFormMissingFromTheCorpusFailsTheTest`
  expects). That is 234 + 15 new `@Test`s (WithEngine 3, CorpusComparison 5, EndingClass 7).
- SarfQuiz: **45 tests in 7 suites pass**.
- App, through `ios/tools/agent-app-test.sh` with the script from `c81e332`: **102 tests in 6 suites**,
  `TEST SUCCEEDED`.
- Sālim's pins in the diff are unchanged (116 blocks, 11,150 words, 304 nouns, 115 citations, 15 patterns), and they
  pass.
- I counted all six `corpusCounts` rows again with my own script over `golden-corpus.json` and `roots.json`. All six
  agree. Lafīf has 50 root-forms in the lexicon and no blocks in the corpus.
- The JS was not touched, so gate 4 (smoke, `--check`, the parity snapshot) does not apply and was not run.

**Files.** Every changed file is on the brief's list, or is new in `Tests/SarfCoreTests/`, or is this card. The one
exception is `ios/tools/agent-app-test.sh` (`c81e332`). The orchestrator put it there, and it is byte-identical to
`max` at `45e0ac3`, so it drops out at merge.

**JS readers.** I re-ran `grep -rn -e SEEGAH_TYPES -e MOOD_DISTINCT_SLOTS` over `web-prototype/`. It finds the same
lines as the card's table. The card's "different from the brief" is right: nāqiṣ reads only `MOOD_DISTINCT_SLOTS`
(`naqis-conjugator.js:330`, `:341`, `:345`). Every value of the three Swift switches matches `vocabulary.js:125–151`
slot by slot. Each reader's question is answered by the Swift shape:

- muḍāʿaf: `:32`, with the command already mapped to the muḍāriʿ at `:25`.
- ajwaf: `:66`, past only.
- parse-axes: `isMabni`, `:74`. It reads `tense != mudari || mudariEndingClass == .mabni`, once it is public.
- nāqiṣ: `:330`, `:341` and `:345` answer `marksMoodOnLastRadical`. The command's 2ms is the only true one.

### Findings

| # | sev | where | what |
|---|---|---|---|
| 1 | low | `CorpusComparison.compare`, `if want != nil { words += 1 }` | Break 14 below is caught by nothing. The word count could come from what the service answers instead of what the corpus holds, and every test still passes. This only changes the count in a run that already fails on `problems`. Still, `words` is documented as "chart words the corpus holds" and nothing pins that. A missing test: an engine that answers nil for one corpus word should still count 9,622 muḍāʿaf words. |
| 2 | low | `ConjugationService+WithEngine.swift:21–28` | The wiring loop repeats `load`'s loop (checklist 8, duplicated logic). The card puts it under *Leaves for later*, but the code has only a plain inline comment. It has no `FUTURE FIX:` or other named comment (checklist 22, 23). The same goes for "the comparison doesn't compare `fullTable`": it is on the card and nowhere in `CorpusComparison`. |
| 3 | low | `withEngine` doc, `Used by:` | It says "each engine's parity test until its group is switched to `.engine`". The card's choice says the opposite: `withEngine` keeps working after the switch so the parity test can stay as it is. One of the two should change. |
| 4 | low | `web-prototype/js/tips/tips.js:178` | `['3fp', '2fp'].includes(q.identity.slot)` types the nūn al-niswa slots out by hand, which is the same fact as `SEEGAH_TYPES.mudari`'s `mabni`. Because it never names the table, it is missing from the card's readers table. The tips unit should read `mudariEndingClass == .mabni`, so it needs the same public way in as the parse card (the `FUTURE FIX`). |
| 5 | low | `MadiEndingClass` doc | "so a doubled or hollow verb unfolds": a doubled verb unfolds (مَدَدْتُ), but a hollow one shortens (قَالَ → قُلْتُ). The examples beside it are right. Only the verb is wrong. |
| 6 | low | new test files | Several doc comments have no `Used by:` (checklist 19): `scalars`, `corpusCounts`, `OneWordReplaced`, `OneNounReplaced`, `compareMudaaf`. The older test helpers (`StubConjugator`) are the same, so this is how tests here are written, not a new slip. |
| 7 | note | `docs/IOS_PORT_PLAN.md:429–430` | It says `MOOD_DISTINCT_SLOTS` is read by the parse card. It is not: `parse-axes.js:112` mentions it in a comment only. The card is right and the doc is stale. Docs are the orchestrator's to fix. |

What the writer did with each, in `f95f24a` and `20041d6`:

- Writer: 1 fixed. `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` leaves مَدَّ and مَادّ out and expects
  9,622 words, 101 citations and 262 nouns. Break 14 now fails it, and so do the same break for nouns and for
  citations.
- Writer: 2 fixed. `withEngine` has a `FUTURE FIX:` for the repeated wiring loop, and `compareEveryRootForm` one
  for `fullTable`.
- Writer: 3 fixed. `Used by:` now reads "before and after its group is switched to `.engine`", as the card's choice
  says.
- Writer: 4 fixed on the card. `tips.js:178` is in the readers table, and the `FUTURE FIX` on `mudariEndingClass`
  names the nūn al-niswa tip beside the parse card. `tips.js:57` (`FEM_PLURAL_SLOTS`) is listed too: same two slots,
  but its tip asks about the doer, not the ending.
- Writer: 5 fixed. It reads "a doubled verb unfolds and a hollow one shortens".
- Writer: 6 fixed. `scalars`, `corpusCounts`, `OneWordReplaced`, `OneNounReplaced` and `compareMudaaf` name their
  callers. `nouns` and `citations` also say they count what the corpus holds.
- Writer: 7 and the `agent-app-test.sh` note left alone. Both are the orchestrator's: a doc, and a script that
  matches `max`.

### Final status, second pass at `dbf2779`

The checker read `f95f24a`, `20041d6` and `dbf2779` and fixed nothing. Verdict: **passes gates 1, 2 and 6.** No
finding is still open in this unit's files.

- Checker: 1 **fixed.** I made break 14 again (`if word(shape, slot) != nil { words += 1 }`).
  `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` fails at `CorpusComparisonTests.swift:113`, 9,621 ≠ 9,622.
  I also tried the writer's breaks 15 and 16. The same test fails on nouns (261 ≠ 262, `:119`) and on citations
  (100 ≠ 101, `:114`). The file was put back after each, and `git status` was empty.
- Checker: 2 **fixed.** `withEngine` has a `FUTURE FIX:` for the repeated wiring loop, and
  `compareEveryRootForm` has one for `fullTable`. Both match lines under *Leaves for later*.
- Checker: 3 **fixed.** `withEngine`'s `Used by:` now says "before and after its group is switched to `.engine`",
  which agrees with the card's choice.
- Checker: 4 **fixed.** `tips.js:178` is in the readers table. The `FUTURE FIX` on `mudariEndingClass` names the
  nūn al-niswa tip. I re-ran a grep for `'3fp'` under `web-prototype/js`. Outside the tables, it finds only
  `tips.js:57` and `:178`, and both are now on the card.
- Checker: 5 **fixed.** The doc says "a doubled verb unfolds and a hollow one shortens".
- Checker: 6 **fixed.** `scalars`, `corpusCounts`, `OneWordReplaced`, `OneNounReplaced` and `compareMudaaf` each
  have a `Used by:`, and I checked each against its callers.
- Checker: 7 **answered.** `IOS_PORT_PLAN.md:429–430` is still stale. It is a doc, so it is the orchestrator's to
  fix, not this unit's.
- Checker: the `agent-app-test.sh` note **answered.** The script still has no diff against `max` (`45e0ac3`), so it
  drops out at merge.

**Gates re-run at `dbf2779`:**

- SarfCore: **250 tests in 51 suites pass**, with 1 known issue (the one `aRootFormMissingFromTheCorpusFailsTheTest`
  expects). It was green again after the three breaks.
- SarfQuiz: **45 tests in 7 suites pass**.
- App, through `ios/tools/agent-app-test.sh`: **102 tests in 6 suites**, `TEST SUCCEEDED`.
- The fix commits change only `SharedGrammar.swift`, four files in `Tests/SarfCoreTests/` that are already listed,
  and this card. The JS was not touched, so gate 4 does not apply.

### Deliberate breaks (gate 2)

Each break was made alone. I ran the whole SarfCore suite, then wrote the file back byte for byte.
`git status --short` was empty before and after, and the suite was green again after the last one.

| # | break | caught by |
|---|---|---|
| 1 | past 3mp made mutaḥarrik | `thePastClassOfEverySlot`, `aPastSlotIsMutaharrikExactlyWhere…` |
| 2 | past 1p made sākin | `thePastClassOfEverySlot`, `aPastSlotIsMutaharrikExactlyWhere…` |
| 3 | present 3fp made muʿrab | `thePresentClassOfEverySlot`, `aPresentSlotIsMabniExactlyWhere…` |
| 4 | present 2fs made mabnī | `thePresentClassOfEverySlot`, `aPresentSlotIsMabniExactlyWhere…` |
| 5 | 1p no longer marks its mood on the last radical | `theFiveSlotsThatMarkTheMood…`, `theMoodIsOnTheLastRadicalExactlyWhere…` |
| 6 | 3md marks its mood on the last radical | `theFiveSlotsThatMarkTheMood…`, `theMoodIsOnTheLastRadicalExactlyWhere…` |
| 7 | the citation compared with itself, never with the service | `aWrongPastThirdPersonIsReportedInTheCitationToo` |
| 8 | every noun type counted, even one the corpus leaves empty | `everySalimRootFormMatchesTheCorpus`, `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…` |
| 9 | each root's first recorded form skipped | the sālim parity test, both `WithEngineTests` walks, and all four one-answer tests |
| 10 | `blocks` never counted | `everySalimRootFormMatchesTheCorpus`, `aWrongWordIsReported…`, `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…` |
| 11 | a problem line drops the mood | `aWrongWordIsReported…`, `aWrongPastThirdPerson…`, `theSameWordWithItsMarks…` |
| 12 | passive charts skipped | `everySalimRootFormMatchesTheCorpus`, `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…` |
| 13 | the walk takes every group but lafīf, not the group asked | `everySalimRootFormMatchesTheCorpus`, `aWrongWordIsReported…`, `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…` |
| 14 | words counted from the service's answer, not the corpus's | **NOT CAUGHT** at `ecd31cf`, finding 1. At `dbf2779`, `anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus` |
| 15 | the masdar never compared | `everySalimRootFormMatchesTheCorpus`, `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…` |
| 16 | the engine registered before the wiring loop, so the stand-in overwrites it | `theEngineTriedAnswers…`, and all four one-answer tests in `CorpusComparisonTests` |
| 17 | lafīf wired to the stand-in | `theStandInTriedForAnyGroup…`, `theEngineTriedAnswers…`, all four one-answer tests (`aGroupWithNothingBehindItRefusesAnEngine` still passes: it throws the same error) |
| 18 | the stand-in reads an empty corpus, not the one given | `theEngineTriedAnswersItsGroupAndNothingElseChanges` |

### Checklist items checked

All 31.

- **1, 2:** every slot answers. No stand-in, no default.
- **3:** `withEngine` leaves every check to `ConjugationService.init`, which is where lafīf is refused.
- **4:** each fact is on `PronounSlot`.
- **5:** the walk goes by `root.verbType.group`, and nothing is stored.
- **6:** no authored data was edited.
- **7, 9, 10:** exhaustive switches in slot order, the same style as `mudariPrefixLetter`.
- **8:** finding 2.
- **11:** two enums in `SharedGrammar.swift`, as the brief asked. The file already holds `FormFacts`, `StemChart` and
  `EndingSet`, and the card offers a veto row for it. No file is over 251 lines.
- **12:** no display strings. Everything is internal.
- **13, 15:** do not apply.
- **14:** the values are a literal port. The split into two enums is on the card as a choice to veto.
- **16:** names checked.
- **17:** does not apply. The new enums have no raw values and are not `Codable`.
- **18:** checked.
- **19:** finding 6.
- **20:** the added lines have no slice, plan or decision references. `vocabulary.js` is named as the source in a test
  header, as the older tests do.
- **21:** checked.
- **22, 23:** findings 2 and 3.
- **24:** checked.
- **25:** break 14.
- **26:** does not apply.
- **27, 28:** each commit holds only its own files. The orchestrator's script is the one file outside the list.
- **29–31:** checked.

## Wiring

None. `SharedGrammar.swift` and `SalimParityTests.swift` are shared files, edited directly because this unit's brief
lists them. `c81e332` (`ios/tools/agent-app-test.sh`) is on this branch but is the orchestrator's, not this unit's;
it matches `max` and drops out on rebase.

## Leaves for later

- `FUTURE FIX` on `PronounSlot.mudariEndingClass`: the parse card's iʿrāb row and the nūn al-niswa tip ask from
  `SarfQuiz` whether a muḍāriʿ word is mabnī, so S3.2 and the tips unit need a public way in. Whether that is this
  property made public, or a narrower public fact ("does this word bear iʿrāb?"), is for whichever of the two is built first to decide.
- `FUTURE FIX` on `CorpusComparison.compareEveryRootForm`: the comparison doesn't compare `fullTable`. An engine that
  overrides `conjugateTable` should keep a one-by-one test like sālim's `aWholeChartIsItsWordsOneByOne`.
- When lafīf gets an engine, `aGroupWithNothingBehindItRefusesAnEngine` changes, and `corpusCounts` needs a lafīf row
  once the corpus holds it. Add both to the R7-Swift list of lafīf tests.
- `FUTURE FIX` on `ConjugationService.withEngine`: it repeats `load`'s wiring switch. If `load` ever wires by more
  than `engineBacking`, change both, or let `load` take the engine in a `wiring:` change and drop the loop.
- `corpusCounts` and sālim's pins move with any lexicon edit.
