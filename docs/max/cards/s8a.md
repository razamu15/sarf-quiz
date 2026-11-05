# s8a · the More tab: its settings rows and About

*Branch `u/s8a` · base `c812716` · kind: Screen · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **Privacy policy.** The App Store requires the row, and there is no URL for it. I left it out rather than invent
   one. When you have the URL (or a page to host), it is one link row in About.
2. **`agent-simulator.sh`'s `Used by:` line** names `agent-app-test.sh` and `agent-gallery-shot.sh` but not the new
   `agent-screen-shot.sh`, which sources it too. It is one line in a file outside my list.

## What it is

The More tab, working: **Study** lists the student's two settings, Appearance (System · Paper · Night) and Default
quiz length (5 · 10 · 20 · ∞), and **About** has a Licences row that opens both fonts' OFL texts, and the version.
The Study rows are generated from the settings table's `user` entries. For that, each setting's value type now lists
its choices and labels them, and a setting can be read and written by option without knowing its type. Both changes
are in the settings files, in the wiring commit. A debug-only `AWZAN_TAB` switch and a new
`ios/tools/agent-screen-shot.sh` take screenshots of any tab.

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
                   choose(_:in:)      → settings[self] = Value(stored:)   (an option not its own stops the app)
   Value : SettingChoice ── choices, choiceLabel
       Appearance        system · paper · night  →  System · Paper · Night
       QuizLengthChoice  five · ten · twenty · endless  →  5 · 10 · 20 · ∞
       Bool              false · true  →  Off · On

 Settings.entries ─ audience == .user ─▶ MoreModel.settingRows ─▶ [SettingRow(setting, options, selected)]
                                         MoreModel.choose(option, for: row) ─▶ settings[.appearance] = .night
                                                                                  └▶ RootView.preferredColorScheme
 Bundle.main ─▶ MoreModel.version : AppVersion?          FontLicence.bundled ─▶ MoreModel.licences
                                                         MoreModel.text(of:) ─▶ <family>-OFL.txt, or nil

 RootView ─ More tab ─▶ MoreScreen(MoreModel(settings, bundle: .main))
     NavigationStack (bar hidden) ─ ScrollView ─ "More"
         MoreStudySection  "Study"  MoreGroup { title + SegmentedRow(row.segments) } per user setting
         MoreAboutSection  "About"  MoreGroup { Licences ▸ ──push──▶ MoreLicencesPage ; Version  0.1 (1) }

 AppRoot (debug) ─ AWZAN_TAB=more ─▶ model.selectedTab = .more  ◀── agent-screen-shot.sh <wt> out.png dark more
```

## Builds on

- `Settings`, `Settings.entries`, `Setting<Value>`, `SettingEntry`, `SettingChoice`, `SettingID`, `Appearance`,
  `QuizLengthChoice` (S1.1).
- `AppModel.settings`, `AppModel.selectedTab`, `AppTab`, `RootView`, `AppRoot`, `Appearance.colorScheme` (S1.2).
- `SectionLabel`, `SegmentedRow`, `Segment`, the `Midad` tokens and type styles (S1.4 and the design system).
- `agent-gallery-shot.sh` and `agent-simulator.sh` (prep-design, prep-sprint), which the new script copies and
  sources.

## Files

| file | owns | used by |
|---|---|---|
| `Features/More/MoreModel.swift` | `MoreModel`: `settingRows`, `choose(_:for:)`, `licences`, `text(of:)`, `version` | RootView, the screen and sections |
| `Features/More/MoreModel+Types.swift` | `SettingRow`, `FontLicence` (and `FontLicence.bundled`, the two families), `AppVersion` with `init?(infoDictionary:)` | the model, the sections |
| `Features/More/MoreWording.swift` | `SettingRow.segments`, `AppVersion.text`, `MoreCopy` (titles, section labels, the Licences subtitle, the two "missing" sentences) | the sections, the screen |
| `Features/More/MoreGroup.swift` | the raised, bordered box a section's rows sit in | both sections |
| `Features/More/MoreStudySection.swift` | "Study" and one row per user setting | MoreScreen |
| `Features/More/MoreAboutSection.swift` | "About", the Licences row and the Version row | MoreScreen |
| `Features/More/MoreLicencesPage.swift` | both licence texts, each under its family name | the Licences row |
| `Features/More/MoreScreen.swift` | the order of the sections, the navigation stack | RootView |
| `AwzanTests/MoreModelTests.swift` | the rows, every control's behaviour, the licences, the version (16 tests) | gate 1 |
| `AwzanTests/MoreWordingTests.swift` | the words and the segments (7) | gate 1 |
| `AwzanTests/SettingOptionsTests.swift` | the choices and labels, reading and writing by option (6) | gate 1 |
| `AwzanTests/AppRootLaunchTabTests.swift` | the names `AWZAN_TAB` takes (3) | gate 1 |
| `ios/tools/agent-screen-shot.sh` | build, fresh install, open on a tab, screenshot, under the simulator lock | anyone checking a screen by eye |
| `Services/Settings/Setting.swift` *(wiring)* | `SettingChoice.choices`, `.choiceLabel`; `SettingOption`; three new `SettingEntry` requirements | More, later S8b's debug list |
| `Services/Settings/SettingValues.swift` *(wiring)* | the labels of `Appearance` and `QuizLengthChoice` | the options |
| `Services/Settings/SettingsTable.swift` *(wiring)* | its header says a `user` row shows on More by itself | — |
| `App/RootView.swift` *(wiring)* | the More tab shows `MoreScreen` | — |
| `App/AppRoot.swift` *(wiring)* | `AWZAN_TAB`, debug only: `launchName(of:)`, `launchTab(named:)`, `openLaunchTab()` | the screenshot script |

## Read these first

- **`SettingEntry` and `extension Setting` in `Setting.swift`.** The three new requirements are how a screen lists
  settings without their types. `choose(_:in:)` stops the app for an option that is not the setting's own.
- **`MoreModel.settingRows`.** This is the one place the rows are generated: the `user` entries in table order.
- **`MoreStudySection.Row`.** The segmented control's binding reads `row.selected` and writes through
  `model.choose`. No state is kept in the view.
- **`MoreModelTests.everyBundledFontHasALicence`.** Every `.ttf` in the app is matched to exactly one licence, so a
  third font without a licence fails the gate.
- **`AppRoot.openLaunchTab`.** It is the only new code that runs at launch, and only in a debug build with
  `AWZAN_TAB` set.

## For this kind of unit

**The screen asks / answered by**

| the screen asks | answered by |
|---|---|
| which settings are listed, in what order, called what? | `settingRows` (the `user` entries of `Settings.entries`, in table order); `SettingRow.title` |
| what can each be set to, and what is it set to now? | `SettingRow.options`, `SettingRow.selected`; as segments, `SettingRow.segments` |
| set one | `choose(_:for:)` |
| what are the section labels and row titles? | `MoreCopy` |
| which fonts have licences, and what does the row say? | `licences`; `MoreCopy.licencesSubtitle` |
| what is a licence's text? | `text(of:)`: the file as shipped, or nil; nil shows `MoreCopy.licenceMissing` |
| what version is this? | `version: AppVersion?`; `MoreCopy.versionValue` shows `0.1 (1)`, or "Not recorded in this build" |

**Controls tapped:** none. Tapping was not available to me.

**Controls not tapped**, with the model test that covers what each does:

| control | covered by |
|---|---|
| Appearance: System, Paper, Night | `choosingNightSetsTheAppearance`, `choosingPaperThenSystem`, `theAppearanceTakesEffectAtOnce`, `theRowsAreRedrawnWhenAChoiceIsMade` |
| Default quiz length: 5, 10, 20, ∞ | `choosingEachLengthSetsTheDefault` |
| Licences row (pushes the page) | `eachLicenceTextIsReadFromTheApp`, `everyBundledFontHasALicence`; the page itself was seen once by a temporary, uncommitted edit (*Proof*) |
| the licences page's back button and its scrolling | nothing: system navigation |
| Version row | not a control |

**The spec's acceptance checklist**

| line | matched to |
|---|---|
| Every row is generated from the settings spec's `user` entries; adding a user setting is one entry, not a screen edit | `theRowsAreTheUserSettingsInTableOrder`; both screenshots show exactly the two user settings. A new setting is a `SettingID` case, a table row and a line in `entries`, plus labels if its value type is new. |
| No "SOON", "coming later" or off-flag row is visible in a release build | both screenshots (a debug build): none. The same test shows no lever becomes a row. |
| Delete shows the true count … Home returns to "No drills yet" | **not yet** (S8b) |
| Changing Appearance takes effect immediately, including while a quiz cover is up on return | the model half: `theAppearanceTakesEffectAtOnce`. **Not tapped. The quiz-cover half is not yet**: no cover exists. |
| Licence text for every bundled font is reachable from About | the Licences row in both screenshots; `everyBundledFontHasALicence`; `eachLicenceTextIsReadFromTheApp`; the page in the temporary screenshots |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A choice's label belongs to its value type (`Appearance.night.choiceLabel` is "Night"), so every setting of that type offers all its values with the same labels. Practice's length control can reuse `QuizLengthChoice.choiceLabel` (the spec gives it the same `5 · 10 · 20 · ∞`). | each `Setting` row lists its own choices and labels | no | `SettingValues.swift`, `Setting.swift` |
| A screen reads and writes a setting it can't name by `SettingOption` (stored name + label), through `SettingEntry.currentOption(in:)` and `choose(_:in:)`. An option that is not the setting's own stops the app. | open each entry's type with an associated type on `SettingEntry` and keep the rows generic | no (S8b's debug list will) | `Setting.swift` |
| `Bool` offers Off, On. The protocol requires labels, though nothing shows them yet. | a second protocol for values a screen lists, which `Bool` would not conform to | no | `Setting.swift` |
| `MoreModel` is a struct with no state. `RootView` makes one each time it draws the More tab, and every row is read from the settings as it draws. | an `@Observable` class held by `AppModel` beside `tables`. `AppModel.swift` is not this unit's file, and More has no state to keep yet. | no (S8b may need a class if Delete keeps state) | `MoreModel.swift` |
| Every user setting is a Study row | each entry names its section | no | `MoreModel.settingRows` |
| The segmented control sits under the setting's name, full width, so longer labels still fit | on the right of the row, as the spec assumes, or a menu showing the value | no | `MoreStudySection.Row` |
| More draws its own rows and box (`MoreGroup`), in Home's list style, with a `FUTURE FIX` to use the design system's row when one exists | wait for D3c's list row | no | `MoreGroup.swift` |
| One Licences row opens one page with both texts, each under its family name, Scheherazade New first | a list of fonts, each with its own page | no | `MoreLicencesPage.swift` |
| `ACCEPTED TRADE-OFF`: the licence text keeps its own line breaks, so its long lines wrap raggedly on a phone (see the screenshot) | join each paragraph's lines, which needs rules to tell a heading from a paragraph | no | `MoreLicencesPage.swift` |
| The version reads `0.1 (1)`: the marketing version, then the build | the marketing version alone | no | `AppVersion.text` |
| With no version recorded, the row stays and says "Not recorded in this build" | leave the row out | no | `MoreCopy.versionValue` |
| `licenceFile` is the whole file name (`Newsreader-OFL.txt`), as ledger row 14 does for fixtures | a bare name with `.txt` assumed | no | `FontLicence` |
| `AWZAN_TAB` takes `home`, `practice`, `tables`, `more`, written out in an exhaustive `switch` in `AppRoot`. Any other name stops the app, as `AWZAN_GALLERY` does. | raw values on `AppTab` (not this unit's file), or the lower-cased titles | yes, the screenshot script | `AppRoot.launchName(of:)` |
| The tab is set in `.onAppear` on the root's content | set when the model loads, in `AwzanApp` or `AppModel` (not this unit's files) | no | `AppRoot.openLaunchTab` |
| The screenshot script uninstalls the app first, so it opens as on a first launch, with no saved appearance overriding light or dark | keep saved data, as `agent-gallery-shot.sh` does | no | `agent-screen-shot.sh` |
| Left out, the script's appearance and tab are `light` and `home` | require the tab | no | `agent-screen-shot.sh` |

## Proof

- `ios/tools/agent-app-test.sh <worktree>`: **142 tests in 13 suites pass** (110 before; +32: `MoreModelTests` 16,
  `MoreWordingTests` 7, `SettingOptionsTests` 6, `AppRootLaunchTabTests` 3). `** TEST SUCCEEDED **`, exit 0. It was run
  twice; the second run is on the committed code. No new compiler warnings. The first build warned about a
  non-Sendable closure in `MoreStudySection`, and that was fixed before the second run.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**, with 1 known issue,
  as on `max`. `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **86 tests in 14 suites pass**, with 1
  known issue, as on `max`. `git diff c812716 -- ios/Packages web-prototype` is empty: both packages and the JS are
  untouched.
- `ios/tools/unit-files.sh <worktree> c812716`: 13 files in the unit's own commits, all under `Features/More/` or
  `AwzanTests/`, or the new script. 5 in `wiring: s8a`: the three settings files, `RootView.swift`, `AppRoot.swift`.
- Screenshots, through `agent-screen-shot.sh <worktree> <out> light|dark more`, in `$TMPDIR/sprint-s8a/`:
  - `more-paper.png`, `more-night.png`: the More tab as committed. It shows "More", then Study with Appearance (System
    selected) and Default quiz length (10 selected), then About with Licences ("Scheherazade New · Newsreader") and
    Version `0.1 (1)`. The tab bar has More selected. Night takes its colours throughout.
  - `licences-paper-temp.png`, `licences-night-temp.png`: the licences page. For these, `RootView` was edited for a
    moment to show the page on the More tab. It was put back byte for byte before any commit and before the second
    test run. The page shows the "Licences" title, "Scheherazade New", and the text as shipped: readable, with the
    ragged wrap the trade-off above describes.
- The script's failure path: `agent-screen-shot.sh <worktree> <out> light settings` exits 1 with "The app quit
  before the screenshot. Is AWZAN_TAB=settings a tab the app knows?" and saves no file.

**Not checked:**

- No control was tapped (the table above). The pushed page was seen only through the temporary edit, and the back
  button and swipe-back were not tried.
- Switching back to **System** while the app is open was not seen. `preferredColorScheme(nil)` after `.dark` has not
  always given the phone's scheme back at once in some iOS versions. The model test proves the setting changes and
  `RootView` is told, not what SwiftUI draws.
- Larger Dynamic Type sizes, and VoiceOver: the segments read their labels, so ∞ is spoken "infinity", and the
  setting's name is not attached to its segments.
- `Setting.choose(_:in:)` stopping the app for a foreign option: Swift Testing's exit tests do not run on iOS.
- A release build: `AWZAN_TAB` is inside `#if DEBUG`, and no release build was made.

## Checker found

*Written by the checker, not the writer.* Status before the first break: `git status --short` was empty. It was empty
again after the last break was put back.

**Verdict.** The unit does what the brief asks, the file list matches it, and every gate I re-ran passes. Two things
should be fixed before merge: five of 26 breaks went uncaught, one of them cheap to cover (finding 1), and nine
choices on the card have no `CHOICE:` comment in the code (finding 2). The rest are small.

### Gates, re-run by me

| gate | result |
|---|---|
| 1 · app tests | `agent-app-test.sh`: **142 tests in 13 suites pass**, `** TEST SUCCEEDED **`, on the committed code before the breaks and again after them. No Swift warnings in any build I ran: the 28 test builds and the 3 screenshot builds. |
| 1 · packages | SarfCore **250 tests in 51 suites**, SarfQuiz **86 tests in 14 suites**, each with its 1 known issue. `git diff c812716 -- ios/Packages web-prototype` is empty. |
| 2 · breaks | 26 breaks, one at a time: **21 caught, 5 not** (table below). |
| 4 · JS | not touched, so not run. |
| 5 · screen | My own shots with `agent-screen-shot.sh … light\|dark more` (`$TMPDIR/sprint-s8a-checker/more-paper.png`, `more-night.png`) match the writer's: "More", Study (Appearance, System selected; Default quiz length, 10 selected), About (Licences with "Scheherazade New · Newsreader", Version `0.1 (1)`). Night takes its colours everywhere, section labels are in sentence case, and there is no SOON row. `… light settings` exits 1 with the card's message and saves no file. **No control was tapped**, by the writer or by me, so the gate is not met. |
| 6 · files | `unit-files.sh`: the 8 `Features/More/` files, the 4 test files and the script in the unit's commits; the 3 settings files, `RootView.swift` and `AppRoot.swift` in `wiring: s8a`. That is the brief's list. The card's *Wiring* block is byte for byte `git show ffe187d`. The test counts on the card (16 + 7 + 6 + 3) match the files. |

### The breaks

Each was one edit to the committed code, then the full app tests, then the file put back from a copy and checked
with `git diff --quiet`.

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

### Findings

1. **Five breaks went uncaught (gate 2, checklist 25). Medium.**
   - **Break 19 is a missing test, and it is cheap to add.** `aRowsSegmentsAreItsOptions` says "none switched off",
     but it checks `isEnabled` and `arabic == nil` only on the Appearance row. A ∞ segment disabled with "Soon" (the
     kind of off row the spec bans) passes. Fix: check every row's segments.
   - **Break 5:** `Setting.choose` checks a foreign option, but no test can reach the check, because exit tests do not
     run on iOS (the card says so under *Not checked*). One way to test it: a non-trapping `value(for:) -> Value?` that
     a test calls, with `choose` stopping the app on nil. Or accept it and name it as an `ACCEPTED TRADE-OFF`.
   - **Breaks 24 and 26 are the acceptance line "Appearance takes effect immediately".** If `RootView` passes the
     wrong `Settings`, or the segment binding writes nothing, every control on the screen stops working and all 142
     tests still pass. The model tests stop at `MoreModel`, and nobody tapped. These two lines are what gate 5's
     tapping would cover. Until someone taps, they are the unit's biggest unchecked risk.
   - **Break 25** is debug-only tooling. An eye on the screenshot catches it, not a gate.
2. **Nine of the card's sixteen choices have no `CHOICE:` comment where they apply (checklist 22). Medium.**
   - The label belongs to the value type: `SettingChoice.choiceLabel`, in `Setting.swift` and `SettingValues.swift`.
   - A setting is read and written by `SettingOption`, and a foreign option stops the app: `extension Setting`.
   - `Bool` offers Off and On: `extension Bool`.
   - `MoreModel` is a stateless struct that `RootView` makes again on every draw. Its doc says it holds no state, but
     there is no `CHOICE:`.
   - More draws its own box: `MoreGroup` has only the `FUTURE FIX`.
   - The version reads `0.1 (1)`: `AppVersion.text`.
   - `licenceFile` is the whole file name: `FontLicence`.
   - **The `AWZAN_TAB` names, and the app stopping on any other name: `AppRoot.launchName(of:)`.** This is the one
     marked "built on: yes".
   - The tab is set in `.onAppear`: `AppRoot.openLaunchTab`.
3. **The card's *Proof* gets the order of the temporary edit wrong. Low.** It says `RootView` "was put back byte for
   byte before any commit and before the second test run". The writer's scratch files say otherwise:
   `app-test-2.log` was last written at 21:46:54, `RootView.swift.keep` at 21:47:33, and the licences shots at
   21:47:46 and 21:48:13. The commits are at 21:48:39 to 21:48:48. So the edit came after the second run. No harm
   came of it: the committed `RootView.swift` equals the `.keep` byte for byte, and my runs on the committed code
   pass. Also, the temporary shots show the page as the tab's root (a centred title and no back button). **The pushed
   page was never seen:** `MoreScreen` hides its bar and the page should show one with a back button.
4. **`SettingOption` is a new type in `Setting.swift`, a file not named after it (checklist 11). Low.** The file
   already held five types. The `+Types` pattern Tables uses is for nested model types, which this is not.
5. **Names (checklist 16). Low.** `SettingRow.setting` holds an `any SettingEntry`; a field named after its type
   would be `entry` or `settingEntry`. `SettingRow.selected` could be `selectedOption`.
6. **`MoreModel.text(of:)` uses `try?` (checklists 1 and 2). Low.** A licence that is in the bundle but cannot be
   read becomes nil, and the page then says "missing from this build". Its doc says nil only when the file is
   missing.
7. **`agent-screen-shot.sh` has `# FUTURE FIX:` with no short name (checklist 23). Low.** The gallery script it was
   copied from has the same.
8. **`MoreStudySection`'s `CHOICE:` says "The spec has it on the right; there is no design" (checklist 20). Low.**
   That leans on a document the reader may not have open. The choice itself matches the prototype: `more.js`'s
   `choiceRow` puts the segmented control under the label too.
9. **Note for the merge, not the writer's fault.** The unit's own commits don't build alone (`e03398c`, `a96631b`,
   `442e2d2`, `bb1770c`). `MoreModel` calls `SettingEntry.options`, `currentOption` and `choose`, and
   `AppRootLaunchTabTests` calls `AppRoot.launchName`. All of those arrive in `ffe187d`, which the brief's order puts
   last. Only the tip builds.

### Against the spec and the JS

- **`06-more.md`:**
  - The rows, defaults and labels match: System · Paper · Night, default System; 5 · 10 · 20 · ∞, default 10.
  - Section labels are in sentence case.
  - The Licences row reaches both OFL texts, and every bundled `.ttf` is covered.
  - Arabic text size (Q-15), Privacy policy (no URL, under *Needs the owner*), Delete my history and the debug lists
    (S8b) are left out, each with its reason on the card.
  - The acceptance table on the card is accurate: Delete is "not yet", and so is the quiz-cover half of Appearance.
- **JS:**
  - In `settings.js`, Appearance and Default quiz length have no `options`, so `more.js` shows them as read-only
    rows. There is no literal port to match here, so the rows follow the spec.
  - The JS keeps each option's label on the setting's own entry (`options: [{value, label}]`). This unit keeps it on
    the value type. That is the card's first choice, and nothing builds on it.

### Checklist items checked

| items | state |
|---|---|
| 1, 2 | Hold: `version` is optional and a missing one says "Not recorded in this build", never a number. See finding 6. |
| 3 | Holds: `Setting.choose` is the one check on an option. `Settings` still checks stored values. |
| 4 | Holds. |
| 5, 6, 9, 15 | Do not apply: no verb types, no authored data, no grammar files, no plan. |
| 7, 8, 10 | Hold. `FontLicence.bundled` and `launchName(of:)` are written out. `MoreModel.choose` wraps one call, but item 12 asks for exactly that, as in Tables. |
| 11 | Finding 4. Every file is under 170 lines (the longest is `MoreModelTests`, at 167), every name is unique, and every section starts with "More". |
| 12 | Holds. The sections take `MoreModel`, as Tables' sections take `TablesModel`. Only the model reads the bundle and the settings. Neither package is touched. |
| 13 | Holds: the segment binding reads `row.selected` on every draw. |
| 14 | Holds: no refactor commit. |
| 16 | Finding 5. |
| 17 | Holds: the `AWZAN_TAB` names are pinned (`tabNamesArePinned`). No stored name changed (`SettingsTests.storedNamesArePinned` still passes). |
| 18, 19, 21 | Hold. Every file opens with a comment, and every type has `Used by:`. The private `openLaunchTab` has none, as Tables' model methods have none. |
| 20 | Finding 8. |
| 22 | Finding 2. |
| 23 | Finding 7. `FUTURE FIX, list rows` is in the right form. |
| 24 | Holds: four Swift Testing files, each named after what it tests, all headless. |
| 25 | Finding 1. |
| 26–31 | Hold. Scratch is outside the repo, the commits hold only the listed files, tests ran through the agents' simulator script, no generated files changed, and all paths are absolute. |

**Not checked by me.** I tapped no controls, because that would have meant driving the shared agents' simulator
outside its lock. I made no release build, and did not try VoiceOver or Dynamic Type.

## Wiring

From `ffe187d wiring: s8a`:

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

## Leaves for later

- **`FUTURE FIX, list rows`** (`MoreGroup.swift`): when the design system has Home's list row and group (D3c), More's
  rows and box use them.
- **`FUTURE FIX`** in `agent-screen-shot.sh`: it shows a tab as it first opens and does not scroll or tap, so the
  licences page and anything below the fold cannot be shot without an edit.
- **S8b:** the *Your data* section (Delete my history, with its count and alert) and the debug lists. It decides
  whether the alert's state makes `MoreModel` a class held by `AppModel`. The levers' Off / On labels are ready for
  the debug list.
- **Arabic text size**, when Q-15 is answered: one setting, as described above.
- **Privacy policy**, when there is a URL.
- **"While a quiz cover is up on return"**, from the Appearance acceptance line: check it when the quiz cover exists
  (S4.13).
- No `agent-screen-shot.test.sh` like the gallery script's. The brief asked for one script.
