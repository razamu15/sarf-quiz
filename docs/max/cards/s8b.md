# s8b · the rest of the More tab: Delete my history, and the debug page

*Branch `u/s8b` · base `9fd8bdd` · kind: Screen · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **A failed delete is left half done, in a file outside my list.** `HistoryService.deleteAllHistory()` marks every
   record deleted, then saves. When the save throws, the deletes stay pending in the context. A probe on macOS
   (`$TMPDIR/sprint-s8b/swiftdata/main.swift`, 3 rows, a read-only store) read `fetchCount` as **0** after the
   failed save, 3 with `includePendingChanges = false`, and 3 again after `context.rollback()`. So the count More
   reads after a failed delete says nothing is stored, and the next answer a quiz saves also commits the delete.
   The fix is two lines in `deleteAllHistory()`: roll back, then rethrow. Until then, More keeps the row on
   "Your history could not be deleted" for the rest of the launch (`FUTURE FIX, a failed delete` in
   `MoreHistoryModel.refresh()`), so it never shows an empty history that isn't true.
2. **Which engines you have read.** The repo records two reads. Sālim was read in full (`IOS_PORT_PLAN.md` 0.8:
   "you read this (R1)"). Muḍāʿaf had the calibration read: its grammar file and the start of its conjugator
   (`MAX_UTILISATION_PLAN.md`; `TRACKER.md` Wave 1 and `WORK_LOG.md` 2026-11-07 say "the R2 files"). D5 came out of
   that read, and `r2-d5` changed muḍāʿaf's stems after it. **Mahmūz, mithāl, ajwaf, nāqiṣ and lafīf: nothing is
   recorded**, so the page says "Not recorded". Tell me what you have read; each is one line in
   `VerbTypeGroup.engineReadState`. The R0 read (templates, shared grammar, the service router) is recorded too, but
   it belongs to no verb type, so the page has no row for it.

## What it is

**Your data · Delete my history**, between Study and About. The row's subtitle says "2,341 answers stored on this
device", or "Nothing stored yet", and then the row can't be tapped. A tap counts again and asks "Delete all 2,341
stored answers?", with "This cannot be undone.", **Delete** and **Cancel**. Delete removes every session, answer and
verdict through `HistoryService.deleteAllHistory()`, then counts again. A failed count or delete says so on the row,
with the reason, and the row can't be tapped. The count is read when the section appears and at the tap.

**Debug** (debug builds only), below About: one row that opens a page with the **developer levers** (every `dev`
setting, each with Off · On) and the **verb types** (each group's name, its backing from `engineBacking(for:)`, now
public, and its recorded read from one table).

S8a's hand-drawn box and Licences row are now the design system's `ListGroup` and `ListRow`.

## Files

| file | owns | used by |
|---|---|---|
| `Features/More/MoreHistoryModel.swift` | `MoreHistoryModel`: `storedHistory`, `deleteConfirmation`, `refresh()`, `askToDelete()`, `cancelDelete()`, `confirmDelete()` | `AppModel.moreHistory`, the Your data section |
| `Features/More/MoreHistoryModel+Types.swift` | `StoredHistory` (`nothingStored`, `stored(answerCount:)`, `countFailed`, `deleteFailed`, `canBeDeleted`), `DeleteConfirmation` | the model, the section |
| `Features/More/MoreYourDataSection.swift` | "Your data", the Delete row, the alert, the refresh on appearing | MoreScreen |
| `Features/More/MoreWording.swift` | + the row's subtitles, the alert's title, `MoreCopy.figure(_:)` (2,341), the section and button words | the section |
| `Features/More/MoreSettingRow.swift` | a setting's name and its segmented control (moved out of the Study section) | Study, the debug page's levers |
| `Features/More/MoreModel+Types.swift` | + `SettingRow.rows(for:in:)`, one audience's rows | `MoreModel.settingRows`, `MoreDebugModel.leverRows` |
| `Features/More/MoreDebugModel.swift` | `MoreDebugModel`: `leverRows`, `choose(_:for:)`, `verbTypeRows`; `MoreModel.debug` | the debug section and page |
| `Features/More/MoreDebugModel+Types.swift` | `VerbTypeRow` (group, term, backing, read) | the page |
| `Features/More/EngineReadState.swift` | `EngineReadState` and the table, `VerbTypeGroup.engineReadState` | `MoreDebugModel` |
| `Features/More/MoreDebugWording.swift` | the backing and read labels, `MoreDebugCopy` | the section and page |
| `Features/More/MoreDebugSection.swift` | "Debug" and the row that pushes the page | MoreScreen |
| `Features/More/MoreDebugPage.swift` | the levers and the verb types | the Debug row |
| `Features/More/MoreScreen.swift`, `MoreStudySection.swift`, `MoreAboutSection.swift`, `MoreModel.swift` | the new sections in order; `ListGroup`, `ListRow`; `MoreGroup.swift` deleted | — |
| `AwzanTests/MoreHistoryModelTests.swift` | the row, asking, cancel, delete over an in-memory store, a failed count, a failed delete (11) | |
| `AwzanTests/MoreDebugModelTests.swift` | the levers, flipping one, each backing, each recorded read (7) | |
| `AwzanTests/MoreDebugWordingTests.swift` | the labels and names (3) | |
| `AwzanTests/MoreWordingTests.swift` | + the subtitles, a failure's words, the question, the grouping (4 more) | |
| `AwzanTests/AppModelMoreTests.swift` | + More deletes the app's own history (1 more) | |
| *(wiring)* `App/AppModel.swift`, `App/RootView.swift`, `Services/Settings/Setting.swift`, SarfCore's `EngineBacking.swift` | see *Wiring* | |
| *(used-by)* `ListGroup`, `ListRow`, `SegmentedRow`, `SectionLabel`, `StatsService`, SarfQuiz's `VerbTypeGroup.term` | their `Used by:` lines | |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| Your data is its own `@Observable` class, kept on `AppModel` as `moreHistory` and handed to the screen by `RootView`. `MoreModel` stays a stateless struct, so S8a's tests are untouched. | make `MoreModel` the class, kept on `AppModel`, as S8a's card planned | no | `MoreHistoryModel`, wiring |
| The count is kept as last read, and read again when the section appears and at the tap. Nothing tells SwiftUI to redraw when a quiz saves, so a count read only while drawing could stay "Nothing stored yet". | read it on every draw | no | `MoreHistoryModel.refresh()` |
| The model is handed the count and the delete as functions (`stats.storedAnswerCount`, `history.deleteAllHistory`), so a test can make either fail | take the two services | no | `MoreHistoryModel.init` |
| With no count, or after a failed delete, the row can't be tapped and says why. A failed delete stays until the next launch (*Needs the owner* 1). | offer the delete without a number; count again | no | `StoredHistory.canBeDeleted` |
| The alert's count is read again at the tap, not taken from the row | the row's count | no | `askToDelete()` |
| One answer reads "1 answer stored on this device" and "Delete 1 stored answer?" | "Delete all 1 stored answers?" | no | `MoreWording.swift` |
| Counts are grouped as English writes them (2,341) whatever the region, as Practice's bar does | the phone's region | no | `MoreCopy.figure(_:)` |
| The question is the alert's title; "This cannot be undone." is its message | both in the title | no | `MoreYourDataSection` |
| The Delete title is in `Midad.wrong`, the only red, while it can delete, and in `inkFaint` when it can't. No chevron: it opens no page. | ink always; a chevron | no | `MoreYourDataSection.DeleteRow` |
| More's boxes are `ListGroup` and the Licences row is a `ListRow`, pushing its page with `navigationDestination(isPresented:)`. `MoreGroup` and its `FUTURE FIX, list rows` are gone. | keep S8a's box and row | no | `MoreAboutSection`, `MoreStudySection` |
| The debug page's levers reuse the Study row (`MoreSettingRow`) and Off · On segments, as `Bool` labels itself | a `Toggle`, which needs the value's type that `SettingEntry` hides | no | `MoreDebugPage` |
| Debug is a section below About, with one row that pushes one page. Every debug file is `#if DEBUG`. | rows on More itself; a sheet | no | `MoreDebugSection` |
| A read is one of three: read, calibration read, not recorded. Muḍāʿaf shows "Calibration read". | muḍāʿaf "Read", as the tracker's "the R2 files" could be taken | no | `EngineReadState` |
| The read table is an extension on `VerbTypeGroup` in the app, debug only: review state, not morphology | in SarfCore beside `engineBacking(for:)` | no | `EngineReadState.swift` |
| Lafīf, with no engine, shows "Not recorded" beside "Unbuilt", like every other group | a fourth case, "nothing to read" | no | `engineReadState` |
| The backings read "Engine", "Corpus", "Unbuilt" | longer phrases | no | `MoreDebugWording.swift` |
| `EngineBacking` is public too, since the public function returns it | — | no | `EngineBacking.swift` |

## Proof

- `ios/tools/agent-app-test.sh <worktree> -only-testing:AwzanTests/<suite>` for MoreHistoryModelTests,
  MoreDebugModelTests, MoreDebugWordingTests, MoreWordingTests, MoreModelTests, MoreStudySectionTests,
  AppModelMoreTests, StoredAnswerCountTests: **60 tests in 8 suites pass**, `** TEST SUCCEEDED **`
  (`$TMPDIR/sprint-s8b/app-test-1.log`). The build's only warning is the old one in Tables' `ChartPickersSection.swift`.
- `swift test --package-path ios/Packages/SarfCore --filter EngineBackingTests`: 1 test passes. SarfCore builds with
  the public API.
- `xcodebuild build -configuration Release -destination 'generic/platform=iOS Simulator'`: `** BUILD SUCCEEDED **`,
  so nothing outside `#if DEBUG` reaches a debug type (`$TMPDIR/sprint-s8b/release-build.log`).

**Not checked:**

- Nothing was tapped and no screenshot was taken (D55: one simulator pass at the end). Delete, Cancel, the alert, the
  Debug row and a lever were not tapped. Paper and Night were not seen. The views' bindings (`isAsking`,
  `MoreDebugPage.selection(of:in:)`) have no test.
- "Home returns to *No drills yet*" after a delete: Home's screen is not on this base. Its model must read the stats
  again when it appears.
- The refresh after a quiz is reasoned, not seen. A quiz can't end with More on screen, so the section always
  appears again before it is seen.
- A failed delete on a device. The test stands one in by marking rows deleted, then throwing. The probe showed the
  real behaviour on macOS.
- Not run: the full app suite, SarfCore's and SarfQuiz's full suites. SarfQuiz's change is one doc line.

## Wiring

`wiring: s8b` (`4226cf7`):

- `AppModel.swift`: `let moreHistory: MoreHistoryModel`, made in `init` from a `StatsService` of its own over
  `historyContainer.mainContext` (`calendar: .autoupdatingCurrent`) and `history.deleteAllHistory`. **At merge:** once
  S6.2's `AppModel.stats` (D49) is in, pass `stats.storedAnswerCount` and drop the local one.
- `RootView.swift`: `MoreScreen(model: model.more, history: model.moreHistory)`.
- `EngineBacking.swift`: `public enum EngineBacking`, `public func engineBacking(for:)`, each doc naming the debug
  page.
- `Setting.swift`: `SettingEntry`'s `Used by:` names the debug page.

## Leaves for later

- `FUTURE FIX, a failed delete` (`MoreHistoryModel.refresh()`): drop the guard once `deleteAllHistory()` rolls back
  (*Needs the owner* 1).
