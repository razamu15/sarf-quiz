# tidy-2 · the comment and test-helper lows left on the Wave 1 and 2 cards

*Branch `u/tidy-2` · base `5e54cc3` · kind: Fix · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **How far "d3-0's stale `Used by:` lines" reaches.** I fixed every stale line the D3 cards list for the shared
   pieces: d3a's *Needs the owner* 4, d3b's *Needs the owner* 7 and d3c's checker finding 5. Ten of those pieces are
   d3-0's (`c292784`). Five are not d3-0's files, but d3c's checker names them in the same finding: `Chip`,
   `FlowLayout`, `AxisStack`, `AxisGroup` and `RenderedView.area(of:)`. They are in a commit of their own (`dea9ae2`).
   - **Keep `dea9ae2`** (what I did): every line those cards flagged is closed in one pass.
   - **Drop `dea9ae2`**: the unit keeps to d3-0's own files, and those five lines go to a later tidy.
2. **`c8d903b` doesn't build SarfCore's tests on its own.** `Rig.stub(_:)` now throws. The `try`s in
   `ConjugationServiceTests` (a shared file) are in the `wiring:` commit that follows, so the tree builds again at
   `2806257`. d3-0 had the same gap (its finding 9). Squash the two at merge if every commit has to build.
   - **Squash `c8d903b` and `2806257` at merge**: every commit builds, but the one shared file's change is no longer
     in a `wiring:` commit of its own.
   - **Leave them as they are**: the wiring split stays visible, and one commit in the history doesn't build.

The checker's first pass raised only these two for you. On 1 it picks what I did, keep; on 2 it says squash if every
commit must build. Fix round 1 (`d855ce7`, `f1ddbce`) changes neither question. Its second pass keeps both open, with
the same picks, and confirms 2 with a build: with `ConjugationServiceTests` as it is on the base, SarfCore's tests
stop at `call can throw but is not marked with 'try'` (its break 13). Fix round 2 (`2381aaa`) changes neither
question either, and nor does fix round 3 (`c67b35e`, `7ce859d`, `e8acf62`): all three come after `2806257`.

## What it is

The lows that twelve Wave 1 and 2 cards left in files that weren't theirs. Most are comments: 44 `Used by:` lines
that missed a caller, and three missing `CHOICE:` comments. Two touch test code: the pool and parse-row parity tests
now read the shared `DumpedPlan`, and `Rig.stub(_:)` fails the test that asks for a missing stub instead of crashing
the whole SarfCore run. Two citation tests read `Rig.allCalls` positively, one where sālim's stub answers and one
where muḍāʿaf's does, and a third asks for lafīf's missing stub, so the issue and the line it lands on are pinned.
Nothing the app does changes, and every test count is the same as before.

## Picture

```
brief item                 card it came from                      commit    files
1  eleven Used by lines    s4-11 · Needs the owner 1              42bcba0   Terms · PromptCard · LexiconService · RenderedView(+Difference)
                                                                  d855ce7   PromptCard (fix round 1: the tests that read it)
2  quizType's Used by      s3-3 · Needs the owner                 7106c4c   QuestionCategory
   one DumpedPlan          s3-3 · FUTURE FIX, one plan decoder    6a31cb9   DumpedPlan · PoolParityTests · ParseAxisLiveParityTests
3  the made-up root        skeleton-builders · Needs the owner    78c0715   Root · RootForm
4  QuestionSamples         skeleton-run · Needs the owner         d05bd15   QuestionSamples
5  Rig.stub crash          r6 · finding 5                         c8d903b   ServiceFixtures · CitationAndWaznTests
                                                                  2806257   ConjugationServiceTests (wiring)
                                                                  f1ddbce   ServiceFixtures (fix round 1: the caller's line)
                                                                  2381aaa   CitationAndWaznTests (fix round 2: allCalls read)
                                                                  c67b35e   CitationAndWaznTests (fix round 3: allCalls, muḍāʿaf)
                                                                  7ce859d   CitationAndWaznTests (fix round 3: lafīf's stub)
                                                                  e8acf62   ServiceFixtures (fix round 3: stub's Used by)
6  VerbForm.name CHOICE    s4-1 · finding 8                       843d27e   Terms
   two Used by lines       s8a · finding 10                       423d521   MoreLicencesPage · MoreWording
   CHOICE prefixes         r5 · finding 9                         b5db1f5   AjwafChartAuditTests
   Pill + d3-0's lines     d3-0 · checker; d3a NtO 4; d3b NtO 7   c292784   ten DesignSystem components
   the rest d3c named      d3c · finding 5                        dea9ae2   Chip · FlowLayout · AxisStack · AxisGroup · RenderedViewArea
```

## Builds on

Nothing new. It edits the comments and test helpers of s4-11, s3-1, s3-2, s3-3, skeleton-builders, skeleton-run, r5,
r6, s4-1, s8a, d3-0, d3a, d3b and d3c.

## Files

| file | owns | used by |
|---|---|---|
| SarfQuiz `Glossary/Terms.swift` | `Tense`, `Voice`, `Mood` and `PronounSlot`'s `term` name the write-the-word pills (and `PronounSlot`'s names `MeaningService.verbMeaning`); a `CHOICE:` on `VerbForm.name` | the comments only |
| SarfQuiz `Models/QuestionCategory.swift` | `quizType`'s `Used by:` names relevance | the comment only |
| SarfCore `Lexicon/LexiconService.swift` | `root(forKey:)`'s `Used by:` names `QuizPromptPreview` and `QuizPromptWords` | the comment only |
| SarfCore `Models/Root.swift`, `Models/RootForm.swift` | the init docs name the made-up root of `ConjugationService.root(_:asIfInForm:)` | the comments only |
| SarfQuiz tests `DumpedPlan.swift` | its `Used by:` names all three readers; `FUTURE FIX, one plan decoder` is closed | `PoolParityTests`, `ParseAxisLiveParityTests`, `RelevanceParityTests` |
| SarfQuiz tests `PoolParityTests.swift`, `ParseAxisLiveParityTests.swift` | each loses its private `DumpedPlan` (17 lines) | gate 3 |
| SarfQuiz tests `QuestionSamples.swift` | the type's and each sample's `Used by:` list every test that reads them | the comments only |
| SarfCore tests `ServiceFixtures.swift` | `Rig.stub(_:sourceLocation:)` throws through `#require`, naming the group, on the calling line; a doc comment with `Used by:`, which also names `aTypeWithNoEngineHasNone` | `CitationAndWaznTests`, `ConjugationServiceTests` |
| SarfCore tests `CitationAndWaznTests.swift` | `try` on its six `stub(_:)` calls; `formIXAsksTheConjugatorForItsName` (sālim) and `formIXIsNilWhereTheConjugatorHasNoStems` (muḍāʿaf) check `allCalls` is the one recognition call; `aTypeWithNoEngineHasNone` asks for lafīf's stub inside `withKnownIssue`, matched on the message and on this file | |
| SarfCore tests `ConjugationServiceTests.swift` *(wiring)* | `try` on its eight `stub(_:)` calls; six tests now `throws` | |
| SarfCore tests `AjwafChartAuditTests.swift` | the two plain comments are `CHOICE:`s that say the choice | the comments only |
| `Features/More/MoreLicencesPage.swift`, `MoreWording.swift` | `LicenceText` and `licenceUnreadable(_:)` have `Used by:` | the comments only |
| `DesignSystem/Components/PromptCard.swift` | `PromptCard`, `PromptCardContent`, `PromptCardSize`, `PromptPill` name the Quiz prompt views, and the tests and preview frame that read them | the comments only |
| `DesignSystem/Components/` `VerdictMark`, `AnswerState`, `Pill`, `Meter`, `SignText`, `Hint`, `SectionLabel`, `MidadButton`, `SegmentedRow`, `RootTiles` | d3-0's pieces: 15 `Used by:` lines brought up to their callers | the comments only |
| `DesignSystem/Components/` `Chip`, `FlowLayout`, `AxisStack`, `AxisGroup` | 5 `Used by:` lines d3c's checker named | the comments only |
| `AwzanTests/RenderedView.swift`, `RenderedViewDifference.swift`, `RenderedViewArea.swift` | `Used by:` lines list every test that draws through them | the comments only |

## Read these first

- `Rig.stub(_:sourceLocation:)` (`ServiceFixtures.swift`). This is the one change to how a test runs. A missing stub
  is now a recorded issue with its cause, `.naqis has no stub: its backing is .unbuilt`, on the test line that asked,
  and the run goes on. `aTypeWithNoEngineHasNone` pins that, in the way `FixtureTests.aMissingFixtureFailsTheTest`
  pins SarfQuiz's `Fixture.data(named:)`.
- `DumpedPlan` (`SarfQuiz/Tests/…/DumpedPlan.swift`). The two copies it replaces were identical to it, field for field
  and line for line in `quizPlan`.
- `QuestionSamples`. Each sample's `Used by:` names only the tests that read that sample. I worked them out with grep,
  through the `Samples` alias that seven test files declare.

## For this kind of unit

**Fix: each low, and where it stands.** I checked every line on `max` first. None was already right, so none was
skipped.

| # | the low | from | state |
|---|---|---|---|
| 1 | `Tense.term`, `Voice.term`, `Mood.term`, `PronounSlot.term` miss `QuizSpecPrompt.pills` | s4-11 | fixed. `PronounSlot.term` also missed `MeaningService.verbMeaning`, now named |
| 1 | `PromptCard`, `PromptCardContent`, `PromptCardSize`, `PromptPill` miss the five Quiz views and `QuizPromptSection` | s4-11 | fixed. `PromptCard` loses "Built for the quiz's prompt section". In fix round 1 all four also name the tests that read them, and `PromptCardSize` names `QuizPromptPreview` and the gallery bench |
| 1 | `LexiconService.root(forKey:)` misses `QuizPromptWords`, `QuizPromptPreview` | s4-11 | fixed (see *Leaves for later* on its other two names) |
| 1 | `RenderedView` misses `QuizPromptSectionTests` | s4-11 | fixed. It now lists all 24 test files that draw through it, which closes d3b's and d3c's rows for it too |
| 1 | `RenderedView.difference(from:)` misses `QuizPromptSectionTests` | s4-11 | fixed |
| 2 | `QuestionCategory.quizType` misses relevance | s3-3 | fixed |
| 2 | `PoolParityTests` and `ParseAxisLiveParityTests` keep private `DumpedPlan`s | s3-3 | fixed. Both read the shared one, and the `FUTURE FIX` is closed |
| 3 | `Root.init(radicals:verbType:forms:)`, `RootForm.init(bab:…)` miss the made-up root | skeleton-builders | fixed |
| 4 | `QuestionSamples`' lines name only the storage tests | skeleton-run | fixed. That card named 7 run tests; the lines also missed 10 grading, tip and glossary tests, now named |
| 5 | `Rig.stub(_:)` force-unwraps | r6 | fixed, as the card suggested, and in fix round 1 the issue lands on the calling line. Proven by re-making r6's break 18 (*Proof*). In fix round 2, `Rig.allCalls`, beside it, gets a positive read. In fix round 3 it gets a second, on muḍāʿaf's stub, and a test asks for lafīf's missing stub, which pins the issue and its line |
| 6 | no `CHOICE:` on `VerbForm.name` | s4-1 | fixed |
| 6 | no `Used by:` on `MoreLicencesPage.LicenceText`, `MoreCopy.licenceUnreadable(_:)` | s8a | fixed |
| 6 | `Pill`'s `Used by:` leaves out `PillTests` | d3-0 | fixed, together with its new callers |
| 6 | d3-0's lines behind their callers: `VerdictMark` and `image(size:)`, `AnswerSurface`, `AnswerState`, `Meter`, `SignStyle`, `SignText`, `Hint`, `SectionLabel` (header and type), `MidadButton`'s header, `SegmentedRow` (header and type), `RootTiles`' header | d3a, d3b, d3c | fixed. `MidadShadow`'s line is left (*Leaves for later*) |
| 6 | the same for `Chip` (header and type), `FlowLayout`'s header, `AxisStack`, `AxisGroup`, `RenderedView.area(of:)` | d3c | fixed, in its own commit (*Needs the owner* 1) |
| 6 | two plain comments where r5's fix round made choices | r5 | fixed. Each is a `CHOICE:`, and the wording now states the choice |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `Rig.stub(_:)` throws through `#require`, and each caller adds `try` (six tests gain `throws`) | record an issue and hand back an unregistered stub, so no caller changes, but a stand-in answers; keep the crash | no | `ServiceFixtures.swift`, `wiring: tidy-2` |
| The five pieces outside d3-0's files that d3c's checker named are closed here too | keep to d3-0's files and leave them for later | no | `dea9ae2` (*Needs the owner* 1) |
| A helper read by many tests (`RenderedView`, `QuestionSamples`, `area(of:)`) names every caller, grouped by area | "every drawing test" or "the grading tests", with no names | no | those doc comments |
| r5's two comments are reworded to say the choice, not only given a `CHOICE:` prefix | the prefix alone, as the checker suggested | no | `AjwafChartAuditTests.swift` |
| `RootTiles`' header no longer says "Tables' search rows and header", because only the Tables bench draws it | keep the Tables screen in the line | no | `RootTiles.swift` |
| `stub(_:)` takes `sourceLocation: SourceLocation = #_sourceLocation` and hands it to `#require`, so the issue lands on the test line that asked (checker finding 4) | leave the issue at `ServiceFixtures.swift:85`, where the message and the test's name still give the cause | no | `ServiceFixtures.swift` (`f1ddbce`) |
| `Rig.allCalls` gets its positive reads in `formIXAsksTheConjugatorForItsName` (fix round 2) and `formIXIsNilWhereTheConjugatorHasNoStems` (fix round 3), one line each in the unit's own file, no new test (checker findings 9 and 11) | the line the checker first suggested, in `aWordThatCanExistReachesTheConjugator`, which is in a shared file and would need a second `wiring:` commit; or no line, with breaks 14 and 17 under *Not checked* | no | `CitationAndWaznTests.swift` (`2381aaa`, `c67b35e`) |
| A missing stub is pinned inside the existing `aTypeWithNoEngineHasNone`: `withKnownIssue` around `try rig.stub(.lafif)`, matched on the message (`lafif has no stub`) and on the file the issue lands in, as `FixtureTests.aMissingFixtureFailsTheTest` does (checker findings 8 and 12). SarfCore stays at 460 tests and now reports **2 known issues**, not 1. The test already rests on lafīf having no engine, through its citation check, so when lafīf's engine lands it changes anyway: the new lines then fail with `Known issue was not recorded` | a test of its own (a `RigTests.swift`, or a seventh citation test): SarfCore goes to 461, against the brief's unchanged counts; match the issue's exact line, as the checker's probe did, which needs a `#line` taken above the call, where the file alone already tells the test's line from the helper's; or no test, with breaks 7 and 19 under *Not checked*, as fix round 2 did for 7 | no | `CitationAndWaznTests.swift` (`7ce859d`) |
| Fix round 1 completes all four prompt-card lines, not only the two the checker named: `PromptCardContent` gains `QuizPromptSectionTests`, and `PromptCardSize` gains it, `QuizPromptPreview` and the gallery bench | fix `PromptCard` and `PromptPill` only, and leave the other two for later | no | `PromptCard.swift` (`d855ce7`) |

## Proof

- **SarfCore:** `swift test --package-path ios/Packages/SarfCore`: **460 tests in 91 suites passed**, 1 known issue.
  The count is unchanged. The test build prints no warnings.
- **SarfQuiz:** `swift test --package-path ios/Packages/SarfQuiz`: **451 tests in 71 suites passed**, 1 known issue.
  The count is unchanged. *Pools match the JS*, *Parse rows live and retired as in the JS* and *Relevance matches the
  JS* all pass on the shared `DumpedPlan`. No warnings.
- **App:** `agent-app-test.sh`: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`, run twice: once at the
  first build of the unit, and again on the final tree after I reworded two of the comments (`Hint`, `SegmentedRow`).
  The count is unchanged. The only Swift warning is in `ChartPickersSection.swift:43`, which this unit doesn't
  touch (*Leaves for later*), plus the two AppIntents metadata notices.
- **JS smoke:** `node web-prototype/test/smoke.mjs`: **502 passed, 0 failed** (JS untouched).
  `export-content.mjs --check`: up to date.
- **r6's break 18, made again:** `engineBacking(.naqis)` set to `.unbuilt`, then put back. r6's checker saw that
  break crash the whole run at `ServiceFixtures.swift:78`. Now the run finishes: **460 tests run**, and the run
  fails, as it should. `eachGroupsBacking` reports nāqiṣ's backing as `.unbuilt` where it expects `.engine`. Both
  `formVIIIWithATaaSwallowingFirstLetterIsNil` tests report `.naqis has no stub: its backing is .unbuilt`. The log
  is `$TMPDIR/sprint-tidy-2/break18.log`.
- **Callers:** every new `Used by:` was worked out by grep over `ios/Awzan`, `ios/AwzanTests` and the package sources
  and tests, skipping comment lines, and then read at each call site.

**Fix round 1** (`d855ce7`, `f1ddbce`), on the final tree:

- **SarfCore:** **460 tests in 91 suites passed**, 1 known issue, no warnings.
- **SarfQuiz:** **451 tests in 71 suites passed**, 1 known issue, no warnings.
- **App:** `agent-app-test.sh`: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`. The count is unchanged.
  The log is `$TMPDIR/sprint-tidy-2/r1-app-final.log`.
- **JS smoke:** **502 passed, 0 failed**. `export-content.mjs --check`: up to date.
- **r6's break 18, made again:** the run finishes with 460 tests and fails, as it should. The two missing-stub issues
  now land on the lines that asked, `CitationAndWaznTests.swift:49` and `ConjugationServiceTests.swift:107`, each
  with `.naqis has no stub: its backing is .unbuilt`. No issue is recorded in `ServiceFixtures.swift`. The break was
  put back and the tree is clean. The log is `$TMPDIR/sprint-tidy-2/r1-break18.log`.
- **The prompt card's lines:** `PromptCard(` is built in `QuizPromptSectionTests.swift:20`. `PromptPill` is built in
  `PromptCardTests`, `QuizSpecPromptTests`, `QuizDerivedRequestPromptTests` and `QuizPromptSectionTests`.
  `PromptCardContent` is read in `QuizPromptSectionTests.swift:18`. `PromptCardSize` is read in
  `QuizPromptPreview.swift:16–24`, in `QuizPromptSectionTests`' size loops, and as `.full` and `.compact` in the
  gallery bench. Each was found by grep and read at the call site.

**After the checker's second pass** (`42c5d76`). It found nothing to fix: its new note, that every dumped plan is
sālim-only, is under *Leaves for later*. No code changed, only this card. The gates, re-run on `42c5d76`:

- **SarfCore:** **460 tests in 91 suites passed**, 1 known issue, no warnings. The log is
  `$TMPDIR/sprint-tidy-2/r1b-sarfcore.log`.
- **SarfQuiz:** **451 tests in 71 suites passed**, 1 known issue, no warnings. The log is
  `$TMPDIR/sprint-tidy-2/r1b-sarfquiz.log`.
- **App:** `agent-app-test.sh`: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`. The count is
  unchanged. The log is `$TMPDIR/sprint-tidy-2/r1b-app.log`.
- **JS smoke:** **502 passed, 0 failed**. `export-content.mjs --check`: up to date.
- **The new note, checked:** all 24 pools in `plan-pools.json` (six plans, each under the four quiz types) have
  `types: ["salim"]`.

**Fix round 2** (`2381aaa`), on the final tree:

- **The change:** `formIXAsksTheConjugatorForItsName` gains `#expect(rig.allCalls == ["recognition"])`. It is the
  one read of `allCalls` that is not `.isEmpty`. No test is added, so every count stays the same.
- **SarfCore:** **460 tests in 91 suites passed**, 1 known issue, no warnings. The log is
  `$TMPDIR/sprint-tidy-2/r2-sarfcore.log`.
- **SarfQuiz:** **451 tests in 71 suites passed**, 1 known issue, no warnings. The log is
  `$TMPDIR/sprint-tidy-2/r2-sarfquiz.log`.
- **App:** `agent-app-test.sh`: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`. The count is
  unchanged. The only warnings are the two AppIntents metadata notices. The log is `$TMPDIR/sprint-tidy-2/r2-app.log`.
- **JS smoke:** **502 passed, 0 failed**. `export-content.mjs --check`: up to date.
- **The checker's break 14, made again:** `allCalls` always gives `[]`. 460 tests run and one fails:
  `formIXAsksTheConjugatorForItsName`, at `CitationAndWaznTests.swift:30:9`, with `(rig.allCalls → []) ==
  ["recognition"]`. In the checker's recheck, the same break passed all 460. The break was put back and the tree is clean. The log is
  `$TMPDIR/sprint-tidy-2/r2-break14.log`.

**Fix round 3** (`c67b35e`, `7ce859d`, `e8acf62`), on the final tree:

- **The change:** `formIXIsNilWhereTheConjugatorHasNoStems` gains `#expect(rig.allCalls == ["recognition"])`, read
  where muḍāʿaf's stub is asked (checker finding 11). `aTypeWithNoEngineHasNone` gains a `withKnownIssue` around
  `try rig.stub(.lafif)`, matched on the message and on the file (finding 12). `stub(_:)`'s `Used by:` names that
  test. No test is added, so every count stays the same.
- **SarfCore:** **460 tests in 91 suites passed**, **2 known issues**, no warnings. The new known issue is the
  one asked for: `aTypeWithNoEngineHasNone` at `CitationAndWaznTests.swift:60:29`, `.lafif has no stub: its backing
  is .unbuilt`. The other is the one there before (`aRootFormMissingFromTheCorpusFailsTheTest`). The log is
  `$TMPDIR/sprint-tidy-2/r3-sarfcore-final.log`.
- **SarfQuiz:** **451 tests in 71 suites passed**, 1 known issue, no warnings. The log is
  `$TMPDIR/sprint-tidy-2/r3-sarfquiz.log`.
- **App:** `agent-app-test.sh` on `7ce859d`: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`, no compiler
  warnings. `e8acf62` came after it and changes one comment in a SarfCore test file, which the app doesn't build.
  The log is `$TMPDIR/sprint-tidy-2/r3-app.log`.
- **JS smoke:** **502 passed, 0 failed**. `export-content.mjs --check`: up to date.
- **`unit-files.sh <worktree> 5e54cc3`:** the same files as before: the card, 32 files in the unit's own commits, and
  `ConjugationServiceTests.swift` in `wiring: tidy-2`.
- **The checker's breaks, made again, one at a time, each put back with `git checkout -- <file>`:**
  - **Break 17**, `allCalls` gathering only sālim's stub: `formIXIsNilWhereTheConjugatorHasNoStems` fails at
    `CitationAndWaznTests.swift:38:9`, `(rig.allCalls → []) == ["recognition"]`. Log `r3-break17.log`.
  - **Break 19**, `stub(_:)` handing back a fresh `StubConjugator` for a missing group, with no issue:
    `aTypeWithNoEngineHasNone` fails at `CitationAndWaznTests.swift:59:28`, `Known issue was not recorded`. Log
    `r3-break19.log`.
  - **Break 7**, `stub(_:)` no longer handing `sourceLocation` to `#require`: `aTypeWithNoEngineHasNone` fails
    twice, once with the issue at `ServiceFixtures.swift:86:13` (the line before `e8acf62` moved it to 87), which
    no longer matches, and once with `Known issue was not recorded`. Log `r3-break7.log`.

  The tree was clean after each.

**Not checked:**

- **Two breaks no test catches**, from the checker's passes (finding 10):
  - **Break 3**, `DumpedPlan` keeping only a plan's first verb type. Every dumped plan is `types: ["salim"]`, so the
    break changes no plan. Pinning it needs a two-type plan in `dump-pool.mjs`, a shared file (*Leaves for later*).
  - **Break 11**, a private `DumpedPlan` put back in one parity test. No test can catch it, because the copy is the
    same code as the shared one. Only the diff shows which decoder a file reads.
- **Breaks 7, 14, 17 and 19 are now caught**, by the lines above. Breaks 17 and 18 made together still get past
  both `allCalls` reads, because with every conjugator asked, sālim's stub alone holds the one call each read
  expects. `theEngineTriedAnswersItsGroupAndNothingElseChanges` catches that pair. I didn't run it again.
- I didn't build each commit on its own. `c8d903b` is known not to build SarfCore's tests until `2806257` lands
  (*Needs the owner* 2); the checker's second pass confirmed it with a build.
- A caller reached only through a key path, a protocol or a generic could be missing from a `Used by:` line, because
  grep looks for names.
- I took no screenshots and opened no previews: only comments changed in the app.

## Checker found

*Written by the checker, not the writer.* First pass, 2026-11-09, on `5f2903a`.

**Status.** `git status --short` was empty before the first break and is empty after the last. Each break was made
in one or two files, tested, and put back with `git checkout -- <file>`. No stash, no commit of a break.

**Gates, re-run by me.** SarfCore **460 tests in 91 suites passed**, 1 known issue, no warnings. SarfQuiz **451 in 71
suites passed**, 1 known issue, no warnings. App, through `agent-app-test.sh` on the clean tree after
the package breaks: **523 tests in 79 suites passed**, `** TEST SUCCEEDED **`. `smoke.mjs` **502 passed, 0 failed**;
`export-content.mjs --check` says up to date. Every count is the one the brief gives.

**Gate 6, the files.** `unit-files.sh <worktree> 5e54cc3` lists the card and 32 files in the unit's own commits, and
`ConjugationServiceTests.swift` in `wiring: tidy-2`. That is the card's *Files* table, file for file.
`ConjugationServiceTests.swift` is a shared file (engine tests), and it is alone in the `wiring:` commit. Items 1 to 5,
and the s4-1, s8a and r5 lines of item 6, touch only the lines their cards name. `c292784` holds the lines on ten of
d3-0's own files. `dea9ae2` holds five lines in files that are not d3-0's (finding 1). `max` is the base plus two
docs commits, so no line was already right there. There are 13 commits, in reading order, and each ends with the
attribution line.

**Every new `Used by:` line, against its callers.** I grepped each symbol over `ios/Awzan`, `ios/AwzanTests` and the
package sources and tests, leaving comment lines out, and read the call sites. Every name in every new line is a
real caller. Every caller the source cards named is there.

- s4-11's eleven lines. The four `term`s are read in `QuizSpecPrompt.pills`, and `PronounSlot.term` is also read in
  `MeaningService.verbMeaning`. Each of the five Quiz prompt views builds a `PromptCard` and its own `content`, and
  `QuizPromptSection` passes `PromptCardSize` on. `root(forKey:)` is called in `QuizPromptPreview` and
  `QuizPromptWords`. `RenderedView` is read by exactly the 24 test files its line names, and `difference(from:)` by
  exactly its 7.
- `QuestionSamples`. The type is read by the 19 files its line names. Each sample's list is exactly the files that
  read that sample, counting the `Samples` alias: 17, 14, 9, 8 and 9 files.
- The design system's pieces: `VerdictMark` and `image(size:)`, `AnswerSurface`, `AnswerState`, `SignStyle`,
  `SignText`, `Hint`, `Meter`, `Pill`, `SectionLabel`, `SegmentedRow`, `MidadButton`'s header, `RootTiles`' header,
  `Chip`, `FlowLayout`, `AxisStack`, `AxisGroup`, and `area(of:)` (exactly its 10 files). Only `PromptCard` and the
  Tables bench draw `RootTiles`, so taking the Tables screen out of its header is right.
- `quizType`: relevance reads `rule.category.quizType` (`Relevance+Decide.swift:68`). The two inits: the made-up
  root is built at `ConjugationService+AsIfInForm.swift:44–45`. `LicenceText` is drawn by the page's body.
  `licenceUnreadable(_:)` is called by `LicenceText` and `MoreWordingTests`.

**Gate 2: 12 breaks, 11 caught.** Items 1, 3, 4, 6 and the first half of 2 change comments only. No test can see a
comment, so the caller check above is how they were checked. The breaks go where code runs: the shared `DumpedPlan`
and `Rig.stub(_:)`.

| # | break | caught by |
|---|---|---|
| 1 | the shared `DumpedPlan.quizPlan` reads every plan as maʿlūm only | `eachPoolIsTheJSPool`, `theDumpHoldsTheSixStandardPlansAsEveryQuizType` (pools); `eachStandardPlansRowsAreTheJSs`, `theSpecsTableOfLiveRows` (parse rows); `eachStandardPlansVerdictsAreTheJSs` (relevance) |
| 2 | the decoded key `types` renamed `verbTypes` | 12 tests in all three files, each with `keyNotFound` |
| 3 | only the plan's first form kept | the same five tests as break 1 |
| 4 | the length is `count + 1` | `theDumpHoldsTheSixStandardPlansAsEveryQuizType` |
| 5 | r6's break 18, `engineBacking(.naqis)` → `.unbuilt`, with the fix in place | the run finishes: 460 tests, 47 fail. `eachGroupsBacking` says `.unbuilt` where it expects `.engine`, and both `formVIIIWithATaaSwallowingFirstLetterIsNil` tests say `.naqis has no stub: its backing is .unbuilt` |
| 6 | **the fix undone**: break 5 again, with `stubs[group]!` put back | the run crashes at `ServiceFixtures.swift:85` (`Unexpectedly found nil`), with no summary line. So the fix is what keeps the report |
| 7 | `stub(.naqis)` hands back sālim's stub | `formVIIIWithATaaSwallowingFirstLetterIsNil` (`ConjugationServiceTests`) |
| 8 | `stub(.ajwaf)` hands back sālim's stub | `bothTypesOfAGroupGoToTheSameConjugator` |
| 9 | `stub(.salim)` hands back nāqiṣ's stub | 7 tests: `buildsTheChartInOneCall`, `aTableWithNoWordsIsNil`, `goToTheSalimConjugatorOnTheReferenceRoot`, `formIPassesTheBabOn`, `aWordThatCanExistReachesTheConjugator`, `aPassiveOfAVerbWithoutAnObjectIsNil`, `formIXAsksTheConjugatorForItsName` |
| 10 | every mood, whatever the plan says | the same five tests as break 1 |
| 11 | every plan read as a parse plan (`quizType: .identify`) | `eachStandardPlansVerdictsAreTheJSs`, `onlyAParsePlanGivesAParseCard`, `theDumpHoldsTheSixStandardPlansAsEveryQuizType`, `eachPoolIsTheJSPool` |
| 12 | **the fix undone**: `PoolParityTests`' private `DumpedPlan` put back as it is on the base | **nothing**: all 451 pass. This is expected, not a missing test. The copy was identical, so no test can tell the two apart. Breaks 1, 2, 3 and 10 failing in all three files show that each one reads the shared decoder |

The logs are `$TMPDIR/sprint-tidy-2-check/b01.log` to `b12.log`, in the order above.

**Findings**

1. **Low, for the owner · item 28.** `dea9ae2` edits five lines that the brief doesn't name. Brief item 6 says
   "d3-0's stale `Used by` lines". `Chip`, `FlowLayout`, `AxisStack`, `AxisGroup` and `RenderedViewArea` are not in
   d3-0's file list, and the brief says any other problem goes under *Leaves for later*. The writer didn't decide
   this alone: it is *Needs the owner* 1, with both options. Every line in the commit is right; I checked each
   caller. d3a's *Needs the owner* 4 also lists `FlowLayout` among "D3-0's `Used by:` lines", so one of the five was
   flagged under that name.
   - **Keep `dea9ae2`** (the writer's pick, and mine): five comment lines, all correct. Dropping them means a later
     tidy edits the same five lines again.
   - **Drop it**: the unit keeps to the letter of its brief, and the five lines go under *Leaves for later*.
2. **Low, for the owner.** `c8d903b` doesn't build SarfCore's tests on its own. `stub(_:)` throws from that commit,
   and the eight calls in `ConjugationServiceTests` only get their `try` in `2806257`. Before that they sit in tests
   that don't throw. I confirmed this by reading the code; I didn't build the commit. The rules cause it, because a
   shared file has to go in its own `wiring:` commit. It is *Needs the owner* 2. If every commit has to build,
   squash the two at merge.
3. **Low · item 19.** Two of the new prompt-card lines leave out tests that read them. The unit's other lines name
   their tests, and `Pill`'s whole low was a missing `PillTests`.
   - `PromptCard`: `QuizPromptSectionTests` draws one directly (`QuizPromptSectionTests.swift:20`).
   - `PromptPill`: `PromptCardTests`, `QuizSpecPromptTests`, `QuizDerivedRequestPromptTests` and
     `QuizPromptSectionTests` all build them.

   Each is a one-line fix. It doesn't block the merge.
4. **Low, a suggestion.** A missing stub's issue is recorded at `ServiceFixtures.swift:85`, not on the test line that
   asked. The cause is still clear: the issue carries the test's name, and its message names the group. If `stub(_:)` took
   `sourceLocation: SourceLocation = #_sourceLocation` and handed it to `#require`, the issue would land on the
   calling line. This is optional.
5. **Informational, for the merge.** `u/s5-2-5-3` (Wave 3) also edits `DumpedPlan.swift`'s `Used by:` line. It adds
   `SetupCounterCountTests` and still carries the `FUTURE FIX`, so the two branches will conflict on that comment.
   The merged line should name all four readers and drop the `FUTURE FIX`.
6. **Informational, not this unit's.** Four of the thirteen `stub(_:)` reads are negative checks (`calls.isEmpty`,
   `!calls.contains("recognition")`). They pass whichever stub answers, so they don't pin which conjugator a call
   reached. Breaks 7 and 9 got past them, and other checks caught both breaks. For *Leaves for later*.

**The card against the diff.** *Picture*, *Files* and *Wiring* match the commits line for line: 13 commits, 15 lines
in `c292784`, 6 in `dea9ae2`, and 8 `try`s and 6 `throws` in the wiring. Every *Proof* number is one I got too.
*Leaves for later* is accurate. `MidadShadow.swift` is generated. `root(forKey:)` still names "history replay, the
Tables screen", and no app code calls it for either. Only the tests do: `TablesRig`, `HistoryContainer` and
`AppModelTests`.

**Checklist items checked:** 1, 2, 4, 8, 11, 12, 16, 18–23, 25 (gate 2 above), 26–30. The diff gives the rest
nothing to check: it changes no domain, engine, screen or stored-name code. No JS was touched, so there is no literal
port to read against, and no spec line applies.

**Verdict:** ready to merge once you answer findings 1 and 2. Findings 3 and 4 are optional one-line fixes.

### Second pass, 2026-11-10, on `8bcd400`

**Status.** `git status --short` was empty before the first break and is empty after the last. Each break was put
back with `git checkout -- <file>`. No stash, no commit of a break.

**What fix round 1 changed.** Two code commits and the card. `d855ce7` changes four `Used by:` lines in
`PromptCard.swift`, and nothing else. `f1ddbce` gives `Rig.stub(_:)` a `sourceLocation` parameter that it passes
to `#require`, and adds "on the line that asked" to its doc comment. `8bcd400` changes the card only, and leaves *Checker found*
as I wrote it.

**Gates, re-run by me on `8bcd400`.** SarfCore: **460 tests in 91 suites passed**, 1 known issue, no warnings.
SarfQuiz: **451 in 71 suites passed**, 1 known issue, no warnings. App, through `agent-app-test.sh`: **523 tests in
79 suites passed**, `** TEST SUCCEEDED **`. `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`:
up to date. Each count is the same as on `max`.

**Gate 6.** `unit-files.sh <worktree> 5e54cc3` lists the same files as on the first pass: the card and 32 files in
the unit's own commits, plus `ConjugationServiceTests.swift` in `wiring: tidy-2`. The fix round touches two files,
`PromptCard.swift` (brief item 1) and `ServiceFixtures.swift` (item 5), and both are already on the list. Every
commit in the fix round ends with the attribution line. Since the base, `max` has changed docs only (ledger
D21–D27, the tracker, the work log), so every line the brief names was still wrong there. None of D21–D27 touches
this unit.

**The four prompt-card lines, against their callers.** I grepped each type over `ios/Awzan`, `ios/AwzanTests` and
the packages, leaving out comment lines. Every name in each line is a real caller, and every caller is named.

- `PromptPill` is built in `QuizSpecPrompt`, `QuizDerivedRequestPrompt`, the bench, and the four test files the line
  names.
- `PromptCardContent` is read in the five prompt views, the bench, `PromptCardTests` and `QuizPromptSectionTests`.
- `PromptCardSize` is read in the five views, `QuizPromptSection`, `QuizPromptPreview` (`ForEach(PromptCardSize
  .allCases…)`), both test files, and the bench, as `.full` and `.compact`.
- `PromptCard(` is called by the five views, the bench, `PromptCardTests` and `QuizPromptSectionTests.swift:20`.

I also re-counted three of the long lines from the first pass. `RenderedView` is read by exactly the 24 test files
its line names, `area(of:)` by exactly its 10, and `difference(from:)` by exactly its 7. `QuestionSamples` is
read by 19 files, and its five samples by 17, 14, 9, 8 and 9 files, the `Samples` alias counted. Each list
matches its line.

**Gate 2: 13 breaks.** Ten fail a test, the run or the build. Three fail nothing, and none of the three is a
missing test. Break 3 changes no plan on this fixture. Break 7 only moves where an issue lands. Break 11 puts back
a private decoder identical to the shared one.

| # | break | caught by |
|---|---|---|
| 1 | the shared `DumpedPlan` hands every plan every voice | `eachPoolIsTheJSPool`, `theDumpHoldsTheSixStandardPlansAsEveryQuizType` (pools); `eachStandardPlansRowsAreTheJSs`, `theSpecsTableOfLiveRows` (parse rows); `eachStandardPlansVerdictsAreTheJSs` (relevance) |
| 2 | only a plan's first tense kept | the same five tests |
| 3 | only a plan's first verb type kept | **nothing**, and no test is missing. Every plan in `plan-pools.json` is `types: ["salim"]`, so this break changes no plan. Break 4 pins the field |
| 4 | every plan read as `mithalWaw` | `eachPoolIsTheJSPool`, `theDumpHoldsTheSixStandardPlansAsEveryQuizType`, `eachStandardPlansVerdictsAreTheJSs` |
| 5 | the decoded key `moods` renamed `mood` | 12 tests in all three files, each with `keyNotFound` for `mood` |
| 6 | r6's break 18 (`engineBacking(.naqis)` → `.unbuilt`), with the fix | the run finishes all 460 tests and fails. `eachGroupsBacking` gets `.unbuilt` where it expects `.engine`. The two missing-stub issues land on `ConjugationServiceTests.swift:107` and `CitationAndWaznTests.swift:49`, each saying `.naqis has no stub: its backing is .unbuilt`. No issue lands in `ServiceFixtures.swift` |
| 7 | **`f1ddbce` undone**: break 6, with `sourceLocation` no longer handed to `#require` | no test fails differently. Both issues move to `ServiceFixtures.swift:86:13`, which shows the fix is what moves them. Where a helper's issue lands is only seen in the report. To pin it, a test would need a `Rig` with a missing stub, and `Rig.init` can't make one. I don't count it as a missing test |
| 8 | **the whole fix undone**: break 6, with `stubs[group]!` put back | the run crashes at `ServiceFixtures.swift:86` (`Unexpectedly found nil`), with signal code 5 and no summary line |
| 9 | `stub(_:)` hands back a fresh `StubConjugator` that the service never calls (the card's vetoable alternative) | 9 tests, among them `aWordThatCanExistReachesTheConjugator`, `bothTypesOfAGroupGoToTheSameConjugator`, `buildsTheChartInOneCall`, `formIPassesTheBabOn` and `goToTheSalimConjugatorOnTheReferenceRoot` |
| 10 | nāqiṣ's and ajwaf's stubs swapped | `bothTypesOfAGroupGoToTheSameConjugator` (`:146`) and the service file's `formVIIIWithATaaSwallowingFirstLetterIsNil` (`:107`). The citation file's test of the same name passes, which is first-pass finding 6 again |
| 11 | **`6a31cb9` undone in `ParseAxisLiveParityTests`**: its private `DumpedPlan` put back from the base | **nothing**: all 451 pass. This is expected, because the copy is identical (the first pass did the same for `PoolParityTests`) |
| 12 | break 11 and break 1 together | pools and relevance fail; the parse-row tests now pass. So on the unit's tree, the parse-row tests failing under breaks 1 and 2 shows that they read the shared decoder |
| 13 | `ConjugationServiceTests.swift` put back as it is on the base, the state at `c8d903b` | the SarfCore test build fails: `call can throw but is not marked with 'try'`. This confirms finding 2 with a build. The first pass only read the code |

The logs are `$TMPDIR/sprint-tidy-2-check2/b01.log` to `b13.log`, in the order above, with `core.log`, `quiz.log`
and `app.log` for the clean gates.

**Each first-pass finding, its final state.**

1. **Open, for the owner.** The fix round didn't change `dea9ae2`. The question is still *Needs the owner* 1. My
   pick is still keep.
2. **Open, for the owner.** Break 13 confirms it: SarfCore's tests don't build at `c8d903b`. *Needs the owner* 2
   now has both options. Squash `c8d903b` with `2806257` at merge if every commit has to build.
3. **Fixed** in `d855ce7`. `PromptCard` and `PromptPill` now name the tests that read them. The writer also brought
   `PromptCardContent` and `PromptCardSize` up to their callers (a new row under *Choices to veto*). I checked all
   four lines above.
4. **Fixed** in `f1ddbce`. Breaks 6 and 7 show each issue on its calling line, and back in the helper when the fix
   is undone.
5. **Answered.** It is under *Leaves for later*, with the merged line written out. It still applies, because
   `u/s5-2-5-3` hasn't reached `max` and `max`'s `DumpedPlan.swift` is still the base's.
6. **Answered.** It is under *Leaves for later*. Break 10 shows it again.

**New this pass.** One informational note, nothing to fix. The six standard plans in `plan-pools.json` all hold one
verb type, `salim` (break 3). So no parity test has a plan with two verb types. The fixture is generated and its
dump script is a shared file, so this isn't the unit's to change.

**The card against the diff.** The fix round's rows in *Picture*, *Files*, *For this kind of unit*, *Choices to veto*
and *Proof* match `d855ce7` and `f1ddbce`. Every *Proof* number for the fix round is one I got too, and so are the
two lines where break 18's issues land.

**Checklist items checked on the fix round:** 11, 18, 19, 20, 21, 22 (the new rows under *Choices to veto*), 24,
25 (gate 2 above), 26–29, 31. The fix round has nothing for the rest to check.

**Verdict:** findings 3 and 4 are fixed and 5 and 6 are answered. The unit is ready to merge once you answer
findings 1 and 2. Both are low, and neither needs another fix round.

### Recheck 1, 2026-11-10, on `98246f2`

**Status.** `git status --short` was empty before the first break and is empty after the last. Each break was put
back with `git checkout -- <file>`. The one probe file I added was deleted. No stash, no commit of a break.

**What changed since the second pass.** Only this card (`98246f2`). `git diff --stat 8bcd400 98246f2` lists the card
and nothing else. The writer added a note under *Needs the owner*, the re-run gates under *Proof*, a clause in
*Not checked*, and the sālim-only plans under *Leaves for later*. It left *Checker found* alone. The new lines are
right: the writer's logs give the counts it states, all 24 pools in `plan-pools.json` are `types: ["salim"]`, and
`dump-pool.mjs` is the script that writes the fixture.

**Gates, re-run by me on `98246f2`.** SarfCore: **460 tests in 91 suites passed**, 1 known issue, no warnings.
SarfQuiz: **451 in 71 suites passed**, 1 known issue, no warnings. App, through `agent-app-test.sh` on the clean tree:
**523 tests in 79 suites passed**, `** TEST SUCCEEDED **`. `smoke.mjs`: **502 passed, 0 failed**.
`export-content.mjs --check`: up to date. `unit-files.sh <worktree> 5e54cc3` lists the same files as before: the card,
32 files in the unit's own commits, and `ConjugationServiceTests.swift` in `wiring: tidy-2`.

**The three breaks nothing caught, made again.**

| # | break | now |
|---|---|---|
| 3 | `DumpedPlan` keeps only a plan's first verb type | still **nothing**: all 451 pass. The card names it, with its reason, under *Leaves for later*, not under *Not checked* |
| 7 | break 6 with `f1ddbce` undone | still **nothing** fails differently. Both issues land at `ServiceFixtures.swift:86:13`. **The second pass's reason doesn't hold.** It said `Rig.init` can't make a `Rig` with a missing stub. But lafīf is `.unbuilt` today, so `try rig.stub(.lafif)` is a missing stub on every `Rig`. I wrote a ten-line probe test: `try withKnownIssue { _ = try rig.stub(.lafif) } matching: { $0.sourceLocation?.line == line }`. It passed with the fix (`known issue at ZZCheckerProbeTests.swift:11:29`). It failed with `f1ddbce` undone (`ServiceFixtures.swift:86:13`, then `Known issue was not recorded`). I deleted the probe. So this break is a missing test (finding 8) |
| 11 | `ParseAxisLiveParityTests`' private `DumpedPlan` put back from the base | still **nothing**: all 451 pass. The copy is identical, so no test can tell them apart. This is not a missing test, but the card doesn't name it under *Not checked* |

**Gate 2, new breaks next to the fixed ones.**

| # | break | caught by |
|---|---|---|
| 14 | `Rig.allCalls` always gives `[]`. It sits beside `stub(_:)` (finding 4) | **nothing**: all 460 pass. `allCalls` is read only by eight `.isEmpty` checks, six in `ConjugationServiceTests` and two in `CitationAndWaznTests`, so no test ever sees it non-empty. With this break in, a service that asked a conjugator before answering `nil` would pass all eight. This is a missing test (finding 9) |
| 15 | `Rig.init` builds a stub for every group, the unbuilt one too. This is the other half of the contract `stub(_:)`'s doc states | 51 tests in 11 suites. Every `Rig()` throws `group lafif is declared unbuilt but has a conjugator` |
| 16 | `QuizSpecPrompt.pills` drops the Arabic half of the pronoun pill. This is one of the makers that `PromptPill`'s new line names (finding 3) | 7 app tests with 18 issues: `aSpecPromptDrawsTheSpecCard` (`QuizPromptSectionTests`, at both sizes) and six in `QuizSpecPromptTests`, including `thePillsAreTheWordSpecsFormAndCell` and `theCommandHasNoVoiceOrMoodPill`. So two readers the line names do read the pills |

The logs are in `$TMPDIR/sprint-tidy-2-check3/`: `r03.log`, `r07.log`, `r11.log`, `probe-fix.log`,
`probe-undone.log`, `n1.log`, `n2.log` and `n3-app.log`, with `core.log`, `quiz.log`, `app.log` and `smoke.log`
for the clean gates.

**Each finding, its final state.**

1. **Open, for the owner** (low). Nothing changed. My pick is still keep `dea9ae2`.
2. **Open, for the owner** (low). Nothing changed. Squash `c8d903b` with `2806257` at merge if every commit has to
   build.
3. **Fixed** in `d855ce7`. Break 16 shows that two of the readers the new `PromptPill` line names do read it.
4. **Fixed** in `f1ddbce`. The probe under break 7 shows the issue on the line that asked.
5. **Answered** under *Leaves for later*. It still applies until `u/s5-2-5-3` reaches `max`.
6. **Answered** under *Leaves for later*.
7. **Answered.** The sālim-only plans are now under *Leaves for later* (`98246f2`).

**New this round.**

8. **Low · item 25.** Break 7 can be caught after all. A test in the unit's own test folder could pin it:
   `rig.stub(.lafif)` inside `withKnownIssue`, matched on the issue's line, as the probe above did. The cost is
   that the test leans on lafīf being unbuilt. When lafīf's engine lands, the test fails loudly with
   `Known issue was not recorded`. Either add the test, or name break 7 under *Not checked* with that reason.
9. **Low · item 25. Not code this unit changed, but it is in one of its files.** Break 14: `Rig.allCalls` is never
   read positively, so the eight checks that nothing reached a conjugator rest on a helper that no test checks.
   This is the same kind of gap as finding 6. One positive read pins it, for example `#expect(rig.allCalls ==
   ["conjugate"])` in `aWordThatCanExistReachesTheConjugator`. Either add it, or name it under *Leaves for later*
   and *Not checked*.
10. **Low · gate 2 (ledger D4).** *Not checked* doesn't name the breaks that nothing catches. Break 3 is under
    *Leaves for later*. Breaks 7, 11 and 14 are named only here, in *Checker found*. Each needs a test that catches
    it (7 and 14 can have one) or a line under *Not checked* with its reason. Card lines are enough to close this.

**Checklist items checked this round:** 24, 25 (gate 2 above), 26–29, 31, and the card against `98246f2`. Nothing
else changed.

**Verdict:** not ready to merge yet. Nothing high or medium is open. Findings 1 and 2 wait on you, and neither
needs a fix round. But four breaks are still uncaught, 3, 7, 11 and 14, and none is named under *Not checked*. Two
of them, 7 and 14, could be caught by a test. One more round closes it, with two small tests or four card lines
(findings 8–10).

### Recheck 2, 2026-11-10, on `6dc7063`

**Status.** `git status --short` was empty before the first break and is empty after the last. Each break was put
back with `git checkout -- <file>`. The probe file I added was deleted. No stash, no commit of a break.

**What changed since recheck 1.** `2381aaa` adds one line to `formIXAsksTheConjugatorForItsName`:
`#expect(rig.allCalls == ["recognition"])`. It is the one read of `allCalls` that is not `.isEmpty`; the other
eight are. `6dc7063` changes the card only: the fix round's rows in *Picture*, *Files*, *For this kind of unit*,
*Choices to veto* and *Proof*, and a *Not checked* that names breaks 3, 7 and 11, each with a reason. It leaves
*Checker found* alone. Both commits end with the attribution line. The new line sits in the unit's own file, not in
the shared `ConjugationServiceTests`, so the unit still has one `wiring:` commit.

**Gates, re-run by me on `6dc7063`.** SarfCore: **460 tests in 91 suites passed**, 1 known issue, no warnings.
SarfQuiz: **451 in 71 suites passed**, 1 known issue, no warnings. App, through `agent-app-test.sh`: **523 tests in
79 suites passed**, `** TEST SUCCEEDED **`. That build had nothing to compile, because the fix round touched no file
the app builds. `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: up to date.
`unit-files.sh <worktree> 5e54cc3` lists the same files as before: the card, 32 files in the unit's own commits, and
`ConjugationServiceTests.swift` in `wiring: tidy-2`. The writer's fix-round logs give the numbers its *Proof* states.

**The four breaks nothing caught, made again.**

| # | break | now |
|---|---|---|
| 14 | `Rig.allCalls` always gives `[]` | **caught**: `formIXAsksTheConjugatorForItsName`, at `CitationAndWaznTests.swift:30:9`, with `(rig.allCalls → []) == ["recognition"]` |
| 3 | `DumpedPlan` keeps only a plan's first verb type | still nothing: all 451 pass. Named under *Not checked*, with its reason |
| 7 | `stub(_:)` no longer hands `sourceLocation` to `#require` | still nothing: all 460 pass. Named under *Not checked*, with its reason. The test it could have is a row under *Choices to veto* |
| 11 | `ParseAxisLiveParityTests`' private `DumpedPlan` put back from the base | still nothing: all 451 pass. Named under *Not checked*, with its reason |

**Gate 2, new breaks next to the fixed ones.**

| # | break | caught by |
|---|---|---|
| 17 | `allCalls` gathers only sālim's stub (`stubs[.salim]?.calls ?? []`). It is next to finding 9's fix | **nothing**: all 460 pass. The one positive read is a sālim call, so it pins "not always empty", not "every stub's calls". With break 18 in as well, the new line passes, and only `theEngineTriedAnswersItsGroupAndNothingElseChanges` (`WithEngineTests.swift:73`) fails (finding 11) |
| 18 | the service's `recognitionCitation(_:form:)` asks every conjugator and keeps the root's group's answer, so every answer stays the same | `formIXAsksTheConjugatorForItsName` at `:30:9`, with six `"recognition"`s where it expects one, and `theEngineTriedAnswersItsGroupAndNothingElseChanges`. The sālim stub's own read passes. So the new line sees a call the stub read can't |
| 19 | `stub(_:)` hands back a fresh `StubConjugator` for a missing group, with no issue. It is next to break 7, which the card names | **nothing**: all 460 pass. With nāqiṣ made unbuilt as well (r6's break 18), the run still fails, with 820 issues. But no issue says `has no stub`, and the citation file's `formVIIIWithATaaSwallowingFirstLetterIsNil`, which asks for nāqiṣ's stub, passes (finding 12) |

**Two probes, deleted after.** I put one test file with two tests in SarfCore's test folder.

- After a mudaaf root's Form IX citation, as `formIXIsNilWhereTheConjugatorHasNoStems` asks it,
  `#expect(rig.allCalls == ["recognition"])`. It passes on the clean tree and fails under break 17 with
  `(rig.allCalls → []) == ["recognition"]`.
- Recheck 1's probe: `try withKnownIssue { _ = try rig.stub(.lafif) } matching: { $0.sourceLocation?.line == line }`.
  It passes on the clean tree and fails under break 19 with `Known issue was not recorded`.

The logs are in `$TMPDIR/sprint-tidy-2-check4/`: `r14.log`, `r03.log`, `r07.log`, `r11.log`, `n1.log` (break 17),
`n2.log` (18), `n1n2.log` (17 and 18), `n3.log` (19), `n3b18.log` (19 with nāqiṣ unbuilt), and `probe-clean.log`,
`probe-n1.log`, `probe-n3.log`, with `core.log`, `quiz.log`, `app.log`, `smoke.log` and `unit-files.txt` for the
clean gates.

**Each finding, its final state.**

1. **Open, for the owner** (low). Nothing changed. My pick is still keep `dea9ae2`.
2. **Open, for the owner** (low). Nothing changed. Squash `c8d903b` with `2806257` at merge if every commit has to
   build.
3. to 7. As recheck 1 left them: 3 and 4 fixed; 5, 6 and 7 answered. Nothing this round touches them.
8. **Answered.** The writer took the card line. Break 7 is under *Not checked* with its reason: the brief's test
   count, and a test that leans on lafīf being unbuilt. The test it declined is a row under *Choices to veto*. Break
   7, made again, still fails nothing, as the line says. See finding 12.
9. **Fixed** in `2381aaa`. Break 14 now fails a test, and break 18 shows the line catching a stray call that the
   stub read misses. See finding 11.
10. **Fixed** in `6dc7063`. *Not checked* names breaks 3, 7 and 11, each with its reason, and says break 14 is caught.
    Breaks 3 and 11, made again, still fail nothing, as named.

**New this round.**

11. **Low · item 25.** Break 17: the new read pins only half of `allCalls`. It reads a sālim call, so an `allCalls`
    that gathers sālim's stub alone passes all 460, and with that in, break 18 gets past the new line. *What it is*
    says the helper "is pinned", which says more than the test does. One more line pins the rest, in the unit's own
    file and with no new test: `#expect(rig.allCalls == ["recognition"])` in
    `formIXIsNilWhereTheConjugatorHasNoStems`, where the mudaaf stub is asked. The first probe shows it catches
    break 17. Or name break 17 under *Not checked*.
12. **Low · item 25.** Break 19: no test pins that a missing stub is an issue at all, not only where the issue lands.
    Break 7's line under *Not checked* says "the issue still fails its test, names the group", but a silent stand-in
    passes all 460, so that rests on the same untested path. The test the writer declined catches breaks 7 and 19
    both (the second probe). Either add it, or widen break 7's line to say that no test asks for a missing stub, so
    neither the issue's line nor the issue itself is pinned.

**Checklist items checked this round:** 19, 20, 21, 24, 25 (gate 2 above), 26–29, 31, and the card against
`6dc7063`. Nothing else changed.

**Verdict:** not ready to merge yet. Nothing high or medium is open. Findings 1 and 2 wait on you and need no fix
round. Breaks 17 and 19 fail nothing, and the card doesn't name them. The next round is the third and last (ledger
D4): one line in `CitationAndWaznTests.swift` and one card line close both. After it, any break still uncaught is
named under *Not checked* and the unit merges.

### Recheck 3, 2026-11-10, on `b58c8a7`

**Status.** `git status --short` was empty before the first break and is empty after the last. Each break was put
back with `git checkout -- <file>`. I added no probe file this time. No stash, no commit of a break.

**What changed since recheck 2.** Three code commits and the card. `c67b35e` adds one line to
`formIXIsNilWhereTheConjugatorHasNoStems`: `#expect(rig.allCalls == ["recognition"])`, the line finding 11 asked for.
`7ce859d` gives `aTypeWithNoEngineHasNone` a two-line doc comment and a `withKnownIssue` around `try rig.stub(.lafif)`,
matched on the message (`lafif has no stub`) and on the issue's file. `e8acf62` names that test in `stub(_:)`'s
`Used by:`. `b58c8a7` changes the card only, and leaves *Checker found* alone. All four end with the attribution
line. Both test files are the unit's own, so the unit still has one `wiring:` commit.

**Gates, re-run by me on `b58c8a7`.** SarfCore: **460 tests in 91 suites passed**, **2 known issues**: the new one at
`CitationAndWaznTests.swift:60:29`, with `.lafif has no stub: its backing is .unbuilt`, and the old one in
`aRootFormMissingFromTheCorpusFailsTheTest`. I rebuilt both changed test files to see the compiler's output: no
warnings. SarfQuiz: **451 in 71 suites passed**, 1 known issue. App, through `agent-app-test.sh`: **523 tests in 79
suites passed**, `** TEST SUCCEEDED **`, no compiler warnings in the log. `smoke.mjs`: **502 passed, 0 failed**.
`export-content.mjs --check`: up to date. `unit-files.sh <worktree> 5e54cc3`: the card, the same 32 files in the
unit's own commits, and `ConjugationServiceTests.swift` in `wiring: tidy-2`. Each number is the one the card's *Proof*
gives for fix round 3.

**The breaks nothing caught, made again.**

| # | break | now |
|---|---|---|
| 17 | `allCalls` gathers only sālim's stub (`stubs[.salim]?.calls ?? []`) | **caught**: `formIXIsNilWhereTheConjugatorHasNoStems` at `CitationAndWaznTests.swift:38:9`, with `(rig.allCalls → []) == ["recognition"]` |
| 19 | `stub(_:)` hands back a fresh `StubConjugator` for a missing group, with no issue | **caught**: `aTypeWithNoEngineHasNone` at `:59:28`, `Known issue was not recorded` |
| 7 | `stub(_:)` no longer hands `sourceLocation` to `#require` | **caught**: `aTypeWithNoEngineHasNone` fails twice. The issue lands at `ServiceFixtures.swift:87:13`, which the matcher doesn't take, and then `:59:28` says `Known issue was not recorded` |
| 18 | `recognitionCitation(_:form:)` asks every conjugator and keeps the root's group's answer | caught three times: both `allCalls` reads (`:30:9` and `:38:9`, six `"recognition"`s each) and `theEngineTriedAnswersItsGroupAndNothingElseChanges` (`WithEngineTests.swift:73:9`) |
| 17 + 18 | the two together | only `theEngineTriedAnswersItsGroupAndNothingElseChanges` (`:73:9`), as *Not checked* says. The writer didn't run it again; I did |
| 3 | `DumpedPlan` keeps only a plan's first verb type | still nothing: all 451 pass. Named under *Not checked*, with its reason |
| 11 | `ParseAxisLiveParityTests`' private `DumpedPlan` put back from the base | still nothing: all 451 pass. Named under *Not checked*, with its reason |

**Gate 2, new breaks next to the fixed ones.**

| # | break | caught by |
|---|---|---|
| 20 | Form IX's name falls back to sālim's conjugator when the root's own says `nil` (`?? conjugators[.salim]?.recognitionCitation(…)`). That is the silent default the house rules forbid. It is next to finding 11's line | `formIXIsNilWhereTheConjugatorHasNoStems` at `:38:9`, with two `"recognition"`s: the line `c67b35e` added. Also `CorpusLoaderTests.aNullCitationIsNoCitation` (`:122`), which gets `اِكْتَبَّ يَكْتَبُّ` where it expects `nil` |
| 21 | Form IX's name always asks sālim's conjugator, whatever the root's group | not the new line: one recognition call is made, so `allCalls` is still `["recognition"]`. `CorpusLoaderTests` catches it twice, in `formIXIsNamedByTheCorpus` (`:114`) and `aNullCitationIsNoCitation` (`:122`). So `allCalls` pins how many calls were made, not which stub took them, and the corpus tests pin the routing |
| 22 | the missing-stub issue drops the group's name (`"no stub: its backing is .unbuilt"`). It is next to finding 12's test | `aTypeWithNoEngineHasNone`: the issue lands at `:60:29` but doesn't match the message, so it is a plain failure, and then `:59:28` says `Known issue was not recorded` |

The logs are in `$TMPDIR/sprint-tidy-2-check5/`: `r17.log`, `r19.log`, `r07.log`, `r18.log`, `r17r18.log`, `r03.log`,
`r11.log`, `n1.log` (break 20), `n2.log` (21) and `n3.log` (22), with `core.log`, `core-build.log`, `quiz.log`,
`app.log`, `smoke.log` and `unit-files.txt` for the clean gates.

**The card against the diff.** The fix round's rows in *Picture*, *Files*, *For this kind of unit*, *Choices to veto*
and *Proof* match `c67b35e`, `7ce859d` and `e8acf62`. Every *Proof* number for fix round 3 is one I got too, and so
are the lines where breaks 17, 19 and 7 land. Break 7's issue is at `:87:13` on this tree, and the writer's log has
`:86:13` because it was taken before `e8acf62`, as the card says.

**Each finding, its final state.**

1. **Open, for the owner** (low). Nothing changed. `dea9ae2` is still *Needs the owner* 1. My pick is still keep.
2. **Open, for the owner** (low). Nothing changed. Squash `c8d903b` with `2806257` at merge if every commit has to
   build.
3. to 10. As recheck 2 left them: 3, 4, 9 and 10 fixed; 5, 6, 7 and 8 answered. Nothing this round touches them.
   Finding 8 was answered with a card line; the test it offered is now in, under finding 12.
11. **Fixed** in `c67b35e`. Break 17 now fails `:38:9`, and break 20 shows the same line catching a fallback call.
12. **Fixed** in `7ce859d`. Breaks 19, 7 and 22 each fail `aTypeWithNoEngineHasNone`: a silent stand-in, an issue in
    the helper's file, and an issue without the group's name. `e8acf62` names the test in `stub(_:)`'s `Used by:`.

**New this round.**

13. **Low · item 22.** The matcher in `aTypeWithNoEngineHasNone` reads the issue's file, not its line
    (`CitationAndWaznTests.swift:61–63`). That is a choice the writer made against the line match the checker's
    probes used. It has a row under *Choices to veto*, but no `CHOICE:` comment where it applies, which item 22 also
    asks for. It is one comment line, and it changes nothing a test checks. There is no fix round left (ledger D4),
    so it can go in at merge or wait for a later tidy.

**Checklist items checked this round:** 11, 18, 19, 20, 21, 22 (finding 13), 24, 25 (gate 2 above), 26–29, 31, and
the card against `b58c8a7`. Nothing else changed.

**Verdict:** ready to merge. This was the last check (ledger D4). Nothing high or medium is open. Breaks 7, 17 and 19 are
caught now, and so are the three new ones. Still open when it merges:

- Findings 1 and 2, both low, both yours: keep or drop `dea9ae2`, and squash `c8d903b` with `2806257` or not. My
  picks: keep, and squash if every commit has to build.
- Finding 13, low: one `CHOICE:` comment on the matcher.
- Breaks 3 and 11 still fail no test. *Not checked* names both, with their reasons: no dumped plan has two verb
  types, and an identical private decoder can't be told apart from the shared one. Breaks 17 and 18 made together
  get past both `allCalls` reads, and only `WithEngineTests` catches the pair, as *Not checked* says.

## Wiring

`wiring: tidy-2` (`2806257`) changes one shared file, `ConjugationServiceTests.swift`:

```diff
@@ -75 +75 @@ struct PreconditionTests {
-    @Test func aWordThatCanExistReachesTheConjugator() {
+    @Test func aWordThatCanExistReachesTheConjugator() throws {
@@ -77 +77 @@ struct PreconditionTests {
-        #expect(rig.stub(.salim).calls == ["conjugate"])
+        #expect(try rig.stub(.salim).calls == ["conjugate"])
@@ -90 +90 @@ struct PreconditionTests {
-    @Test func aPassiveOfAVerbWithoutAnObjectIsNil() {
+    @Test func aPassiveOfAVerbWithoutAnObjectIsNil() throws {
@@ -94 +94 @@ struct PreconditionTests {
-        #expect(rig.stub(.salim).calls == ["conjugate"])
+        #expect(try rig.stub(.salim).calls == ["conjugate"])
@@ -104 +104 @@ struct PreconditionTests {
-    @Test func formVIIIWithATaaSwallowingFirstLetterIsNil() {
+    @Test func formVIIIWithATaaSwallowingFirstLetterIsNil() throws {
@@ -107 +107 @@ struct PreconditionTests {
-        #expect(rig.stub(.naqis).calls == ["conjugate"])
+        #expect(try rig.stub(.naqis).calls == ["conjugate"])
@@ -143 +143 @@ struct RoutingTests {
-    @Test func bothTypesOfAGroupGoToTheSameConjugator() {
+    @Test func bothTypesOfAGroupGoToTheSameConjugator() throws {
@@ -146 +146 @@ struct RoutingTests {
-        #expect(rig.stub(.ajwaf).calls == ["conjugate", "conjugate"])
+        #expect(try rig.stub(.ajwaf).calls == ["conjugate", "conjugate"])
@@ -172 +172 @@ struct FullTableTests {
-        #expect(rig.stub(.salim).calls == ["table"])
+        #expect(try rig.stub(.salim).calls == ["table"])
@@ -191 +191 @@ struct FullTableTests {
-        #expect(rig.stub(.salim).calls == ["table"])
+        #expect(try rig.stub(.salim).calls == ["table"])
@@ -227 +227 @@ struct DerivedNounTests {
-    @Test func aFormIMasdarIsTheRecordedOne() {
+    @Test func aFormIMasdarIsTheRecordedOne() throws {
@@ -229 +229 @@ struct DerivedNounTests {
-        #expect(rig.stub(.salim).calls.isEmpty)
+        #expect(try rig.stub(.salim).calls.isEmpty)
@@ -232 +232 @@ struct DerivedNounTests {
-    @Test func aFormIMasdarThatWasNotRecordedIsNil() {
+    @Test func aFormIMasdarThatWasNotRecordedIsNil() throws {
@@ -237 +237 @@ struct DerivedNounTests {
-        #expect(rig.stub(.salim).calls.isEmpty)
+        #expect(try rig.stub(.salim).calls.isEmpty)
```

## Leaves for later

Problems I saw on the way. None of them is in this brief, so I left each line alone.

- **`MidadShadow.swift`, `.midadShadow(_:in:)`** still says "the gallery's shadow section". `PromptCard` and
  `SheetSurface` call it too (d3b's *Needs the owner* 7). The file is generated, so the line has to change in
  `generate-tokens.mjs`, which is a shared file.
- **`LexiconService.root(forKey:)`** also says "history replay, the Tables screen". In the app, neither calls it
  today: Tables reads `lexicon.roots`, history replay isn't built yet, and only the tests' `TablesRig` asks by key.
  The line could be cut down to its real callers.
- **`MoreCopy.licencesSubtitle(_:)` and `versionValue(_:)`** have no `Used by:`. s8a's checker mentions them beside
  finding 10.
- **`QuestionSamples`' five `…JSON` constants** have no doc comment.
- **One plan decoder, still two shapes.** `PlanDraftParityTests` keeps its own `DumpedPlan`, but it reads a
  different fixture, where `count` is a `QuizPlan.Length`. `DumpedRetiredRow` is written twice, in
  `RelevanceParityTests` and `ParseAxisLiveParityTests`.
- **`Segment`** has no `Used by:`, and neither do `AnswerState`'s look members (`fill(on:)`, `borderColor`, …).
- **Two known costs written as `CHOICE:`** where checklist 22 asks for `ACCEPTED TRADE-OFF:`: the tanween below
  `Pill` (d3-0's checker) and the `Mirror` test in `QuizPromptSectionTests` (s4-11's finding 6).
- **A Swift warning that was already there:** `ChartPickersSection.swift:43` passes a non-`Sendable` `write` to a
  `@Sendable` closure.
- **Four `stub(_:)` reads that pin nothing** (checker finding 6). `aConjugableFormNeverAsksForStems`, the citation
  file's `formVIIIWithATaaSwallowingFirstLetterIsNil`, `aFormIMasdarIsTheRecordedOne` and
  `aFormIMasdarThatWasNotRecordedIsNil` check `calls.isEmpty` or `!calls.contains("recognition")`. They pass
  whichever stub answers, so they don't show which conjugator a call reached. Other checks in those files caught
  the checker's breaks 7 and 9. Pinning them means asserting on the stub that should answer as well.
- **For the merge with `u/s5-2-5-3`** (checker finding 5). That branch also edits `DumpedPlan.swift`'s `Used by:`
  line: it adds `SetupCounterCountTests` and keeps the `FUTURE FIX`. The merged line should name all four readers,
  `PoolParityTests`, `ParseAxisLiveParityTests`, `RelevanceParityTests` and `SetupCounterCountTests`, and drop the
  `FUTURE FIX`.
- **No dumped plan has two verb types** (the checker's second-pass note). All six standard plans in
  `plan-pools.json` are `types: ["salim"]`, so a `DumpedPlan` that kept only a plan's first verb type would pass every
  parity test. A plan that ticks two types, sālim and ajwaf say, in `dump-pool.mjs` would pin it. The script and the
  fixture are shared files, so that is the owner's change.
- **The rest of `ServiceFixtures.swift` has no `Used by:`**: `StubConjugator`, `Rig`, `Rig.allCalls`, `testRoot`
  and `Shapes`. Only `stub(_:)` was in this brief.
- **`FUTURE FIX` closed:** *one plan decoder* (`DumpedPlan.swift`). None added.
