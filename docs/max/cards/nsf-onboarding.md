# nsf-onboarding · Where are you in ṣarf, and what have you covered

*Branch `u/nsf-onboarding` · base `b254cf88`*

A fresh install goes welcome → level question → list → Home, with the coverage saved. Someone updating sees the level
question at launch. More's **What you've covered** opens the list again.

## What was built

In `ios/Awzan/Features/StartingPoint/` unless a path is given.

| File | One line |
|---|---|
| `App/CoverageVisit.swift` | `atLaunch(seen:coverage:inThisLaunch:)`, the one rule for when the questions show. |
| `AppModel+StartingPoint.swift` | Opens the list, saves Start (to Home) and Done (stays put), makes the model. |
| `StartingPointModel.swift`, `StartingPointStep.swift` | The step on screen, the level picked, I've covered more, a different starting point, Back. |
| `CoverageList.swift` | The list while it is ticked: rows, All, folds, and what is missing. |
| `CoverageListChart.swift` | The four Charts rows and the tables each covers. |
| `CoverageListPurpose.swift`, `CoverageListShape.swift`, `CoverageListSection.swift`, `CoverageListGap.swift` | Starting point or saved coverage; which rows; the three sections; what is missing. |
| `StartingPointWording.swift`, `StartingPointWords.swift` | The English, and the Arabic made by the conjugation service. |
| `StartingPointScreen.swift`, `StartingPointPage.swift`, `StartingPointLevelQuestion.swift`, `StartingPointCoverageList.swift`, `StartingPointFirstTables.swift`, `StartingPointChartsSection.swift`, `StartingPointVerbsSection.swift`, `StartingPointFormsSection.swift` | The views. |
| `App/RootView.swift`, `App/AppModel.swift`, `App/AppRoot.swift`, `Welcome/AppModel+Welcome.swift` | The overlay, the visit at launch, holding it back, and the welcome leading to it. The Practice tour waits for both screens. |
| `More/…` | The Study row, and the debug row that now forgets the coverage too. |

Outside the area: `App/LaunchCoverage.swift` (one line, so a launch with `AWZAN_COVERAGE=beginner` is not asked the
question), `LevelCard` (its Arabic may be nil), `Used by:` lines on `TopicCard`, `TickRow`, `TickSection` and
`OutlinedCardSurface`, and one-line fixes in `CoverageStoreTests` and `StatsAndHistoryTests`.

## Every sentence worded

| Where | Words |
|---|---|
| Level question | Where are you in ṣarf? · You can change this later. · Continue (mock-up) |
| Beginner | I'm new to ṣarf, or still learning my first verb tables. (mock-up) |
| Intermediate | I know the past and present tables, and I'm working through the rest. (mock-up) |
| Advanced | I know the tables. I want to practise weak verbs and the mazīd fīhi forms. (mock-up) |
| List | What have you covered? · You're only asked what is picked here. · Start (mock-up) |
| List, rows | Verbs · Common verbs · I've covered more · Charts · Kinds of verb · Forms · The passive · with iʿrāb · Included · All · Customize (mock-up) |
| **New:** opened from the app | Done · Choose a different starting point · Back |
| **New:** Start held back | Pick at least one chart. · Pick at least one kind of verb. · Pick at least one form. |
| **New:** a row covered in part | marfūʿ only · manṣūb and majzūm only · past only · present only · Hollow only |
| **New:** a folded section | Past · Present (marfūʿ only) · None picked |
| **New:** VoiceOver | Expanded · Collapsed · Shows or hides the rows |
| **New:** More | What you've covered · The charts, verbs and forms you're asked |
| **New:** debug row | Forgets the welcome, each quiz's callouts and what you've covered. The welcome and the level question show at the next launch, the callouts at the next quiz. |

## Choices made

| Chose | Passed over | Where |
|---|---|---|
| Done stays on the screen the list was opened from | Going to Home, as Start does | `AppModel.saveCoverageChanges` |
| I've covered more saves the level as intermediate | Keeping beginner with an intermediate list | `StartingPointModel.coverMore` |
| Back on the way to a different starting point | No way out but to replace the coverage | `StartingPointModel.canGoBack` |
| A row half covered is unticked and says which half, "marfūʿ only"; a tap covers the rest | Ticked, or unticked with nothing said | `StartingPointWording.detail` |
| A beginner reopening the list sees Common verbs as Included, above Sound | Three empty ticks | `StartingPointVerbsSection` |
| Ticking Sound and unticking it goes back to the common verbs, while Form I is the only form | No verbs, with Done held back | `CoverageList.goBackToCommonVerbsIfNoneIsLeft` |
| Customize opens the rows in place, then becomes a chevron | A page of its own | `StartingPointChartsSection.opener` |
| Opened from the app with nothing saved, the level question comes first | An empty list | `StartingPointModel.init` |
| The design system's underlined link | The mock-up's gold text link | `StartingPointCoverageList.footLink` |
| Form I shown as فَعَلَ, by كَتَبَ's vowels | The glossary's مُجَرَّد | `StartingPointWords` |

The common verbs shown are كَتَبَ نَصَرَ خَرَجَ, the first three in the lexicon; the mock-up has فَتَحَ third.

## Needs the owner

1. **Back on a first launch.** A student who picks the wrong level and presses Continue has no way back to the question,
   as in the mock-up; they press Start and change it from More. Add the same Back there?
2. **Derived nouns have no row**, as briefed. So an advanced student can't untick them, and with every chart unticked
   Start stays on, because derived nouns are still covered. Add a fifth row, "Derived nouns"?

## Leaves for later

- Both titles draw ṣ in the system font, because the serif has no ṣ. The welcome's tagline does the same today.

## Screenshots

In `nsf-onboarding-shots/`. The questions and lists are drawn by a throwaway test from the app's own screens with the
shipped lexicon, since the shot script cannot tap; the dark ones are forced dark and were checked. `live-*` are real
launches on the agents' simulator.

`level-none`, `level-picked`, `list-beginner`, `list-intermediate`, `list-advanced`, `list-advanced-folded` (each
`-light` and `-dark`) · `list-beginner-largest`, `list-beginner-largest-end`, `level-largest` ·
`list-intermediate-forms-light`, `list-beginner-gap-light`, `from-app-light`, `from-app-in-part-light`,
`from-app-level-light`, `more-light` · `live-fresh-install`, `live-past-welcome`

## Tests run

`agent-app-test.sh <worktree>` with `-only-testing` for the new `CoverageVisitTests`, `CoverageListTests`,
`StartingPointModelTests` and `StartingPointWordingTests`, and for `CoverageStoreTests`, `WelcomeVisitTests`,
`WelcomeModelTests`, `AppRootLaunchGuidesTests`, `AppModelPracticeGuideTests`, `StatsAndHistoryTests`,
`LevelCardTests`, `MoreStudySectionTests`, `MoreDebugWordingTests` and `MoreWordingTests`: 92 tests in 14 suites
pass. The debug row's sentence was shortened after that run; the app and its tests were built again since.

A throwaway test, not committed, also pressed its way through the real `RootView`: Start, Beginner, Continue, The
present, Start, then More's row, Customize, The command, Choose a different starting point, Back, Done. The coverage
saved and the tab landed on were right.

Real launches: a fresh install opens on the welcome; past the welcome it opens on the question; with `AWZAN_TAB` or
`AWZAN_COVERAGE=beginner` it opens on Home.

## Not checked

- VoiceOver by ear. Every control has a label, and the tabs underneath are out of its reach.
- The whole app suite, left to the run at the end.
- The list opened from Home, Practice or the Add sheet, whose links are in other units.

