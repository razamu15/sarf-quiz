# sheet-heights · the answer sheet's two heights, its note's bold names, its head's column, and the parse gallery pieces retired

*Branch `u/sheet-heights` · base `ac2715d` · kind: Screen and design system · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **Two files off the brief's list.** `SheetSurface.swift`: the grab bar it draws had to become the handle, and go
   when there is nothing to open. Its old `init(content:)` still draws the still bar, so `FullTablePeek` is untouched.
   `QuizWording.swift` (`QuizCopy`): the note's words and the handle's two VoiceOver names live there.
2. **A doc still names `ParseAxes` as a component:** `product-spec/reference/design-system.md:98–105` and `:137–139`.
   In Swift the parse card's rows are `QuizParseAnswers` over `AxisStack`, `AxisGroup` and `Chip`. The docs are yours.
3. **The retire commit builds only with the `wiring:` commit after it.** The gallery's `parse-axes` line can only
   change in `wiring:`.

## What was built

- **D64, bold names.** `QuizCopy.rowsMissed` returns `[AnswerSheetNotePart]`, made of `.plain` words and
  `.axisName` names. The model passes it through as `verdictNote`. The sheet draws it as one paragraph with each name
  in semibold. The words are unchanged.
- **D66, the column.** The verdict, the note and the readings form one column. Full table sits beside it, level with
  the verdict's top. The CHOICE that moved them to full width is now an ACCEPTED TRADE-OFF: three readings run to four
  lines.
- **D65, two heights.** The sheet is still the docked bottom inset.
  - **Short:** the verdict, the note, Full table and Continue.
  - **Tall:** adds the readings, the diff, the explanation and the tips. It can take all the room under the compact
    card, and the details scroll inside it when they must.
  - **The handle:** `SheetGrabBar.handle` is a button. A tap or a drag up opens the sheet; a tap or a drag down
    closes it. VoiceOver names it "Show the explanation" or "Hide the explanation".
  - **Each new question opens short.** The change slides in 260ms; under reduced motion it happens at once.
  - **No handle** when every block fits a short room (a third of the height under the bar). The sheet then shows
    every block.
  - **The cap is gone.** The half-height cap and its CHOICE are removed. The inset is now exactly as tall as the
    sheet; the old frame made it half the screen whatever the sheet's height.
- **D60, retired.** `ParseAxes`, `ParseRow`, `ParseChip`, `ParseAxesTests`, `ParseChipTests` and AnswerBench's
  `parse-axes` page are deleted. Their names are gone from every Used by line. Nothing was used only by them:
  `AnswerState.ungraded`, `AnswerPicking`, `AxisLevel` and the `RenderedView` helpers all have other callers.

## Files

| file | what changed |
|---|---|
| `DesignSystem/Components/AnswerSheetNotePart.swift` (new) | the note's parts |
| `DesignSystem/Components/AnswerSheetHeight.swift` (new) | `.short(room:open:)`, `.tall(close:)` |
| `DesignSystem/Components/SheetGrabBar.swift` (new) | `.drawn`, `.handle(label:dragTowards:action:)` |
| `DesignSystem/Components/AnswerSheet.swift` | the note's text, the head's column, the two heights, the unseen copy that measures every block |
| `DesignSystem/Components/SheetSurface.swift` | a bar drawn still, a handle, or none |
| `Features/Quiz/QuizScreen.swift` | `isSheetTall`, reset on each question; the short room; the cap removed |
| `Features/Quiz/QuizAnswerSheetSection.swift` | the height, from `isTall` and `shortRoom` |
| `Features/Quiz/QuizWording.swift`, `QuizModel+Sheet.swift`, `QuizModel+Types.swift`, `QuizModel.swift` | the note in parts; the handle's names |
| `DesignSystem/Gallery/QuizComponentsBench.swift`, `AnswerBench.swift` | the sheet short and tall, and fitting with no handle; the parse card page gone |
| Components `ParseAxes`, `ParseRow`, `ParseChip`; tests `ParseAxesTests`, `ParseChipTests` | deleted |
| `AxisGroup`, `AxisStack`, `Chip`, `AnswerPicking`, `AxisLevel`, `AnswerState`, `QuizParseAnswers`, `RenderedView`, `RenderedViewArea` | the retired names taken out |
| Tests `AnswerSheetTests`, `SheetSurfaceTests` (new), `QuizCopyTests`, `QuizModelSheetTests`, `AnswerBenchTests` | as above |
| `used-by:` `RunningText`, `AnswerSheetDetails`, `RenderedView`, `RenderedViewArea`, `RenderedViewDifference` | the new and the removed callers |
| `wiring:` `DesignSystemGallery.swift` | the `parse-axes` bench removed |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| 1 · A short sheet is allowed a third of the height under the bar (`shortSheetShare`). Every block fitting in that means no handle: about 240pt on a 402×874 phone, so a right derived-noun sheet fits and a right meaning sheet gets a handle | a fixed height in points; half; always a handle | no | `QuizScreen` (`CHOICE`) |
| 2 · The readings wait for the tall sheet, with the explanation, as the brief lists them. The short head is the verdict, the note and Full table | keep the readings in the short head, as the spec's head block has them | no | `AnswerSheet` (`CHOICE`) |
| 3 · The handle doesn't follow the finger. A drag of 10pt or more that ends up (or down) switches the height when the finger lifts, and the 260ms slide follows | the sheet tracks the finger and snaps to the nearer height | no | `SheetSurface.topOfThePanel` |
| 4 · The handle takes taps and drags across the panel's whole width, in the bar's 29pt strip | a 44pt band, which pushes the head down 15pt | no | `SheetSurface.barStrip` |
| 5 · A panel with no bar keeps 20pt above its first block (the side padding) | the bar's 29pt strip, empty | no | `SheetSurface` (`CHOICE`) |
| 6 · The sheet measures every block with an unseen copy of itself behind it, and the details' height there too, before it is opened | `ViewThatFits` (a fix round dropped it for leaving the details blank); adding up measured parts | no | `AnswerSheet.everyBlockMeasured` |
| 7 · A tall sheet may take all the room under the compact card; the bar and the card stay | cap the tall sheet below that | no | `QuizScreen` (`CHOICE`) |
| 8 · `SheetSurface.init(content:)` stays and draws the bar still, so the peek's call is unchanged | one init, the peek passing `.drawn` | no | `SheetSurface` |
| 9 · The note's parts are a design-system enum, `.plain` and `.axisName` | an `AttributedString` from the model | no | `AnswerSheetNotePart` |

## Not checked

- **Nothing was driven on the simulator** (D55: a short check follows the merge). That covers the tap, the drag,
  the slide, reduced motion, the VoiceOver names, and the rise.
- **Whether the first missed row lands just under the card with the short sheet.** The scroll code is unchanged. On
  a card whose rows all fit above the short sheet nothing scrolls, and the missed row stays where it is, in view.
- **The order of two first-frame events:** a sheet measured to fit may grow by its details just after the
  after-Check scroll has run.
- **No test taps or drags the handle.** `QuizScreen` has no tests, so the reset to short on each question is
  untested.
- **The handle's strip is 29pt tall,** under the 44pt the spec asks of a control.
- **No Paper or Night screenshots.**

## Tests run

`ios/tools/agent-app-test.sh <worktree>` with `-only-testing:` for AnswerSheetTests, SheetSurfaceTests, QuizCopyTests,
QuizModelSheetTests, QuizModelTests, QuizModelAnswerAreaTests, QuizComponentsBenchTests, AnswerBenchTests,
DesignSystemGalleryTests and QuizWordingTests: **75 tests in 10 suites passed**, once. The tree was built with `xcodebuild
build-for-testing` for the simulator (exit 0) before each code commit. The retire commit was built together with
the `wiring:` change.
