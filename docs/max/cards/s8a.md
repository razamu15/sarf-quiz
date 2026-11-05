# s8a · the More tab: its settings rows and About

*Branch `u/s8a` · base `c812716` · kind: Screen · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **Privacy policy.** The App Store requires the row, and there is no URL for it. I left it out rather than invent
   one. When you have the URL (or a page to host), it is one link row in About.
2. **Two one-line edits in sprint tools outside my list.** `agent-simulator.sh`'s `Used by:` line names
   `agent-app-test.sh` and `agent-gallery-shot.sh` but not the new `agent-screen-shot.sh`, which sources it too. And
   `agent-gallery-shot.sh` has `# FUTURE FIX:` with no short name; my copy of it now says `FUTURE FIX, scroll and tap:`.

## What it is

The More tab, working: **Study** lists the student's two settings, Appearance (System · Paper · Night) and Default
quiz length (5 · 10 · 20 · ∞), and **About** has a Licences row that opens both fonts' OFL texts, and the version.
The Study rows are generated from the settings table's `user` entries. For that, each setting's value type now lists
its choices and labels them, and a setting can be read and written by option without knowing its type. Both changes
are in the settings files, in the wiring commits. `AppModel.more` makes the tab's model from the app's own settings.
A debug-only `AWZAN_TAB` switch and a new `ios/tools/agent-screen-shot.sh` take screenshots of any tab.

**Left out, on purpose:**

- **Arabic text size.** Q-15 has not said what the options are. The plan's Appendix B default is "the setting is left
  out until you choose". When you do, it is a `SettingID` case, an enum with a `choiceLabel` for each case, a row in
  `SettingsTable` and a line in `Settings.entries`, and the row shows on More with no screen edit.
- **Privacy policy:** no URL (*Needs the owner*).
- **Delete my history (Your data) and the debug lists:** S8b.

## Picture

```
 SettingsTable ─ Setting<Value> : SettingEntry                                    (wiring)
                   options            = Value.choices → [SettingOption(stored, label)]
                   currentOption(in:) = SettingOption(settings[self])
                   value(for:)        → the Value an own option names; nil for any other option
                   choose(_:in:)      → settings[self] = value(for:)      (nil stops the app)
   Value : SettingChoice ── choices, choiceLabel
       Appearance        system · paper · night  →  System · Paper · Night
       QuizLengthChoice  five · ten · twenty · endless  →  5 · 10 · 20 · ∞
       Bool              false · true  →  Off · On

 Settings.entries ─ audience == .user ─▶ MoreModel.settingRows ─▶ [SettingRow(entry, options, selectedOption)]
                                         MoreModel.choose(option, for: row) ─▶ settings[.appearance] = .night
                                                                                  └▶ RootView.preferredColorScheme
 Bundle.main ─▶ MoreModel.version : AppVersion?          FontLicence.bundled ─▶ MoreModel.licences
                                                         MoreModel.text(of:) ─▶ <family>-OFL.txt;
                                                                                nil if missing, throws if unreadable

 RootView ─ More tab ─▶ MoreScreen(model.more)          AppModel.more = MoreModel(settings: the app's, bundle: .main)
     NavigationStack (bar hidden) ─ ScrollView ─ "More"
         MoreStudySection  "Study"  MoreGroup { title + SegmentedRow(row.segments,
                                                      selection: MoreStudySection.selection(of: row, in: model)) }
         MoreAboutSection  "About"  MoreGroup { Licences ▸ ──push──▶ MoreLicencesPage ; Version  0.1 (1) }

 AppRoot (debug) ─ onAppear ─▶ openLaunchTab(environment:) ─ AWZAN_TAB=more ─▶ model.selectedTab = .more
                                                      ◀── agent-screen-shot.sh <wt> out.png dark more
```

## Builds on

- `Settings`, `Settings.entries`, `Setting<Value>`, `SettingEntry`, `SettingChoice`, `SettingID`, `Appearance`,
  `QuizLengthChoice` (S1.1).
- `AppModel`, `AppModel.settings`, `AppModel.selectedTab`, `AppTab`, `RootView`, `AppRoot`, `Appearance.colorScheme`
  (S1.2).
- `SectionLabel`, `SegmentedRow`, `Segment`, the `Midad` tokens and type styles (S1.4 and the design system).
- `agent-gallery-shot.sh` and `agent-simulator.sh` (prep-design, prep-sprint), which the new script copies and
  sources.

## Files

| file | owns | used by |
|---|---|---|
| `Features/More/MoreModel.swift` | `MoreModel`: `settingRows`, `choose(_:for:)`, `licences`, `text(of:)`, `version` | `AppModel.more`, the screen and sections |
| `Features/More/MoreModel+Types.swift` | `SettingRow` (`entry`, `options`, `selectedOption`), `FontLicence` (and `FontLicence.bundled`, the two families), `AppVersion` with `init?(infoDictionary:)` | the model, the sections |
| `Features/More/AppModel+More.swift` | `AppModel.more`: the tab's model, made from the app's one `Settings` | RootView |
| `Features/More/MoreWording.swift` | `SettingRow.segments`, `AppVersion.text`, `MoreCopy` (titles, section labels, the Licences subtitle, the "missing" and "could not be read" sentences) | the sections, the screen, the licences page |
| `Features/More/MoreGroup.swift` | the raised, bordered box a section's rows sit in | both sections |
| `Features/More/MoreStudySection.swift` | "Study" and one row per user setting; `selection(of:in:)`, each segmented control's binding | MoreScreen |
| `Features/More/MoreAboutSection.swift` | "About", the Licences row and the Version row | MoreScreen |
| `Features/More/MoreLicencesPage.swift` | both licence texts, each under its family name, or why one can't be shown | the Licences row |
| `Features/More/MoreScreen.swift` | the order of the sections, the navigation stack | RootView |
| `AwzanTests/MoreModelTests.swift` | the rows, choosing, the licences (missing and unreadable), the version (17 tests) | gate 1 |
| `AwzanTests/MoreStudySectionTests.swift` | a tap on a segment, written through the control's binding (3) | gate 1 |
| `AwzanTests/AppModelMoreTests.swift` | the More tab saves to the app's settings, and Night is what the app draws (2) | gate 1 |
| `AwzanTests/MoreWordingTests.swift` | the words and the segments, none switched off on any row (9) | gate 1 |
| `AwzanTests/SettingOptionsTests.swift` | the choices and labels, reading and writing by option, a foreign option (8) | gate 1 |
| `AwzanTests/AppRootLaunchTabTests.swift` | the names `AWZAN_TAB` takes, and the tab it opens (5) | gate 1 |
| `ios/tools/agent-screen-shot.sh` | build, fresh install, open on a tab, screenshot, under the simulator lock | anyone checking a screen by eye |
| `Services/Settings/Setting.swift` *(wiring)* | `SettingChoice.choices`, `.choiceLabel`; three new `SettingEntry` requirements; `Setting.value(for:)` | More, later S8b's debug list |
| `Services/Settings/SettingOption.swift` *(wiring)* | `SettingOption`: a value's stored name and label | `SettingEntry`, the More rows |
| `Services/Settings/SettingValues.swift` *(wiring)* | the labels of `Appearance` and `QuizLengthChoice` | the options |
| `Services/Settings/SettingsTable.swift` *(wiring)* | its header says a `user` row shows on More by itself | — |
| `App/RootView.swift` *(wiring)* | the More tab shows `MoreScreen(model: model.more)` | — |
| `App/AppRoot.swift` *(wiring)* | `AWZAN_TAB`, debug only: `launchName(of:)`, `launchTab(named:)`, `openLaunchTab(environment:)` | the screenshot script |

## Read these first

- **`SettingEntry` and `extension Setting` in `Setting.swift`.** The three new requirements are how a screen lists
  settings without their types. `value(for:)` is the one check on an option, and `choose(_:in:)` stops the app when
  it answers nil.
- **`MoreModel.settingRows`.** This is the one place the rows are generated: the `user` entries in table order.
- **`MoreStudySection.selection(of:in:)`.** The segmented control's binding reads `row.selectedOption` and writes
  through `model.choose`. No state is kept in the view.
- **`AppModel.more`.** The More tab reads and saves the app's one `Settings`, which is what `RootView` reads for the
  appearance.
- **`AppRoot.openLaunchTab(environment:)`.** It is the only new code that runs at launch, and only in a debug build
  with `AWZAN_TAB` set.

## For this kind of unit

**The screen asks / answered by**

| the screen asks | answered by |
|---|---|
| which settings are listed, in what order, called what? | `settingRows` (the `user` entries of `Settings.entries`, in table order); `SettingRow.title` |
| what can each be set to, and what is it set to now? | `SettingRow.options`, `SettingRow.selectedOption`; as segments, `SettingRow.segments` |
| set one | `choose(_:for:)`, through `MoreStudySection.selection(of:in:)` |
| whose settings are these? | the app's: `AppModel.more` |
| what are the section labels and row titles? | `MoreCopy` |
| which fonts have licences, and what does the row say? | `licences`; `MoreCopy.licencesSubtitle` |
| what is a licence's text? | `text(of:)`: the file as shipped; nil shows `MoreCopy.licenceMissing`; an error shows `MoreCopy.licenceUnreadable` with its reason |
| what version is this? | `version: AppVersion?`; `MoreCopy.versionValue` shows `0.1 (1)`, or "Not recorded in this build" |

**Controls tapped:** none. Tapping was not available to me.

**Controls not tapped**, with the tests that cover what each does:

| control | covered by |
|---|---|
| Appearance: System, Paper, Night | `tappingASegmentSavesIt` (the control's binding saves), `nightChosenOnMoreIsWhatTheAppDraws` (into the app's settings), `theAppearanceTakesEffectAtOnce` (RootView is told), `choosingNightSetsTheAppearance`, `choosingPaperThenSystem`, `theRowsAreRedrawnWhenAChoiceIsMade` |
| Default quiz length: 5, 10, 20, ∞ | `eachControlSavesItsOwnSetting`, `choosingEachLengthSetsTheDefault`, `noRowHasASegmentSwitchedOff` |
| Licences row (pushes the page) | `eachLicenceTextIsReadFromTheApp`, `everyBundledFontHasALicence`; the pushed page, back button and all, was seen through a temporary, uncommitted edit (*Proof*) |
| the licences page's back button and its scrolling | nothing: system navigation. The back button is in the pushed shots. |
| Version row | not a control |

What no test reaches, because nothing tapped: `SegmentedRow`'s button setting its binding (the design-system
component, the one Tables uses), `RootView`'s line `MoreScreen(model: model.more)`, and `AppRoot`'s `.onAppear` call.

**The spec's acceptance checklist**

| line | matched to |
|---|---|
| Every row is generated from the settings spec's `user` entries; adding a user setting is one entry, not a screen edit | `theRowsAreTheUserSettingsInTableOrder`; both screenshots show exactly the two user settings. A new setting is a `SettingID` case, a table row and a line in `entries`, plus labels if its value type is new. |
| No "SOON", "coming later" or off-flag row is visible in a release build | both screenshots (a debug build): none. `noRowHasASegmentSwitchedOff` checks every row's segments; `theRowsAreTheUserSettingsInTableOrder` shows no lever becomes a row. |
| Delete shows the true count … Home returns to "No drills yet" | **not yet** (S8b) |
| Changing Appearance takes effect immediately, including while a quiz cover is up on return | `tappingASegmentSavesIt`, `nightChosenOnMoreIsWhatTheAppDraws`, `theAppearanceTakesEffectAtOnce`: from the control's binding to the scheme `RootView` applies. **Not tapped. The quiz-cover half is not yet**: no cover exists. |
| Licence text for every bundled font is reachable from About | the Licences row in both screenshots; `everyBundledFontHasALicence`; `eachLicenceTextIsReadFromTheApp`; the pushed page in the temporary screenshots |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A choice's label belongs to its value type (`Appearance.night.choiceLabel` is "Night"), so every setting of that type offers all its values with the same labels. Practice's length control can reuse `QuizLengthChoice.choiceLabel` (the spec gives it the same `5 · 10 · 20 · ∞`). | each `Setting` row lists its own choices and labels | no | `Setting.swift`, `SettingValues.swift` |
| A screen reads and writes a setting it can't name by `SettingOption` (stored name + label), through `SettingEntry.currentOption(in:)` and `choose(_:in:)`. `Setting.value(for:)` answers nil for an option that is not the setting's own, and `choose` then stops the app. | open each entry's type with an associated type on `SettingEntry` and keep the rows generic; or keep the check inside `choose`, where no test reaches it | no (S8b's debug list will) | `extension Setting` |
| `Bool` offers Off, On. The protocol requires labels, though nothing shows them yet. | a second protocol for values a screen lists, which `Bool` would not conform to | no | `extension Bool` |
| `MoreModel` is a struct with no state. `AppModel.more` makes one each time `RootView` draws the More tab, and every row is read from the settings as it draws. | an `@Observable` class kept on `AppModel` beside `tables`. `AppModel.swift` is not this unit's file, and More has no state to keep yet. | no (S8b may need a class if Delete keeps state) | `MoreModel.swift` |
| `AppModel.more` is an extension in `Features/More/`, so `RootView`'s More tab reads like its Tables tab and a test can check whose settings it saves. If `MoreModel` becomes a class, `more` becomes a stored property and `RootView` does not change. | make the model in `RootView`, as before, where no test reaches it | no | `AppModel+More.swift` |
| Every user setting is a Study row | each entry names its section | no | `MoreModel.settingRows` |
| The segmented control sits under the setting's name, full width, so longer labels still fit | on the right of the row, as the spec assumes, or a menu showing the value | no | `MoreStudySection.Row` |
| More draws its own rows and box (`MoreGroup`), in Home's list style, with a `FUTURE FIX` to use the design system's row when one exists | wait for D3c's list row | no | `MoreGroup.swift` |
| One Licences row opens one page with both texts, each under its family name, Scheherazade New first | a list of fonts, each with its own page | no | `MoreLicencesPage.swift` |
| `ACCEPTED TRADE-OFF`: the licence text keeps its own line breaks, so its long lines wrap raggedly on a phone (see the screenshot) | join each paragraph's lines, which needs rules to tell a heading from a paragraph | no | `MoreLicencesPage.swift` |
| A licence file that is in the app but can't be read as text throws, and the page says it could not be read, with the reason | stop the app; or call it missing | no | `MoreModel.text(of:)` |
| The version reads `0.1 (1)`: the marketing version, then the build | the marketing version alone | no | `AppVersion.text` |
| With no version recorded, the row stays and says "Not recorded in this build" | leave the row out | no | `MoreCopy.versionValue` |
| `licenceFile` is the whole file name (`Newsreader-OFL.txt`), as ledger row 14 does for fixtures | a bare name with `.txt` assumed | no | `FontLicence` |
| `AWZAN_TAB` takes `home`, `practice`, `tables`, `more`, written out in an exhaustive `switch` in `AppRoot`. Any other name stops the app, as `AWZAN_GALLERY` does. | raw values on `AppTab` (not this unit's file), or the lower-cased titles | yes, the screenshot script | `AppRoot.launchName(of:)` |
| The tab is set in `.onAppear` on the root's content | set when the model loads, in `AwzanApp` or `AppModel` (not this unit's files) | no | `AppRoot.openLaunchTab(environment:)` |
| The screenshot script uninstalls the app first, so it opens as on a first launch, with no saved appearance overriding light or dark | keep saved data, as `agent-gallery-shot.sh` does | no | `agent-screen-shot.sh` |
| Left out, the script's appearance and tab are `light` and `home` | require the tab | no | `agent-screen-shot.sh` |

## Proof

All commands were run on the worktree; logs and shots are in `$TMPDIR/sprint-s8a/`.

- `ios/tools/agent-app-test.sh <worktree>`: **154 tests in 15 suites pass** (110 before the unit, 142 after the first
  round). `** TEST SUCCEEDED **`, exit 0. The last run (`app-test-5.log`) is on `b118da2`, the last code commit,
  after every temporary edit was put back. This round's first run (`app-test-3.log`) did not build: a key path inside `#expect`
  does not compile in its expansion, fixed in `c622d98`. No Swift warnings in the unit's files. A full build has one,
  in Tables' `ChartPickersSection.swift`, which this unit does not touch.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**, with 1 known issue,
  as on `max`. `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **86 tests in 14 suites pass**, with 1
  known issue, as on `max`. `git diff c812716 -- ios/Packages web-prototype` is empty.
- `ios/tools/unit-files.sh <worktree> c812716`: 16 files and the card in the unit's own commits, all under
  `Features/More/` or `AwzanTests/`, or the new script. 6 in the two `wiring: s8a` commits: the three settings files,
  the new `SettingOption.swift`, `RootView.swift`, `AppRoot.swift`.
- **The breaks nothing caught before, run again** (`breaks/run-breaks.py`, `breaks/summary.txt`). Each was applied
  alone, the full app tests run, and the file put back and checked with `git diff --quiet`:

  | break | caught by |
  |---|---|
  | 5 · `value(for:)` drops `options.contains(option)` | `aForeignOptionNamesNoValue` |
  | 19 · the ∞ segment switched off with "Soon" | `noRowHasASegmentSwitchedOff` |
  | 24 · the More tab's model gets a new `Settings()` (in `AppModel.more`) | `theMoreTabSavesToTheAppsSettings`, `nightChosenOnMoreIsWhatTheAppDraws` |
  | 25 · `openLaunchTab` no longer sets the tab | `theNamedTabIsOpenedAtLaunch` |
  | 26 · the Study row's binding writes nothing | `tappingASegmentSavesIt`, `eachControlSavesItsOwnSetting` |
  | new · an unreadable licence becomes nil (`try?`) | `aLicenceFileThatIsNotTextIsAnError` |

- Screenshots, through `agent-screen-shot.sh <worktree> <out> light|dark more`:
  - `more-paper-2.png`, `more-night-2.png`: the More tab on `b118da2`, taken after the temporary edit below
    was put back. "More", then Study with Appearance (System selected) and Default quiz length (10 selected), then
    About with Licences ("Scheherazade New · Newsreader") and Version `0.1 (1)`. More is selected in the tab bar.
    Night takes its colours throughout.
  - `licences-pushed-paper-temp.png`, `licences-pushed-night-temp.png`: **the licences page as pushed**. For these,
    `MoreScreen.swift` was edited to push the page as it appears
    (`.navigationDestination(isPresented: .constant(true))`). The edit was made at 22:48:10, the two shots taken, and
    the file put back from a copy at 22:48:34, checked with `git diff --quiet`. That was after this round's commits
    and before the final shots and the final test run. The page has its bar: "‹ Back" on the left and "Licences" in
    the middle, under the status bar, though `MoreScreen` hides the bar on its own page. The back button reads "Back"
    because More's page has no bar title. The text is readable in both, with the ragged wrap the trade-off above
    describes.
  - **A correction to the first round.** This card said the first round's temporary `RootView` edit was put back
    "before any commit and before the second test run". That was wrong: the edit came after the second test run
    (`app-test-2.log`, 21:46:54; `RootView.swift.keep`, 21:47:33; shots at 21:47:46 and 21:48:13), and it was put back
    before the commits (21:48:39). Those shots (`licences-paper-temp.png`, `licences-night-temp.png`) show the page as
    the tab's root, not pushed.
- The script's failure path, from the first round: `agent-screen-shot.sh <worktree> <out> light settings` exits 1
  with "The app quit before the screenshot. Is AWZAN_TAB=settings a tab the app knows?" and saves no file.

**Not checked:**

- No control was tapped. The tests reach everything from a segment's binding down, and the app's settings behind
  the More tab. Three lines are reached only by a tap: `SegmentedRow`'s button setting its binding, `RootView`'s
  `MoreScreen(model: model.more)`, and `AppRoot`'s `.onAppear` call.
- The back button and swipe-back were not tried. The pushed page was seen only through the temporary edit.
- Switching back to **System** while the app is open was not seen. `preferredColorScheme(nil)` after `.dark` has not
  always given the phone's scheme back at once in some iOS versions. The tests prove the setting changes and
  `RootView` is told, not what SwiftUI draws.
- The "could not be read" sentence was never on screen: no build has an unreadable licence. The test uses a font
  file in its place.
- Larger Dynamic Type sizes, and VoiceOver: the segments read their labels, so ∞ is spoken "infinity", and the
  setting's name is not attached to its segments.
- `Setting.choose(_:in:)` stopping the app: its check is tested through `value(for:)`, but the stop itself is not,
  because Swift Testing's exit tests do not run on iOS.
- A release build: `AWZAN_TAB` is inside `#if DEBUG`, and no release build was made.

## Checker found

*Written by the checker, not the writer.* Two passes. The first was on `5c930da`, and the second on `0360510`, after
the writer's fix round. Before my first break in each pass, `git status --short` was empty. It was empty again after
the last break was put back, after the taps, and after the final test run.

**Verdict (final).** Ready to merge. Every finding from the first pass is fixed or answered. All five breaks that
went uncaught are caught now, at the places where the writer moved their logic. Every control on the screen has now
been tapped (by me, in the second pass, under the simulator lock) and does what the spec says, in Paper and in
Night. Two small things are still open, and neither blocks the merge: two doc comments have no `Used by:` (finding
10), and five call-site lines can't be reached by a headless test (finding 12). Three of those five were seen
working when I tapped them.

### Gates, re-run by me in the second pass

| gate | result |
|---|---|
| 1 · app tests | `agent-app-test.sh` on `0360510`: **154 tests in 15 suites pass**, `** TEST SUCCEEDED **`. I ran it before the breaks and again after the breaks and the taps. No Swift warnings in any of the 18 test builds or the 2 screenshot builds. |
| 1 · packages | SarfCore **250 tests in 51 suites**, SarfQuiz **86 tests in 14 suites**, each with its 1 known issue. `git diff c812716 -- ios/Packages web-prototype` is empty. |
| 2 · breaks | First pass: 26 breaks, 21 caught. Second pass: the five uncaught ones made again where their code now lives, plus the same edit one line up at each call site, plus six new breaks on the new code: **16 breaks, 11 caught, 5 not** (table below). Every uncaught one is a call-site line or a view branch (finding 12). |
| 4 · JS | not touched, so not run. |
| 5 · screen | **Every control tapped** (table below), on the agents' simulator, with the lock held by a script from the build until 23:10:39 (`round2/hold_for_taps.sh`). My `agent-screen-shot.sh … light more` and `… dark more` shots (`round2/tap-start.png`, `round2/more-night.png`) match the writer's `more-paper-2.png` and `more-night-2.png`. The writer's pushed-page shots show "‹ Back" and "Licences" in the bar, and I saw the same when I tapped the row. |
| 6 · files | `unit-files.sh c812716`: the card, the 9 `Features/More/` files (with the new `AppModel+More.swift`), the 6 test files and the script in the unit's own commits. The 6 shared files in the two `wiring: s8a` commits: the four settings files (with the new `SettingOption.swift`), `RootView.swift` and `AppRoot.swift`. The new files are in the folders the brief names. Both *Wiring* blocks on the card are byte for byte `git show ffe187d` and `git show b118da2`. The card's test counts (17, 3, 2, 9, 8, 5 = 44, and 110 + 44 = 154) match the files and the run. The scratch timestamps match the card's account of the temporary `MoreScreen` edit: copy at 22:48:10, shots at 22:48:27 and 22:48:34, final shots at 22:49:18, final run at 22:49:38. The `.keep` copy equals the committed file. |

### The breaks

**First pass** (on `5c930da`). Each break was one edit to the committed code. I ran the full app tests, then put the
file back from a copy and checked it with `git diff --quiet`.

| # | break | caught by |
|---|---|---|
| 1 | `Appearance.paper` labelled "Light" | `theChoicesAndTheirLabelsArePinned`, `eachRowOffersItsSettingsChoices`, `aRowsSegmentsAreItsOptions` |
| 2 | `QuizLengthChoice.endless` labelled "Endless" | the same three, and `anOptionIsItsStoredNameAndItsLabel` |
| 3 | `Bool.choices` swapped to `[true, false]` | `theChoicesAndTheirLabelsArePinned` |
| 4 | `Bool.choiceLabel` swapped (true → "Off") | `theChoicesAndTheirLabelsArePinned`, `anOptionIsItsStoredNameAndItsLabel` |
| 5 | `Setting.choose`: `options.contains(option)` dropped from the guard | **nothing** |
| 6 | `Setting.choose` stops writing the value | 7 tests, among them `choosingNightSetsTheAppearance`, `choosingAnOptionSavesTheValueItNames`, `theAppearanceTakesEffectAtOnce` |
| 7 | `currentOption(in:)` reads `initial`, not the saved value | `aRowShowsWhatWasSaved`, `anEntryReadsTheValueItHasNow`, `choosingNightSetsTheAppearance`, `theRowsAreRedrawnWhenAChoiceIsMade` |
| 8 | `Setting.options` reversed | `eachRowOffersItsSettingsChoices`, `aRowsSegmentsAreItsOptions`, `choosingNightSetsTheAppearance`, `choosingEachLengthSetsTheDefault` |
| 9 | `SettingOption(_:)` labels with the stored name | 5 tests, among them `anOptionIsItsStoredNameAndItsLabel`, `eachRowOffersItsSettingsChoices` |
| 10 | `settingRows` lists every entry, the levers too | `theRowsAreTheUserSettingsInTableOrder`, `aRowShowsWhatWasSaved`, `aRowsSegmentsAreItsOptions` |
| 11 | a row's `selected` is its first option, not what is saved | `aRowShowsWhatIsSetAsShipped`, `aRowShowsWhatWasSaved`, `choosingNightSetsTheAppearance`, `theRowsAreRedrawnWhenAChoiceIsMade` |
| 12 | `MoreModel.choose` does nothing | 5 tests, among them `choosingEachLengthSetsTheDefault`, `theAppearanceTakesEffectAtOnce` |
| 13 | `text(of:)` always reads the Scheherazade file | `eachLicenceTextIsReadFromTheApp`, `aLicenceFileNotInTheAppHasNoText` |
| 14 | `Newsreader-Italic.ttf` dropped from its licence | `everyBundledFontHasALicence` |
| 15 | the marketing version read from `CFBundleVersion` | `theVersionIsTheBundlesTwoNumbers`, `theAppRecordsItsVersion`, `aBundleMissingEitherNumberHasNoVersion` |
| 16 | a missing build number defaults to "0" | `aBundleMissingEitherNumberHasNoVersion` |
| 17 | `AppVersion.text` drops the build | `theVersionIsTheNumberThenTheBuild` |
| 18 | `MoreCopy.studySection` is "STUDY" | `theSectionLabelsAreInSentenceCase` |
| 19 | the ∞ segment switched off (`disabledReason` set for `endless`) | **nothing** |
| 20 | `launchName(of: .more)` is "More" | `tabNamesArePinned`, `eachNameOpensItsTab`, `aNameThatIsNoTabsOpensNothing` |
| 21 | `launchTab(named:)` ignores case | `aNameThatIsNoTabsOpensNothing` |
| 22 | a missing version shows "0.0" | `aMissingVersionSaysSo` |
| 23 | the Arabic family named "Scheherazade" | `theLicencesAreTheTwoFamiliesTheArabicFirst`, `theLicencesRowNamesBothFamilies` |
| 24 | `RootView` gives `MoreScreen` a new `Settings()`, not `model.settings` | **nothing** |
| 25 | `openLaunchTab` no longer sets `selectedTab` | **nothing** (the screenshot script would show Home) |
| 26 | the Study row's segment binding writes nothing | **nothing** |

**Second pass** (on `0360510`). The same method, with the scripts and logs in
`$TMPDIR/sprint-s8a-checker/round2/breaks/`.

| # | break | caught by |
|---|---|---|
| 5 | `Setting.value(for:)` drops `options.contains(option)` | `aForeignOptionNamesNoValue` |
| 5b | `Setting.choose` reads `Value(stored:)` itself, not `value(for:)` | **nothing**: only a foreign option tells them apart, and that stops the app, which no iOS test can run |
| 19 | the ∞ segment switched off with "Soon" | `noRowHasASegmentSwitchedOff` |
| 19b | the ∞ segment given an Arabic label | `noRowHasASegmentSwitchedOff` |
| 24a | `AppModel.more` makes its model from a new `Settings()` | `theMoreTabSavesToTheAppsSettings`, `nightChosenOnMoreIsWhatTheAppDraws` |
| 24b | `RootView`'s More tab makes `MoreModel(settings: Settings(), …)` itself, not `model.more` | **nothing** (a call site; see the taps) |
| 25a | `openLaunchTab(environment:)` no longer sets `selectedTab` | `theNamedTabIsOpenedAtLaunch` |
| 25b | `body` passes an empty environment to `openLaunchTab` | **nothing** (a call site; see the taps) |
| 26a | `MoreStudySection.selection(of:in:)`'s setter writes nothing | `tappingASegmentSavesIt`, `eachControlSavesItsOwnSetting` |
| 26b | `Row` passes `.constant(row.selectedOption)`, not `selection(of:in:)` | **nothing** (a call site; see the taps) |
| N1 | `text(of:)` goes back to `try?` | `aLicenceFileThatIsNotTextIsAnError` |
| N2 | the licences page shows the "missing" sentence for an unreadable file | **nothing** (a view branch) |
| N3 | `MoreCopy.licenceUnreadable` drops the reason | `anUnreadableLicenceSaysWhy` |
| N4 | `openLaunchTab` reads the process's environment, not the one it is given | `theNamedTabIsOpenedAtLaunch` |
| N5 | with no `AWZAN_TAB`, `openLaunchTab` opens More | `withoutTheSwitchTheAppOpensOnHome` |
| N6 | `SettingOption(_:)` labels with the stored name | 5 tests, among them `anOptionIsItsStoredNameAndItsLabel`, `choosingNightSetsTheAppearance` |

### The taps (gate 5, second pass)

The app was a fresh install from `0360510`, opened by `agent-screen-shot.sh … light more`, with the simulator in
light. Every screenshot is a `round2/tap-*.png`.

| control | what happened | shot |
|---|---|---|
| (launch) | `AWZAN_TAB=more` opened More. System and 10 were selected. | `tap-start` |
| Appearance → Night | The whole screen and the tab bar turned Night at once. The Tables tab is Night too. | `01-night`, `02-tables-night` |
| Night → System, phone light | Paper colours came back at once. The card's *Not checked* asked about this. | `03-system-after-night` |
| phone set to dark, System chosen | The app followed the phone into Night colours. | `04-system-sim-dark` |
| Paper, phone dark | Paper colours, though the phone is dark. | `05-paper-sim-dark` |
| Paper → System, phone dark | Night colours came back at once. | `06-system-after-paper-sim-dark` |
| Default quiz length → 5, 20, ∞ | Each tap selected only that segment. | `07-length-5`, `08-length-20`, `09-endless-night` |
| app ended and opened again | Night and ∞ were still selected, so both were saved. | `10-relaunched` |
| Licences | The page was pushed, with "‹ Back" and "Licences" in its bar and Scheherazade New first. I saw it in Night and in Paper. | `11-licences-night`, `18-licences-paper` |
| scrolling the page | It scrolls through to the "Newsreader" heading and its text, then to the end. | `12`–`16` |
| Back | More came back, with its bar hidden again. | `17-after-back` |
| swipe from the left edge | More came back. | `19-after-swipe-back` |
| Version | Nothing happened, as it should: the row is not a control. | `20-back-to-defaults` |

Afterwards I chose System and 10 again. The app's preferences file then held an empty `settings.v1`, so choosing the
starting value saved nothing on the device either. I set the simulator back to light, as it was before.

### Findings, with their final state

1. **Five breaks went uncaught (gate 2, checklist 25). Medium.** Breaks 5, 19, 24, 25 and 26.
   Writer: fixed. All five now fail a test (*Proof*): `Setting.value(for:)`, `MoreStudySection.selection(of:in:)`,
   `AppModel.more` and `AppRoot.openLaunchTab(environment:)` put each check where a test reaches it. Three calling
   lines are still reached only by a tap (*Not checked*).
   **Final: fixed.** In the second pass, each of the five, made where its code now lives, fails a test (5, 19, 24a,
   25a, 26a). Break 19 is caught on every row by `noRowHasASegmentSwitchedOff`. The same edits made at the call sites
   still pass; finding 12 covers them.
2. **Nine of the card's sixteen choices had no `CHOICE:` comment where they apply (checklist 22). Medium.**
   Writer: fixed: a `CHOICE:` at each of the nine (`d271a30`, `b118da2`).
   **Final: fixed.** All nine are there: `Setting.swift` (three), `MoreModel.swift`, `MoreGroup.swift`,
   `AppVersion.text`, `FontLicence.licenceFile`, and `AppRoot` (two). Each of the card's 18 choices has a `CHOICE:` or
   `ACCEPTED TRADE-OFF:` comment at its *where*, and each `CHOICE:` in the unit's code has a row on the card. The one
   exception is the screenshot script's "frame is ready" choice, which was copied from `agent-gallery-shot.sh` and is
   not new.
3. **The card's *Proof* got the order of the temporary edit wrong. Low.** It also said the pushed page had been
   seen, when it had not.
   Writer: right. *Proof* now gives the true order, and the pushed page has been seen, with its back button, through
   a second temporary edit.
   **Final: fixed.** The corrected order matches the scratch timestamps. The second temporary edit's timestamps match
   the card. The pushed shots show the bar and the back button. I then tapped the real row, with no edit, and saw
   the same.
4. **`SettingOption` was a new type in `Setting.swift` (checklist 11). Low.**
   Writer: fixed: `SettingOption.swift`, in the second wiring commit (`b118da2`).
   **Final: fixed.**
5. **Names (checklist 16). Low.** `SettingRow.setting` and `SettingRow.selected`.
   Writer: fixed: `entry` and `selectedOption` (`57deb73`).
   **Final: fixed.** Neither old name is left in the code or the tests.
6. **`MoreModel.text(of:)` used `try?` (checklists 1 and 2). Low.**
   Writer: fixed: `text(of:)` throws for a file that is there but unreadable, and the page says so, with the reason
   (`dbdf06f`).
   **Final: fixed.** Break N1 shows `aLicenceFileThatIsNotTextIsAnError` catches a return to `try?`, and break N3
   shows `anUnreadableLicenceSaysWhy` catches the reason being dropped.
7. **`agent-screen-shot.sh` had `# FUTURE FIX:` with no short name (checklist 23). Low.**
   Writer: fixed in my script (`d1eaf1e`). The gallery script is outside my list: *Needs the owner*.
   **Final: fixed** in the unit's script. The gallery script's copy is listed for the owner.
8. **`MoreStudySection`'s `CHOICE:` leaned on the spec (checklist 20). Low.**
   Writer: fixed (`d271a30`).
   **Final: fixed.**
9. **Note for the merge: the unit's own commits do not build alone.** Only the tip builds.
   Writer: noted. This round's commits keep the brief's order too, so they don't build alone either; only the tip
   does.
   **Final: answered.** It is the brief's commit order. Two more notes for the merge: there are now two
   `wiring: s8a` commits (`ffe187d`, `b118da2`), where the brief asks for one; and `ee54ed8` does not compile even
   at the tip's wiring, because of the `#expect` key path fixed in `c622d98`. The card says both. Squash each pair
   at merge if one commit is wanted.

**New in the second pass**

10. **Two doc comments have no `Used by:` (checklist 19). Low.** `MoreLicencesPage.LicenceText` ("The text as it
    ships, or the sentence saying why there is none.") and `MoreCopy.licenceUnreadable(_:)`. `MoreCopy`'s other
    functions have none either, which the first pass let through.
    **Final: open.** It is a one-line fix each, and nothing builds on it.
11. **The card's *Not checked* is now partly out of date. Informational.** The taps above cover four of its lines:
    switching back to System while the app is open, the back button and swipe-back, `RootView`'s
    `MoreScreen(model: model.more)`, and the segmented control's button. The writer's text stands as the writer's
    record.
    **Final: answered** by the taps.
12. **Five call-site breaks pass every test (gate 2). Low.** Breaks 5b, 24b, 25b, 26b and N2. Each is the line that
    calls code the tests do reach, or a branch inside a view. A headless test cannot reach these lines. A UI-test
    target could, but that is a change to `project.pbxproj`, which is a shared file.
    - 24b, 25b and 26b were seen working by tapping. Choosing Night on More changed every tab. Each segment tap
      saved, and both choices survived a relaunch. `AWZAN_TAB=more` opened More.
    - 5b is the stop on a foreign option. Exit tests do not run on iOS, as the card says.
    - N2 is the "could not be read" sentence, which no build can show today. The card says so.
    **Final: open, by the owner's choice.** It stays open until the owner wants a UI-test target. It is under
    *Leaves for later* ("A tap on the More tab…").

### Against the spec and the JS

- **`06-more.md`:** the rows, defaults and labels match: System · Paper · Night, default System; 5 · 10 · 20 · ∞,
  default 10. Section labels are in sentence case. The Licences row reaches both OFL texts, and every bundled `.ttf`
  is covered. Arabic text size (Q-15), Privacy policy (no URL, under *Needs the owner*), Delete my history and the
  debug lists (S8b) are left out, each with its reason on the card.
- **Acceptance, against what I tapped:**
  - Rows generated from the `user` entries: yes.
  - No SOON row: yes. I saw a debug build only; I made no release build.
  - Delete: not yet (S8b).
  - Appearance takes effect immediately: yes, on More and on Tables, in both directions. The quiz-cover half is not
    yet built.
  - Licence text reachable: yes, both families, by scrolling.
- **JS:** `settings.js` gives Appearance and Default quiz length no `options`, so `more.js` shows them read-only;
  there is no literal port to match, and the rows follow the spec. The JS keeps each option's label on the setting's
  own entry; this unit keeps it on the value type (the card's first choice, built on by nothing).

### Checklist items checked (second pass)

| items | state |
|---|---|
| 1, 2 | Hold. A missing licence file is `nil`; an unreadable one is an error, shown with its reason. A missing version says "Not recorded in this build". |
| 3 | Holds. `Setting.value(for:)` is the one check on an option, and `choose` stops on its `nil`. |
| 4, 7, 8, 10, 12, 14 | Hold. `MoreStudySection.selection(of:in:)` and `AppModel.more` each exist so a test can reach a line. Neither wraps a lookup for its own sake. |
| 5, 6, 9, 15 | Do not apply. |
| 11 | Holds now (finding 4). Every file is under 170 lines, and every name is unique. `AppModel+More.swift` follows the `TablesModel+…` pattern. |
| 13 | Holds. The binding reads `row.selectedOption`, which is read from the settings on every draw. |
| 16 | Holds now (finding 5). |
| 17 | Holds. No stored name changed, and the `AWZAN_TAB` names are still pinned. |
| 18, 20, 21 | Hold (finding 8). |
| 19 | Finding 10. |
| 22 | Holds now (finding 2). |
| 23 | Holds in the unit's files (finding 7). |
| 24 | Holds. There are two new test files, `MoreStudySectionTests` and `AppModelMoreTests`, each named after what it tests, both headless. |
| 25 | Finding 12. |
| 26–31 | Hold. |

**Not checked by me:** a release build, VoiceOver, larger Dynamic Type sizes, the Home and Practice tabs in Night
(I looked at Tables), and the quiz-cover half of the Appearance line, which has no cover to test yet.

## Wiring

From `ffe187d wiring: s8a`, the first round:

````diff
diff --git a/ios/Awzan/App/AppRoot.swift b/ios/Awzan/App/AppRoot.swift
index a57097f..ace285d 100644
--- a/ios/Awzan/App/AppRoot.swift
+++ b/ios/Awzan/App/AppRoot.swift
@@ -6,7 +6,7 @@ import SwiftUI
 /// Shows the tabs once the verbs have loaded, and the reason if they did not.
 ///
 /// In a debug build, setting `AWZAN_GALLERY` shows the design-system gallery
-/// instead (see DesignSystemGallery).
+/// instead (see DesignSystemGallery), and `AWZAN_TAB` opens the app on a tab.
 ///
 /// Used by: AwzanApp.
 struct AppRoot: View {
@@ -17,7 +17,7 @@ struct AppRoot: View {
         if ProcessInfo.processInfo.environment["AWZAN_GALLERY"] != nil {
             DesignSystemGallery()
         } else {
-            content
+            content.onAppear(perform: openLaunchTab)
         }
         #else
         content
@@ -31,6 +31,46 @@ struct AppRoot: View {
         case .failure(let error): StartupFailureView(error: error)
         }
     }
+
+    #if DEBUG
+    /// The name `AWZAN_TAB` takes for each tab. Scripts pass these in, so a test
+    /// pins them.
+    ///
+    /// Used by: launchTab(named:), and AppRootLaunchTabTests.
+    static func launchName(of tab: AppTab) -> String {
+        switch tab {
+        case .home:     return "home"
+        case .practice: return "practice"
+        case .tables:   return "tables"
+        case .more:     return "more"
+        }
+    }
+
+    /// The tab a name opens. Nil for a name that is not a tab's.
+    ///
+    /// Used by: openLaunchTab, and AppRootLaunchTabTests.
+    static func launchTab(named name: String) -> AppTab? {
+        AppTab.allCases.first { launchName(of: $0) == name }
+    }
+
+    /// Opens the tab `AWZAN_TAB` names, for taking screenshots from the command
+    /// line, as `ios/tools/agent-screen-shot.sh` does:
+    ///
+    /// ```
+    /// SIMCTL_CHILD_AWZAN_TAB=more xcrun simctl launch "Awzan Agents" com.awzan.Awzan
+    /// ```
+    ///
+    /// A name that is not a tab's stops the app.
+    private func openLaunchTab() {
+        guard let name = ProcessInfo.processInfo.environment["AWZAN_TAB"],
+              case .success(let model) = startup
+        else { return }
+        guard let tab = Self.launchTab(named: name) else {
+            fatalError("AWZAN_TAB=\(name) is not one of \(AppTab.allCases.map(Self.launchName(of:)))")
+        }
+        model.selectedTab = tab
+    }
+    #endif
 }
 
 /// What a build with a bad lexicon or corpus shows. The text is the error as
diff --git a/ios/Awzan/App/RootView.swift b/ios/Awzan/App/RootView.swift
index 6540af3..dbd336f 100644
--- a/ios/Awzan/App/RootView.swift
+++ b/ios/Awzan/App/RootView.swift
@@ -29,7 +29,8 @@ struct RootView: View {
     private func screen(for tab: AppTab) -> some View {
         switch tab {
         case .tables: TablesScreen(model: model.tables)
-        case .home, .practice, .more: EmptyTab(title: tab.title)
+        case .more: MoreScreen(model: MoreModel(settings: model.settings, bundle: .main))
+        case .home, .practice: EmptyTab(title: tab.title)
         }
     }
 }
diff --git a/ios/Awzan/Services/Settings/Setting.swift b/ios/Awzan/Services/Settings/Setting.swift
index 575755b..882f7db 100644
--- a/ios/Awzan/Services/Settings/Setting.swift
+++ b/ios/Awzan/Services/Settings/Setting.swift
@@ -19,11 +19,16 @@ enum SettingAudience: Sendable {
     case user
 }
 
-/// A kind of value a setting can hold, and how it is written to storage.
-/// Anything with a `String` raw value gets this for free.
+/// A kind of value a setting can hold, how it is written to storage, and what
+/// a screen offers and calls each value. Anything with a `String` raw value gets
+/// its storage for free, and anything `CaseIterable` offers its cases in order.
 protocol SettingChoice: Sendable, Hashable {
     init?(stored: String)
     var stored: String { get }
+    /// Every value, in the order a screen offers them.
+    static var choices: [Self] { get }
+    /// What a screen calls the value: "Night", "∞".
+    var choiceLabel: String { get }
 }
 
 extension SettingChoice where Self: RawRepresentable, RawValue == String {
@@ -31,17 +36,50 @@ extension SettingChoice where Self: RawRepresentable, RawValue == String {
     var stored: String { rawValue }
 }
 
+extension SettingChoice where Self: CaseIterable {
+    static var choices: [Self] { Array(allCases) }
+}
+
 extension Bool: SettingChoice {
     init?(stored: String) { self.init(stored) }
     var stored: String { description }
+    static var choices: [Bool] { [false, true] }
+    var choiceLabel: String { self ? "On" : "Off" }
+}
+
+/// One value a setting can take, as a screen that doesn't know the setting's
+/// type lists it: its name in storage, which tells the options apart, and its
+/// label.
+///
+///     SettingOption(Appearance.night)   →   stored "night", label "Night"
+///
+/// Used by: SettingEntry, and the More tab's settings rows.
+struct SettingOption: Hashable, Sendable {
+    let stored: String
+    let label: String
+}
+
+extension SettingOption {
+    init<Value: SettingChoice>(_ value: Value) {
+        self.init(stored: value.stored, label: value.choiceLabel)
+    }
 }
 
 /// The part of a setting that doesn't depend on its value, so settings holding
-/// different kinds of value can sit in one list.
+/// different kinds of value can sit in one list, and a screen can show and
+/// change them without knowing their types.
+///
+/// Used by: Settings.entries, and the More tab, which lists the `user` ones.
 protocol SettingEntry: Sendable {
     var id: SettingID { get }
     var audience: SettingAudience { get }
     var label: String { get }
+    /// Every value it can take, in the order a screen offers them.
+    var options: [SettingOption] { get }
+    /// The value it reads as now.
+    @MainActor func currentOption(in settings: Settings) -> SettingOption
+    /// Sets it to one of its own options. Any other option stops the app.
+    @MainActor func choose(_ option: SettingOption, in settings: Settings)
 }
 
 /// One setting. Read and written as `settings[.compareCharts]`, which has the
@@ -58,3 +96,18 @@ struct Setting<Value: SettingChoice>: SettingEntry {
     /// The name the Settings screen (`user`) or the debug screen (`dev`) shows.
     let label: String
 }
+
+extension Setting {
+    var options: [SettingOption] { Value.choices.map { SettingOption($0) } }
+
+    @MainActor func currentOption(in settings: Settings) -> SettingOption {
+        SettingOption(settings[self])
+    }
+
+    @MainActor func choose(_ option: SettingOption, in settings: Settings) {
+        guard let value = Value(stored: option.stored), options.contains(option) else {
+            preconditionFailure("\(option.stored) is not one of \(id.rawValue)'s options")
+        }
+        settings[self] = value
+    }
+}
diff --git a/ios/Awzan/Services/Settings/SettingValues.swift b/ios/Awzan/Services/Settings/SettingValues.swift
index 394563e..eac761a 100644
--- a/ios/Awzan/Services/Settings/SettingValues.swift
+++ b/ios/Awzan/Services/Settings/SettingValues.swift
@@ -8,6 +8,14 @@ enum Appearance: String, CaseIterable, SettingChoice {
     case system
     case paper
     case night
+
+    var choiceLabel: String {
+        switch self {
+        case .system: return "System"
+        case .paper:  return "Paper"
+        case .night:  return "Night"
+        }
+    }
 }
 
 /// The quiz lengths Settings offers.
@@ -31,4 +39,13 @@ enum QuizLengthChoice: String, CaseIterable, SettingChoice {
         case .endless: return nil
         }
     }
+
+    var choiceLabel: String {
+        switch self {
+        case .five:    return "5"
+        case .ten:     return "10"
+        case .twenty:  return "20"
+        case .endless: return "∞"
+        }
+    }
 }
diff --git a/ios/Awzan/Services/Settings/SettingsTable.swift b/ios/Awzan/Services/Settings/SettingsTable.swift
index f5437e8..5c889f3 100644
--- a/ios/Awzan/Services/Settings/SettingsTable.swift
+++ b/ios/Awzan/Services/Settings/SettingsTable.swift
@@ -1,5 +1,6 @@
 // Every setting in the app, in one place. Adding one is a case in `SettingID`,
-// a row here, and a line in `Settings.entries`.
+// a row here, and a line in `Settings.entries`. A `user` one then shows on the
+// More tab, with its value type's choices, and no edit to the screen.
 
 extension Setting where Value == Bool {
     // Developer levers. All off in this version, except compareCharts.
````

From `b118da2 wiring: s8a`, the fixes from the check:

````diff
diff --git a/ios/Awzan/App/AppRoot.swift b/ios/Awzan/App/AppRoot.swift
index ace285d..26c0a14 100644
--- a/ios/Awzan/App/AppRoot.swift
+++ b/ios/Awzan/App/AppRoot.swift
@@ -17,7 +17,7 @@ struct AppRoot: View {
         if ProcessInfo.processInfo.environment["AWZAN_GALLERY"] != nil {
             DesignSystemGallery()
         } else {
-            content.onAppear(perform: openLaunchTab)
+            content.onAppear { openLaunchTab(environment: ProcessInfo.processInfo.environment) }
         }
         #else
         content
@@ -33,6 +33,9 @@ struct AppRoot: View {
     }
 
     #if DEBUG
+    // CHOICE: the names are written out here, not raw values on AppTab or its
+    // titles lower-cased. Any other name stops the app, as AWZAN_GALLERY does.
+
     /// The name `AWZAN_TAB` takes for each tab. Scripts pass these in, so a test
     /// pins them.
     ///
@@ -48,23 +51,26 @@ struct AppRoot: View {
 
     /// The tab a name opens. Nil for a name that is not a tab's.
     ///
-    /// Used by: openLaunchTab, and AppRootLaunchTabTests.
+    /// Used by: openLaunchTab(environment:), and AppRootLaunchTabTests.
     static func launchTab(named name: String) -> AppTab? {
         AppTab.allCases.first { launchName(of: $0) == name }
     }
 
-    /// Opens the tab `AWZAN_TAB` names, for taking screenshots from the command
-    /// line, as `ios/tools/agent-screen-shot.sh` does:
+    // CHOICE: the tab is set when the root first appears, not when the app
+    // model loads.
+
+    /// Opens the tab `AWZAN_TAB` names in the environment, for taking
+    /// screenshots from the command line, as `ios/tools/agent-screen-shot.sh` does:
     ///
     /// ```
     /// SIMCTL_CHILD_AWZAN_TAB=more xcrun simctl launch "Awzan Agents" com.awzan.Awzan
     /// ```
     ///
     /// A name that is not a tab's stops the app.
-    private func openLaunchTab() {
-        guard let name = ProcessInfo.processInfo.environment["AWZAN_TAB"],
-              case .success(let model) = startup
-        else { return }
+    ///
+    /// Used by: body (with the app's own environment), and AppRootLaunchTabTests.
+    func openLaunchTab(environment: [String: String]) {
+        guard let name = environment["AWZAN_TAB"], case .success(let model) = startup else { return }
         guard let tab = Self.launchTab(named: name) else {
             fatalError("AWZAN_TAB=\(name) is not one of \(AppTab.allCases.map(Self.launchName(of:)))")
         }
diff --git a/ios/Awzan/App/RootView.swift b/ios/Awzan/App/RootView.swift
index dbd336f..4ebd896 100644
--- a/ios/Awzan/App/RootView.swift
+++ b/ios/Awzan/App/RootView.swift
@@ -29,7 +29,7 @@ struct RootView: View {
     private func screen(for tab: AppTab) -> some View {
         switch tab {
         case .tables: TablesScreen(model: model.tables)
-        case .more: MoreScreen(model: MoreModel(settings: model.settings, bundle: .main))
+        case .more: MoreScreen(model: model.more)
         case .home, .practice: EmptyTab(title: tab.title)
         }
     }
diff --git a/ios/Awzan/Services/Settings/Setting.swift b/ios/Awzan/Services/Settings/Setting.swift
index 882f7db..7930a35 100644
--- a/ios/Awzan/Services/Settings/Setting.swift
+++ b/ios/Awzan/Services/Settings/Setting.swift
@@ -19,6 +19,9 @@ enum SettingAudience: Sendable {
     case user
 }
 
+// CHOICE: a value's label belongs to its type, so every setting holding that
+// type offers all its values, with the same labels.
+
 /// A kind of value a setting can hold, how it is written to storage, and what
 /// a screen offers and calls each value. Anything with a `String` raw value gets
 /// its storage for free, and anything `CaseIterable` offers its cases in order.
@@ -40,6 +43,8 @@ extension SettingChoice where Self: CaseIterable {
     static var choices: [Self] { Array(allCases) }
 }
 
+// CHOICE: a lever offers Off and On, though no screen shows them yet, as every
+// kind of value labels its values.
 extension Bool: SettingChoice {
     init?(stored: String) { self.init(stored) }
     var stored: String { description }
@@ -47,24 +52,6 @@ extension Bool: SettingChoice {
     var choiceLabel: String { self ? "On" : "Off" }
 }
 
-/// One value a setting can take, as a screen that doesn't know the setting's
-/// type lists it: its name in storage, which tells the options apart, and its
-/// label.
-///
-///     SettingOption(Appearance.night)   →   stored "night", label "Night"
-///
-/// Used by: SettingEntry, and the More tab's settings rows.
-struct SettingOption: Hashable, Sendable {
-    let stored: String
-    let label: String
-}
-
-extension SettingOption {
-    init<Value: SettingChoice>(_ value: Value) {
-        self.init(stored: value.stored, label: value.choiceLabel)
-    }
-}
-
 /// The part of a setting that doesn't depend on its value, so settings holding
 /// different kinds of value can sit in one list, and a screen can show and
 /// change them without knowing their types.
@@ -97,6 +84,8 @@ struct Setting<Value: SettingChoice>: SettingEntry {
     let label: String
 }
 
+// CHOICE: a screen that can't name a setting's type reads and writes it by
+// option. An option that is not the setting's own stops the app.
 extension Setting {
     var options: [SettingOption] { Value.choices.map { SettingOption($0) } }
 
@@ -104,8 +93,17 @@ extension Setting {
         SettingOption(settings[self])
     }
 
+    /// The value one of its own options names. Nil for any other option, even
+    /// one with a value's stored name: `SettingOption(stored: "night", label: "Dark")`.
+    ///
+    /// Used by: choose(_:in:), and SettingOptionsTests.
+    func value(for option: SettingOption) -> Value? {
+        guard let value = Value(stored: option.stored), options.contains(option) else { return nil }
+        return value
+    }
+
     @MainActor func choose(_ option: SettingOption, in settings: Settings) {
-        guard let value = Value(stored: option.stored), options.contains(option) else {
+        guard let value = value(for: option) else {
             preconditionFailure("\(option.stored) is not one of \(id.rawValue)'s options")
         }
         settings[self] = value
diff --git a/ios/Awzan/Services/Settings/SettingOption.swift b/ios/Awzan/Services/Settings/SettingOption.swift
new file mode 100644
index 0000000..6ae90ae
--- /dev/null
+++ b/ios/Awzan/Services/Settings/SettingOption.swift
@@ -0,0 +1,19 @@
+// One value of a setting, as a screen that doesn't know the setting's type lists it.
+
+/// One value a setting can take, as a screen that doesn't know the setting's
+/// type lists it: its name in storage, which tells the options apart, and its
+/// label.
+///
+///     SettingOption(Appearance.night)   →   stored "night", label "Night"
+///
+/// Used by: SettingEntry, and the More tab's settings rows.
+struct SettingOption: Hashable, Sendable {
+    let stored: String
+    let label: String
+}
+
+extension SettingOption {
+    init<Value: SettingChoice>(_ value: Value) {
+        self.init(stored: value.stored, label: value.choiceLabel)
+    }
+}
````

## Leaves for later

- **`FUTURE FIX, list rows`** (`MoreGroup.swift`): when the design system has Home's list row and group (D3c), More's
  rows and box use them.
- **`FUTURE FIX, scroll and tap`** (`agent-screen-shot.sh`): it shows a tab as it first opens and does not scroll or
  tap, so the licences page and anything below the fold cannot be shot without an edit.
- **S8b:** the *Your data* section (Delete my history, with its count and alert) and the debug lists. It decides
  whether the alert's state makes `MoreModel` a class. If it does, `AppModel.more` becomes a stored property beside
  `tables`, and `RootView` does not change. The levers' Off / On labels are ready for the debug list.
- **Arabic text size**, when Q-15 is answered: one setting, as described above.
- **Privacy policy**, when there is a URL.
- **"While a quiz cover is up on return"**, from the Appearance acceptance line: check it when the quiz cover exists
  (S4.13).
- **A tap on the More tab**, when one can be made: the three lines no test reaches (*Not checked*).
- No `agent-screen-shot.test.sh` like the gallery script's. The brief asked for one script.
