# prep-app · the app's tests import SarfQuiz, and SarfQuiz's tests read fixtures

*Branch `u/prep-app` · merged into `max` at `<commit>` · kind: Prep*

## Needs the owner

**One choice: how the SarfQuiz link is checked** (the checker's finding 1). In a Debug build no app test needs the
link: the tests reach SarfQuiz through the app they run in. So no ordinary test fails when the link goes. I built
(b) as the default. Veto it for (a) or (c):

- **(a) No test.** Delete `PackageLinkTests.swift` and log the link as a declaration nothing checks.
  For: no test tied to how Xcode builds. Against: the project file reverted to `ea31643` (the whole link gone)
  passes every gate.
- **(b) Built: `PackageLinkTests`.** It checks that each package the tests import is loaded as a framework of its
  own (`SarfQuiz_…_PackageProduct.framework`), which Xcode does for a product linked into two targets.
  For: the whole link removed now fails it (break 1). Against: it checks Xcode's build behaviour, not a quiz fact.
  It misses a half-broken entry (break 3: build file `…38` points at a missing ID; break 16: `…37` dropped from
  the list). In both, Xcode fills the link back in from the other half, and the test bundle still links SarfQuiz's
  framework (`otool -L`).
- **(c) A script check.** A script reads `project.pbxproj` and checks that AwzanTests' list names SarfQuiz, and
  `agent-app-test.sh` runs it. For: it catches breaks 1, 3 and 16. Against: a new file in `ios/tools/` and a change
  to the gate script, both outside this unit's files, and a text match on a hand-kept file.

The app tests hung on the agents' simulator while this unit was being written. The orchestrator's commit `3113731`
on this branch fixed that, and the gate now passes (see *Proof*).

## What it is

Two pieces of set-up for the screen and logic units. First, the app's test target `AwzanTests` now links the
`SarfQuiz` product the same way it links `SarfCore`, so a screen model's tests can use quiz types directly. Second,
`SarfQuiz`'s test target gets a `Fixtures` folder, copied into its test bundle. That folder is for the JS dumps the
Swift must match, and `Fixture.data(named:)` reads one by name.

## Picture

```
Awzan.xcodeproj                                      AwzanTests
  AwzanTests.packageProductDependencies               SavedPlanReplayTests
    35 SarfCore ── build file 36                         AppModel.playableTypes ─┐
    37 SarfQuiz ── build file 38   ← new                                         ▼
                         │                               QuizPlan.restore(from:playableTypes:)  (SarfQuiz)
                         │ makes SarfQuiz its own
                         ▼ framework in Awzan.app     PackageLinkTests
  Awzan.app/Frameworks/SarfQuiz_…_PackageProduct ◀──── is it loaded? (and SarfCore's)

SarfQuiz/Package.swift
  SarfQuizTests  resources: [.copy("Fixtures")]   ← new
                         │ copied whole into the test bundle
                         ▼
  Tests/SarfQuizTests/Fixtures/        ◀── written by a script in web-prototype/tools/  (none yet)
     README.md
                         ▲
  Fixture.data(named:) ──┘  reads one by file name; a missing file fails the calling test
     used by FixtureTests (and later every test against a JS dump)
```

## Builds on

- `QuizPlan`, `QuizPlan.restore(from:playableTypes:)`, `RestoredPlan`, `DroppedChoice`, `PlanAxis` (S2.1).
- `AppModel.playableTypes`, `Settings(defaults:)`, the `.mahmuzVerbs` setting (S1.1).

## Files

| file | owns | used by |
|---|---|---|
| `ios/Awzan.xcodeproj/project.pbxproj` | `AwzanTests` links `SarfQuiz`: product dependency `…37`, build file `…38` in its Frameworks phase | every app test that imports `SarfQuiz` |
| `ios/AwzanTests/SavedPlanReplayTests.swift` | a saved plan replayed with the app's playable types | gate 1 |
| `ios/AwzanTests/PackageLinkTests.swift` | each package the app's tests import is loaded as its own framework | gate 1; fails when the link goes |
| `ios/Packages/SarfQuiz/Package.swift` | `SarfQuizTests` gets `resources: [.copy("Fixtures")]`, with a note to clean after changing it. The header now names `Models`. | `Fixture` |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/README.md` | what goes in the folder, and the rule that a script writes each file | whoever adds the first dump |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixture.swift` | `Fixture.data(named:)` | `FixtureTests`, later every test against a JS dump |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/FixtureTests.swift` | the folder reaches the bundle; a missing name fails, at the test that asked | gate 1 |

## Read these first

- **`project.pbxproj`, objects `…37` and `…38`.** Each sits beside its SarfCore twin (`…35`, `…36`) and has the same
  shape. They are the next free IDs after `…36`.
- **`SavedPlanReplayTests.aReplayLeavesOutWhatTheAppHoldsBack`.** This is the test that imports `SarfQuiz`. It
  replays a plan saved with sālim and mahmūz using the app's own `playableTypes`. Mahmūz is left out and reported
  while the switch is off, and kept once it is on.
- **`Fixture.data(named:sourceLocation:)`.** It takes the file name with its extension. `sourceLocation` makes the
  failure point at the test that asked, not at the helper.
- **`FixtureTests.aMissingFixtureFailsTheTest`.** `withKnownIssue` passes only if the failure names the missing file
  and is reported in `FixtureTests.swift`.
- **`PackageLinkTests.eachPackageTheTestsImportIsItsOwnFramework`.** The one test that fails when the link goes. Its
  `ACCEPTED TRADE-OFF` comment says what it really checks. This is the choice under *Needs the owner*.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| The test proving the link replays a saved plan with `AppModel.playableTypes`. It spans app and SarfQuiz, and Home, Results and Practice will call it the same way. | Check the glossary words the Tables pickers show. That is near a tautology, because `TablesSegments` is built from `term`. | no |
| That test compares `dropped.map(\.axis)` and `dropped.map(\.value)`, because `DroppedChoice`'s init is internal to SarfQuiz. An `ACCEPTED TRADE-OFF` comment in the test says so. | make that init public (a SarfQuiz source change, outside this unit's files) | no |
| The link is checked by `PackageLinkTests`, which looks for each package's framework among the loaded ones (option (b) under *Needs the owner*) | (a) no test, logged; (c) a script that reads `project.pbxproj` | no |
| `PackageLinkTests` checks SarfCore as well as SarfQuiz, one test with a case for each | check SarfQuiz only, the link this unit added | no |
| `Fixture.data(named:)` takes the whole file name (`plan-pools.json`) and returns raw `Data`. Each test decodes it its own way. | take a bare name and assume `.json`, or offer a typed `decoded(_:named:)` | yes, every fixture test |
| The folder is `.copy`'d: it keeps its layout, and the README is bundled too. This matches SarfCore's resources. | `.process`, which flattens the folder and may change files | yes |
| The fixture proof reads the folder's own README, not a JS dump. No script writes a dump yet, and the README forbids hand-written ones. | a small JSON written by hand | no |
| The README's example name, `plan-pools.json`, is only an example | name no example | no |

## Proof

*Run again on `dacd462`, after the checker's findings were fixed.*

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`, after `swift package clean`: **47 tests in 8 suites
  pass** (45 before), with 1 known issue, which is the deliberate missing fixture.
- `xcodebuild -list -project <worktree>/ios/Awzan.xcodeproj` still reads the project: targets `Awzan` and
  `AwzanTests`, schemes `Awzan`, `SarfCore` and `SarfQuiz`. `plutil -lint` says OK.
- `ios/tools/agent-app-test.sh <worktree>`, as fixed by `3113731`: **104 tests in 8 suites pass**
  (`** TEST SUCCEEDED **`, exit 0). That is 102 on `max`, plus `aReplayLeavesOutWhatTheAppHoldsBack`, plus
  `PackageLinkTests` (one test, two cases: SarfCore and SarfQuiz). The first round had 103 in 7.
- Before that fix, the same script ran twice here. Both times everything built and linked, then the run hung before
  connecting (exit 65). The test host was stuck in dyld's `open()` on the DerivedData under `~/Desktop`. The same
  tests passed when built outside `~/Desktop`, which is what the fix does.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: 234 tests in 48 suites pass. SarfCore is unchanged.
- Linked into two targets, SarfQuiz is now built as a dynamic framework inside the app
  (`Awzan.app/Frameworks/SarfQuiz_…_PackageProduct.framework`), as SarfCore already was. Before this unit it was
  linked statically.
- **Before the link,** `import SarfQuiz` in the test already compiled, because the module sits in the shared
  products folder. The test bundle also linked, through the app's `Awzan.debug.dylib`. So in a Debug build the link
  states the dependency rather than enabling it. The one compile error before the link was `DroppedChoice`'s
  internal init. What the link does change is how SarfQuiz is built, and `PackageLinkTests` checks that.
- Three breaks the writer made to `Fixture.swift` in the first round, each run and then undone:
  1. A missing file returns empty `Data`. `aMissingFixtureFailsTheTest` fails ("Known issue was not recorded").
  2. The failure message drops the file name. `aMissingFixtureFailsTheTest` fails (the matcher rejects the issue).
  3. The lookup ignores the `Fixtures` subfolder. `theFolderIsInTheTestBundle` fails (README not found).
- The checker's uncaught breaks, made again by the writer after the fixes, each run and then undone:

  | checker's # | break | now |
  |---|---|---|
  | 1 | `project.pbxproj` back to `ea31643` (the whole link removed), incremental build | **caught**: `PackageLinkTests`, the SarfQuiz case |
  | 3 | build file `…38` points at the missing ID `…39` | not caught. The test bundle still links `SarfQuiz_…_PackageProduct` (`otool -L`). |
  | 16 | only `…37` removed from AwzanTests' `packageProductDependencies` | not caught. The test bundle still links `SarfQuiz_…_PackageProduct` (`otool -L`). |
  | 10 | `sourceLocation` not passed on to `#require` | **caught**: `aMissingFixtureFailsTheTest` ("Known issue was not recorded") |

- Stale build output, tried in the SarfQuiz package. With `.copy` changed to `.process` and built, the bundle held
  `README.md` at its root and also the old `Fixtures/README.md`. Changed back and built, the root `README.md`
  stayed. `swift package clean` cleared it. A file added to `Fixtures/`, built, then deleted and built again was gone
  from the bundle.

**Not checked:** break 1 was not run again on a fresh build folder; the incremental run already failed it. A Release
test build, with or without the link, was not tried. The app's launch time and size after SarfQuiz became a dynamic
framework were not measured. `docs/max/MAP.md` was not regenerated, because `docs/` is not this unit's.

## Checker found

*By the checker, on `572b52a`. Nothing in the code was changed.*

**Gates, run again by the checker.** All match the card.

- SarfQuiz: 47 tests in 8 suites pass, 1 known issue (the deliberate missing fixture). 45 before: a count of
  `@Test` in the other five files gives 45.
- SarfCore: 234 tests in 48 suites pass.
- App, through `agent-app-test.sh`: 103 tests in 7 suites pass, `** TEST SUCCEEDED **`. The new test ran and passed.
  102 before: a count of `@Test` in the other five files gives 102.
- `xcodebuild -list` reads the project: targets `Awzan` and `AwzanTests`, schemes `Awzan`, `SarfCore`, `SarfQuiz`.
  `plutil -lint` says OK.
- After all the breaks, `git status --short` is empty, as it was before. All gates were run again and pass.

**Findings**, most serious first.

1. **Medium: nothing checks the link.** If the link is removed, every gate stays green. That holds for the whole
   removal (break 1, also on a fresh build folder), for a build file pointing at a missing ID (break 3), and for
   only the product dependency removed (break 16). It also holds with the debug dylib off
   (`ENABLE_DEBUG_DYLIB=NO`). `SavedPlanReplayTests` is a real test, but it does not prove the link. The card says
   this under *Proof* ("states the dependency rather than enabling it"), but *Needs the owner* says "Nothing". The
   owner should choose one of these:
   - (a) Accept that the link is a declaration that nothing tests, and say so under *Leaves for later*. For
     example: `SarfCore`'s link is load-bearing (break 4 lost it and the test bundle failed to link). `SarfQuiz`'s
     is not.
   - (b) Add an app test that SarfQuiz loads as its own framework. That pins a build detail, not a domain fact.
   - (c) Add a project check in a script that `AwzanTests` lists `SarfQuiz`.

   Writer: built (b) as the default in `51afdd1` (`PackageLinkTests`), and put the choice under *Needs the owner*
   with (a) and (c). Break 1 now fails it. Breaks 3 and 16 still pass: in both the test bundle still links
   SarfQuiz's framework, so the link is still in effect. Only (c) would catch those two.
2. **Low: a resource break can hide in an incremental build.** With `.copy` changed to `.process` (break 6), the
   first run passed, because the old `Fixtures/README.md` was still in `.build`. The break failed only after the
   test bundle was deleted. The same goes for a fixture taken out of the folder: it stays in the built bundle until
   a clean build. This is worth one line in the README or under *Leaves for later*.

   Writer: the first half reproduced and is now a comment on the `resources:` line (`dacd462`): after changing it,
   run `swift package clean`. The second half did not: a file added to `Fixtures/`, built, then deleted and built
   again was gone from the bundle (see *Proof*).
3. **Low: `sourceLocation` is not tested.** If `Fixture.data` stops passing it on (break 10), the failure points at
   `Fixture.swift` and no test notices. `aMissingFixtureFailsTheTest` could also match
   `issue.sourceLocation?.fileName == "FixtureTests.swift"`.

   Writer: done, in `410cbc5`. Break 10 now fails `aMissingFixtureFailsTheTest`.
4. **Low: a choice has no comment where it applies (item 22).** `SavedPlanReplayTests` compares
   `dropped.map(\.axis)` and `dropped.map(\.value)` instead of `DroppedChoice` values. The card gives the reason
   (the init is internal), but the test has no comment saying so. A reader will wonder why.

   Writer: added, as an `ACCEPTED TRADE-OFF` comment above the comparison (`506c3e8`).
5. **Low, not this unit's: the header of `SarfQuiz/Package.swift` is stale.** It still says SarfQuiz "holds only the
   names the screens label things with (Glossary)". `Models/` arrived with S2.1. This unit edited the file but left
   the header alone, and the header is not logged anywhere.

   Writer: fixed in `dacd462`. The file is on this unit's list, and the header now names `Models` too.
6. **Note: a file outside the brief changed.** That is `ios/tools/agent-app-test.sh`, in commit `3113731`. It is
   the orchestrator's commit, titled `infra:`, not `wiring:`. It is byte-identical to `max` at `45e0ac3` (`git diff
   max HEAD` on the file is empty), so it drops out on rebase. Every other changed file is on the brief's list, or
   is this card.

   Writer: nothing to do. The fixes since touch only files on the brief's list, and this card.

**Breaks.** Each was made one at a time, run, then undone with `git checkout`.

| # | break | caught by |
|---|---|---|
| 1 | pbxproj back to `ea31643` (the whole link removed), also tried with a fresh build folder | **NOT CAUGHT** |
| 2 | `…37`'s `productName = SarfQuizz` | the app build: "Missing package product 'SarfQuizz'" |
| 3 | build file `…38` points at the missing ID `…39` | **NOT CAUGHT** |
| 4 | `…37` renamed to `…35` everywhere, colliding with SarfCore's ID | the app build: the AwzanTests link fails (SarfCore symbols undefined) |
| 5 | `resources:` line removed from `SarfQuizTests` | the SarfQuiz build: `Bundle.module` is not available |
| 6 | `.copy("Fixtures")` → `.process("Fixtures")` | `theFolderIsInTheTestBundle`, but only once the stale test bundle was deleted |
| 7 | `subdirectory: nil` | `theFolderIsInTheTestBundle` |
| 8 | a missing file returns `Data()` | `aMissingFixtureFailsTheTest` ("Known issue was not recorded") |
| 9 | the message drops the file name | `aMissingFixtureFailsTheTest` |
| 10 | `sourceLocation` not passed on to `#require` | **NOT CAUGHT** |
| 11 | `withExtension: "json"` | `theFolderIsInTheTestBundle` |
| 12 | a found file reads as `Data()` | `theFolderIsInTheTestBundle` |
| 13 | README's first line → `# Fixture dumps` | `theFolderIsInTheTestBundle` |
| 14 | `QuizPlan.restore` ignores `playableTypes` (drops `offered.contains(value)`) | `aReplayLeavesOutWhatTheAppHoldsBack`, and `PlanRestoreTests` (2 tests) |
| 15 | `ContentGate(from:)` ignores `.mahmuzVerbs` | `aReplayLeavesOutWhatTheAppHoldsBack`, `AppModelTests` (2), `SettingsTests` (1) |
| 16 | only `…37` removed from AwzanTests' `packageProductDependencies` | **NOT CAUGHT** |

Breaks 14 and 15 show the new app test is not a tautology: it fails when the replay or the gate is wrong. No break
was caught by it alone, which is expected, since it joins two parts that each have their own tests.

Writer: after the fixes, break 1 is caught by `PackageLinkTests` and break 10 by `aMissingFixtureFailsTheTest`.
Breaks 3 and 16 are still not caught; see finding 1 and *Needs the owner*.

**Checklist items checked:** 1–31, all of them.

- **Items that apply, and hold:**
  - 1–2: a missing fixture fails the test. It is never an empty stand-in.
  - 5: the test stores the granular `VerbType`.
  - 6, 30: no authored or generated file was touched.
  - 11: one type per file, named after it. Every new file name is unique in `ios/`.
  - 12: `SarfQuiz` still imports no SwiftUI.
  - 16: names stand alone.
  - 18–21: every new file opens with a one-sentence comment (two of them wrap onto a second line, as
    `AppModelTests` does). `Fixture` has `Used by:`. There is no slice, plan or decision context.
  - 24: Swift Testing, beside the code.
  - 27–29, 31: commits hold only their own files, and app tests ran through the script.
- **Items 7 and 10 are waived by the brief.** `Fixture.data(named:)` wraps one lookup, which item 7 rules out, but
  the brief asked for exactly this helper.
- **Item 22 is finding 4. Item 25 is breaks 1, 3, 10 and 16.**
- **Items 3–4, 8–9, 13–15, 17 and 23 have no code here that they apply to.**
- **Item 26:** there are no parity dumps (no engine or JS change).
- **The spec and the JS:** this is not a port, so there is no JS to read line by line. The README says what the brief
  asks for. It adds one rule, "the script's header names the file it writes", which matches
  `export-content.mjs`'s own header.
- **The card against the diff:** IDs `…37` and `…38` are the next free ones after `…36`, and mirror `…35` and `…36`
  exactly. The file table, the counts, the dynamic-framework note and the writer's three breaks (my 8, 9 and 7) all
  match.

### Final status

*By the checker, second pass, on `28b3d37`. Nothing in the code was changed.*

**Gates, run again.** All match the card's *Proof*.

- SarfQuiz, after `swift package clean`: 47 tests in 8 suites pass, with 1 known issue (the deliberate missing fixture).
- SarfCore: 234 tests in 48 suites pass.
- App, through `agent-app-test.sh`: 104 tests in 8 suites pass, `** TEST SUCCEEDED **`. `PackageLinkTests` ran both
  of its cases.
- `xcodebuild -list` reads the project (targets `Awzan` and `AwzanTests`, schemes `Awzan`, `SarfCore` and
  `SarfQuiz`). `plutil -lint` says OK.

**Each finding.**

| # | finding | status |
|---|---|---|
| 1 | nothing checks the link | **Fixed** for the whole link. The choice is now under *Needs the owner*. Break 1 now fails `PackageLinkTests` (the SarfQuiz case) on an incremental build, on a fresh build folder, and with `ENABLE_DEBUG_DYLIB=NO`. With the link in place and the debug dylib off, the test still passes, so it does not depend on the debug dylib. Breaks 3 and 16 still pass, and the writer's reason holds: on a fresh build folder the test bundle still links `SarfQuiz_…_PackageProduct` (`otool -L`), so the link is still in effect. Only option (c) would catch them. **Open for the owner:** pick (a), (b) or (c). |
| 2 | a resource break can hide in an incremental build | **Fixed.** The comment on the `resources:` line says to run `swift package clean`. The second half of my finding was wrong, and the writer's reply holds: a fixture added, built, deleted and built again (`swift build --build-tests`) is gone from the bundle. |
| 3 | `sourceLocation` is not tested | **Fixed.** Break 10 now fails `aMissingFixtureFailsTheTest`: the issue is reported at `Fixture.swift:15`, so the known issue is not recorded. |
| 4 | no comment where the choice applies | **Fixed.** An `ACCEPTED TRADE-OFF` comment sits above the field-by-field comparison. |
| 5 | the `Package.swift` header is stale | **Fixed.** The header names Glossary and Models, which are the only two folders in `Sources/SarfQuiz`. |
| 6 | `agent-app-test.sh` is outside the brief | **Answered.** It is still identical to `max` at `45e0ac3`. Since the first pass, the commits touch only the brief's files, the new `PackageLinkTests.swift` beside the replay test (not a shared file), and this card. |

**The uncaught breaks, run again.** Each was made, run, then undone with `git checkout`.

| # | break | now caught by |
|---|---|---|
| 1 | pbxproj back to `ea31643`, incremental build | `PackageLinkTests`, the SarfQuiz case |
| 1 | the same, on a fresh build folder | `PackageLinkTests`, the SarfQuiz case |
| 1 | the same, with `ENABLE_DEBUG_DYLIB=NO` | `PackageLinkTests`, the SarfQuiz case |
| 3 | build file `…38` points at the missing ID `…39` | **NOT CAUGHT.** The link is still in effect (`otool -L`). |
| 16 | only `…37` removed from `packageProductDependencies`, incremental and on a fresh build folder | **NOT CAUGHT.** The link is still in effect (`otool -L`). |
| 10 | `sourceLocation` not passed on to `#require` | `aMissingFixtureFailsTheTest` |

**Checklist, on the new code** (`PackageLinkTests.swift` and the four edits):

- 11: one type per file, and the file name is unique in `ios/`.
- 18: the file opens with a comment. It wraps onto a second line, as the other app tests' comments do.
- 19: the test has no `Used by:`, like every other app test.
- 20–22: no context the reader lacks. The choice is an `ACCEPTED TRADE-OFF` comment, and a row under *Choices to veto*.
- 24, 27: Swift Testing, beside the code. One idea per commit, staged by name.

**Left open:** the owner's pick under *Needs the owner*. Breaks 3 and 16 stay uncaught unless that pick is (c).
Nothing is left for the writer. After every break, `git status --short` was empty.

## Wiring

None. The brief lists `project.pbxproj` and `SarfQuiz/Package.swift` as this unit's files.

## Leaves for later

- **The first JS dump.** The first unit that needs one writes its script in `web-prototype/tools/` and commits the
  dump to `Fixtures/`, under a name that says what it dumps.
- **`DroppedChoice` has no public init.** That is fine for screens, which only read it. An app test or a preview
  that needs to build one would need it made public.
- **The `infra:` commit `3113731`** on this branch is the orchestrator's, not this unit's. It matches `max` and
  drops out on rebase.
- **If (b) stays,** a half-broken link entry in `project.pbxproj` still passes every gate (breaks 3 and 16). Only a
  project-file check, option (c), would catch it. A new package the app's tests import gets its own case in
  `PackageLinkTests`.
