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

## What it is

The lows that twelve Wave 1 and 2 cards left in files that weren't theirs. Most are comments: 44 `Used by:` lines
that missed a caller, and three missing `CHOICE:` comments. Two touch test code: the pool and parse-row parity tests
now read the shared `DumpedPlan`, and `Rig.stub(_:)` fails the test that asks for a missing stub instead of crashing
the whole SarfCore run. Nothing the app does changes, and every test count is the same as before.

## Picture

```
brief item                 card it came from                      commit    files
1  eleven Used by lines    s4-11 · Needs the owner 1              42bcba0   Terms · PromptCard · LexiconService · RenderedView(+Difference)
2  quizType's Used by      s3-3 · Needs the owner                 7106c4c   QuestionCategory
   one DumpedPlan          s3-3 · FUTURE FIX, one plan decoder    6a31cb9   DumpedPlan · PoolParityTests · ParseAxisLiveParityTests
3  the made-up root        skeleton-builders · Needs the owner    78c0715   Root · RootForm
4  QuestionSamples         skeleton-run · Needs the owner         d05bd15   QuestionSamples
5  Rig.stub crash          r6 · finding 5                         c8d903b   ServiceFixtures · CitationAndWaznTests
                                                                  2806257   ConjugationServiceTests (wiring)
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
| SarfCore tests `ServiceFixtures.swift` | `Rig.stub(_:)` throws through `#require`, naming the group; a doc comment with `Used by:` | `CitationAndWaznTests`, `ConjugationServiceTests` |
| SarfCore tests `CitationAndWaznTests.swift` | `try` on its five `stub(_:)` calls | |
| SarfCore tests `ConjugationServiceTests.swift` *(wiring)* | `try` on its eight `stub(_:)` calls; six tests now `throws` | |
| SarfCore tests `AjwafChartAuditTests.swift` | the two plain comments are `CHOICE:`s that say the choice | the comments only |
| `Features/More/MoreLicencesPage.swift`, `MoreWording.swift` | `LicenceText` and `licenceUnreadable(_:)` have `Used by:` | the comments only |
| `DesignSystem/Components/PromptCard.swift` | `PromptCard`, `PromptCardContent`, `PromptCardSize`, `PromptPill` name the Quiz prompt views | the comments only |
| `DesignSystem/Components/` `VerdictMark`, `AnswerState`, `Pill`, `Meter`, `SignText`, `Hint`, `SectionLabel`, `MidadButton`, `SegmentedRow`, `RootTiles` | d3-0's pieces: 15 `Used by:` lines brought up to their callers | the comments only |
| `DesignSystem/Components/` `Chip`, `FlowLayout`, `AxisStack`, `AxisGroup` | 5 `Used by:` lines d3c's checker named | the comments only |
| `AwzanTests/RenderedView.swift`, `RenderedViewDifference.swift`, `RenderedViewArea.swift` | `Used by:` lines list every test that draws through them | the comments only |

## Read these first

- `Rig.stub(_:)` (`ServiceFixtures.swift`). This is the one change to how a test runs. A missing stub is now a recorded
  issue with its cause, `.naqis has no stub: its backing is .unbuilt`, and the run goes on.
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
| 1 | `PromptCard`, `PromptCardContent`, `PromptCardSize`, `PromptPill` miss the five Quiz views and `QuizPromptSection` | s4-11 | fixed. `PromptCard` loses "Built for the quiz's prompt section" |
| 1 | `LexiconService.root(forKey:)` misses `QuizPromptWords`, `QuizPromptPreview` | s4-11 | fixed (see *Leaves for later* on its other two names) |
| 1 | `RenderedView` misses `QuizPromptSectionTests` | s4-11 | fixed. It now lists all 24 test files that draw through it, which closes d3b's and d3c's rows for it too |
| 1 | `RenderedView.difference(from:)` misses `QuizPromptSectionTests` | s4-11 | fixed |
| 2 | `QuestionCategory.quizType` misses relevance | s3-3 | fixed |
| 2 | `PoolParityTests` and `ParseAxisLiveParityTests` keep private `DumpedPlan`s | s3-3 | fixed. Both read the shared one, and the `FUTURE FIX` is closed |
| 3 | `Root.init(radicals:verbType:forms:)`, `RootForm.init(bab:…)` miss the made-up root | skeleton-builders | fixed |
| 4 | `QuestionSamples`' lines name only the storage tests | skeleton-run | fixed. That card named 7 run tests; the lines also missed 10 grading, tip and glossary tests, now named |
| 5 | `Rig.stub(_:)` force-unwraps | r6 | fixed, as the card suggested. Proven by re-making r6's break 18 (*Proof*) |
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

**Not checked:** I didn't build each commit on its own. `c8d903b` is known not to build SarfCore's tests until
`2806257` lands (*Needs the owner* 2). A caller reached only through a key path, a protocol or a generic could be
missing from a `Used by:` line, because grep looks for names. I took no screenshots and opened no previews: only
comments changed in the app.

## Checker found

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
- **`FUTURE FIX` closed:** *one plan decoder* (`DumpedPlan.swift`). None added.
