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

*Written by the checker, not the writer.*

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
