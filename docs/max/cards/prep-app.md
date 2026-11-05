# prep-app · the app's tests import SarfQuiz, and SarfQuiz's tests read fixtures

*Branch `u/prep-app` · merged into `max` at `<commit>` · kind: Prep*

## Needs the owner

Nothing. The app tests hung on the agents' simulator while this unit was being written. The orchestrator's commit
`3113731` on this branch fixed that, and the gate now passes (see *Proof*).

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
                                                         QuizPlan.restore(from:playableTypes:)  (SarfQuiz)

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
| `ios/Packages/SarfQuiz/Package.swift` | `SarfQuizTests` gets `resources: [.copy("Fixtures")]` | `Fixture` |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/README.md` | what goes in the folder, and the rule that a script writes each file | whoever adds the first dump |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixture.swift` | `Fixture.data(named:)` | `FixtureTests`, later every test against a JS dump |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/FixtureTests.swift` | the folder reaches the bundle; a missing name fails | gate 1 |

## Read these first

- **`project.pbxproj`, objects `…37` and `…38`.** Each sits beside its SarfCore twin (`…35`, `…36`) and has the same
  shape. They are the next free IDs after `…36`.
- **`SavedPlanReplayTests.aReplayLeavesOutWhatTheAppHoldsBack`.** This is the test that imports `SarfQuiz`. It
  replays a plan saved with sālim and mahmūz using the app's own `playableTypes`. Mahmūz is left out and reported
  while the switch is off, and kept once it is on.
- **`Fixture.data(named:sourceLocation:)`.** It takes the file name with its extension. `sourceLocation` makes the
  failure point at the test that asked, not at the helper.
- **`FixtureTests.aMissingFixtureFailsTheTest`.** `withKnownIssue` passes only if the failure names the missing file.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| The test proving the link replays a saved plan with `AppModel.playableTypes`. It spans app and SarfQuiz, and Home, Results and Practice will call it the same way. | Check the glossary words the Tables pickers show. That is near a tautology, because `TablesSegments` is built from `term`. | no |
| That test compares `dropped.map(\.axis)` and `dropped.map(\.value)`, because `DroppedChoice`'s init is internal to SarfQuiz | make that init public (a SarfQuiz source change, outside this unit's files) | no |
| `Fixture.data(named:)` takes the whole file name (`plan-pools.json`) and returns raw `Data`. Each test decodes it its own way. | take a bare name and assume `.json`, or offer a typed `decoded(_:named:)` | yes, every fixture test |
| The folder is `.copy`'d: it keeps its layout, and the README is bundled too. This matches SarfCore's resources. | `.process`, which flattens the folder and may change files | yes |
| The fixture proof reads the folder's own README, not a JS dump. No script writes a dump yet, and the README forbids hand-written ones. | a small JSON written by hand | no |
| The README's example name, `plan-pools.json`, is only an example | name no example | no |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **47 tests in 8 suites pass** (45 before), with
  1 known issue, which is the deliberate missing fixture.
- `xcodebuild -list -project <worktree>/ios/Awzan.xcodeproj` still reads the project: targets `Awzan` and
  `AwzanTests`, schemes `Awzan`, `SarfCore` and `SarfQuiz`. `plutil -lint` says OK.
- `ios/tools/agent-app-test.sh <worktree>`, as fixed by `3113731`: **103 tests in 7 suites pass**
  (`** TEST SUCCEEDED **`, exit 0, 42 s). That is 102 on `max` plus `aReplayLeavesOutWhatTheAppHoldsBack`.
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
  internal init.
- Three breaks the writer made to `Fixture.swift`, each run and then undone:
  1. A missing file returns empty `Data`. `aMissingFixtureFailsTheTest` fails ("Known issue was not recorded").
  2. The failure message drops the file name. `aMissingFixtureFailsTheTest` fails (the matcher rejects the issue).
  3. The lookup ignores the `Fixtures` subfolder. `theFolderIsInTheTestBundle` fails (README not found).

**Not checked:** a Release test build, with or without the link, was not tried. The app's launch time and size after SarfQuiz became a dynamic framework were not
measured. `docs/max/MAP.md` was not regenerated, because `docs/` is not this unit's.

## Checker found

## Wiring

None. The brief lists `project.pbxproj` and `SarfQuiz/Package.swift` as this unit's files.

## Leaves for later

- **The first JS dump.** The first unit that needs one writes its script in `web-prototype/tools/` and commits the
  dump to `Fixtures/`, under a name that says what it dumps.
- **`DroppedChoice` has no public init.** That is fine for screens, which only read it. An app test or a preview
  that needs to build one would need it made public.
- **The `infra:` commit `3113731`** on this branch is the orchestrator's, not this unit's. It matches `max` and
  drops out on rebase.
