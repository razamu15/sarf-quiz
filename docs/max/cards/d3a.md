# d3a · the answer components

*Branch `u/d3a` · base `2742c56` · kind: Component · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **Two of the brief's names clash with SarfQuiz, so I built under other names.** SarfQuiz already has public
   `AnswerOption` and `AxisRow` (the skeleton's types: an option as offered, and a parse row as asked). The app is one
   module that imports SarfQuiz. Inside the app, a view called `AnswerOption` would hide the model, so the quiz model
   would have to write `SarfQuiz.AnswerOption`. In `AwzanTests`, which imports both, the plain name stops compiling.
   I checked that with `swiftc`: two modules each declaring `AnswerOption`, and a third importing both, fails with
   *"ambiguous use of 'init()'"*. So:
   - **built:** `AnswerOptionButton` (the view) beside `AnswerOption` (the model). The axis view is `AxisGroup`, after
     the design's own words for ChartScope, *"three axis groups"*, beside `AxisRow` (the model).
     A quiz test can then name `AnswerOption` and `AnswerOptionButton` with no prefix.
   - **or:** keep the brief's `AnswerOption` and `AxisRow` for the views. Every quiz file and test then writes
     `SarfQuiz.AnswerOption` and `SarfQuiz.AxisRow`, e.g. `let picked: [SarfQuiz.AnswerOption]`.
   - **or:** rename the SarfQuiz types instead (`OfferedOption`, `ParseAxisRow`). That renames no saved key, but the
     skeleton is built on.

   I recommend the first. Each rename is one commit while only the gallery uses the views.
2. **Four lines in `DesignSystemGallery.swift`, not one.** The answer options alone fill a screen, and a gallery
   screenshot does not scroll. So the one bench file, `AnswerBench`, has four pages: `answer-options`,
   `answer-chips`, `parse-axes`, `typed-answer`. The other way is one page with most of it cut off in the screenshot.
3. **An option is 65pt tall, not 60.** I measured it on the screenshot: 196px at 3x. The cause is d3-0's open item 6:
   an Arabic style is laid out at the font's own line (57pt at 28pt), not at `arabicTitle`'s 50. The typed field is
   64pt, as designed, because its own minimum is taller than the text. This is a `FUTURE FIX` in
   `AnswerOptionButton`. The fix belongs in `TypeStyle`, which is not my file.
4. **D3-0's `Used by:` lines are now behind.** `AnswerState`, `SignText`, `SectionLabel`, `VerdictMark` and
   `FlowLayout` say "Built for" or "later" the parse card and the options, which now use them. They are not my files.
5. **The graded parse card still waits for you** (plan Appendix B, D3a). `ParseAxes` takes only picked-or-not, so it
   cannot draw a graded card by mistake. `AxisGroup` already takes the row's ✓/✕, and `Chip` takes every graded
   state, so either answer is built from pieces that exist.
6. **The axis row's verdict mark is 13pt; the design's is 15.** That comes from `SectionLabel`, which is not my file.

## What it is

The pieces a quiz answers with. The **answer chip** is `Chip`'s new answering role: the six answer states on the chip
surface, a tick box on a `many` row, `· missed` and the ✓/✕ after the label, and the English struck on a wrong pick.
Tables' chips are pixel-identical. **AnswerOptionButton** is the 60pt option: English and Arabic, or Arabic alone,
with a governing particle drawn through `SignText` and turning red once graded. **AxisGroup** and **AxisStack** are the
labelled chip rows and the column they stand in, built once for ChartScope and the parse card. **ParseAxes** is the
parse card's five rows before Check. **TypedAnswerField** is the right-to-left Arabic field in its four looks. Every
decision about a look is a small pure function with a test.

## Picture

```
AnswerState (d3-0) ─ fill(on:) borderColor borderStyle mark word strikesEnglish englishInk(on:) arabicInk(on:) shadow(on:)
     │                                 │
     │ on: .chip                       │ on: .option
     ▼                                 ▼
ChipRole                          AnswerOptionButton(english:arabic:governingParticle:state:picking:action:)
  .choosing(isSelected:isEnabled:)    ├ TickBox(isTicked:surface: .option)   if picking.showsTickBox(in: state)
  .answering(state, picking:)        ├ VerdictMark.image  ·  "· missed" = verdictText(word:followsEnglish:)
     │ fill · inks · border ·        └ SignText(arabicLine(word:governingParticle:),
     │ showsTickBox · isTicked ·                marking: signClusters(governingParticle:state:), .arabicTitle)
     │ mark · word · strike ·
     │ isButton · traits         AnswerPicking  .one · .many
     ▼                              showsTickBox(in:)  accessibilityTraits(in:)   ◄── ChipRole, AnswerOptionButton
Chip(_:isSelected:isEnabled:action:)    ◄── Tables' FormChipsSection (unchanged)
Chip(_:answer:picking:action:)          ◄── ParseAxes
  graded → drawn without a Button (a disabled button is dimmed)
  .answerCrossFade(state)  ── AnswerCrossFade.animation(for:reduceMotion:)  120ms, nil under reduced motion

AxisStack { AxisGroup(_:note:mark:hint:level:) { chips } … }        16pt apart
                 └ SectionLabel(label, note, mark) · FlowLayout { chips } · Hint(hint)
                   level .under: 8pt · 2pt `line` rule · 12pt          AxisLevel .top · .under

ParseAxes([ParseRow(_:note:level:picking:chips:)])
            ParseRow.chips: [ParseChip(_ label:, isPicked:, action:)]   ParseChip.state = .ungraded(isPicked:)
     └ AxisStack { ForEach row: AxisGroup { ForEach chip: Chip(label, answer: chip.state, picking: row.picking) } }

TypedAnswerField(_ label:, text:, isRight: Bool?, onSubmit:)    @FocusState inside
     look = TypedAnswerLook.current(isFocused:isRight:)   .idle · .focused · .correct · .wrong
     └ TypedAnswerBox(look:) { TextField } — or { Text } once checked
                  fill · borderColor 1.5pt · shadow (.focusRing on .focused) · arabicTitle, centred, RTL

Gallery/AnswerBench  .options  .chips  .parseCard  .typedAnswer   parseRows(picks:)
     └ DesignSystemGallery.benches (wiring): answer-options · answer-chips · parse-axes · typed-answer
```

## Builds on

From d3-0: `AnswerState`, `AnswerSurface`, `VerdictMark`, `SignText`, `SectionLabel` (with its note and mark), `Hint`
and `MidadShadow.focusRing`. From earlier: `FlowLayout`, `ChipLabel`, `TypeStyle`, the `Midad` tokens, `GalleryBench`,
and the test helpers `RenderedView` and `ShadowLayers`.

## Files

| file | owns | used by |
|---|---|---|
| `Components/AnswerPicking.swift` | `AnswerPicking`: one or many; whether a state shows a tick box; VoiceOver traits | `ChipRole`, `AnswerOptionButton`, `ParseRow` |
| `Components/TickBox.swift` | `TickBox`: side, tick size, fill, border and tick ink per surface | `Chip`, `AnswerOptionButton` |
| `Components/ChipRole.swift` | `ChipRole`: choosing or answering, and every part of a chip's look for each | `Chip` |
| `Components/Chip.swift` *(edited)* | `Chip`'s two inits; one face drawn from a role | Tables' `FormChipsSection`, `ParseAxes`, `AxisGroup`'s previews, the bench |
| `Components/AnswerCrossFade.swift` | `.answerCrossFade(_:)`: 120ms between answer states, none under reduced motion | `Chip`, `AnswerOptionButton` |
| `Components/AnswerOptionButton.swift` | the option; `arabicLine`, `signClusters`, `verdictText` | the bench; next the quiz's choice questions |
| `Components/AxisLevel.swift` | `.top`, `.under` | `AxisGroup`, `ParseRow` |
| `Components/AxisGroup.swift` | one axis: label, note, mark, chips, hint; the under rule | `ParseAxes`, the bench; next ChartScope |
| `Components/AxisStack.swift` | the column of groups, 16pt apart | `ParseAxes`, the bench; next ChartScope |
| `Components/ParseChip.swift` | one parse chip: label, picked, tap; its state | `ParseRow`, `ParseAxes` |
| `Components/ParseRow.swift` | one parse row in plain values | `ParseAxes` |
| `Components/ParseAxes.swift` | the parse card's rows before Check | the bench; next the quiz's parse question |
| `Components/TypedAnswerLook.swift` | the four looks; `current(isFocused:isRight:)`; fill, border, shadow | `TypedAnswerField`, `TypedAnswerBox` |
| `Components/TypedAnswerBox.swift` | the field's box in one look | `TypedAnswerField`, the bench |
| `Components/TypedAnswerField.swift` | the field: focus, keyboard traits, submit; text once checked | the bench; next Write the word |
| `Gallery/AnswerBench.swift` | four gallery pages; `parseRows(picks:)` sample | `DesignSystemGallery`, `ParseAxes`' previews |
| `DesignSystemGallery.swift` *(wiring)* | four bench lines | the gallery |
| `AwzanTests/AnswerPickingTests`, `TickBoxTests`, `ChipRoleTests`, `ChipTests`, `AnswerCrossFadeTests`, `AnswerOptionButtonTests`, `AxisGroupTests`, `ParseChipTests`, `ParseAxesTests`, `TypedAnswerLookTests`, `TypedAnswerFieldTests`, `AnswerBenchTests` | one per thing tested | app tests |
| `AwzanTests/RenderedViewRuns.swift` | `RenderedView.longestRun(of:)`: the longest stretch of one colour in a row, to find a strike | `ChipTests`, `AnswerOptionButtonTests` |

Paths are under `ios/Awzan/DesignSystem/` unless they start with `AwzanTests`.

## Read these first

- `ChipRole`: the whole chip look in one place. The choosing cases are what Tables drew before, and
  `ChipRoleTests` pins them. The answering cases read `AnswerState` on `.chip`. `isButton` is why a graded chip is not
  a disabled button.
- `AnswerOptionButton.signClusters(governingParticle:state:)`: the particle's clusters, and only once graded.
- `AnswerPicking.showsTickBox(in:)`: the box is a fact of the set and the state, never of how many answers are right.
- `AxisGroup.body`: the `.under` indent (8 + 2 + 12) that ChartScope and the parse card share.
- `TypedAnswerLook.current(isFocused:isRight:)`: grading wins over focus.

## For this kind of unit

| component | init | every state it draws |
|---|---|---|
| `Chip`, choosing *(unchanged)* | `Chip(_ label: ChipLabel, isSelected: Bool, isEnabled: Bool = true, action:)` | selected (`select`, `onSelect` text) · unselected (raised, `ink`, Arabic `inkMuted`) · disabled (raised, `inkFaint`, dashed 4/3, dimmed by the disabled button). A **disabled chosen** chip now looks like any disabled one, not filled. |
| `Chip`, answering | `Chip(_ label: ChipLabel, answer: AnswerState, picking: AnswerPicking, action:)` | `untouched` · `picked` (`select` fill) · on `many` both with an 18pt tick box: empty, or ticked (`onSelect` box, `select` tick) · `correct` ✓ · `missed` dashed, `· missed` ✓ · `wrong` ✕, numeral and English struck · `rest` clear, faint. Graded: no box, no button. All 40pt high. |
| `TickBox` | `TickBox(isTicked: Bool, surface: AnswerSurface)` | empty · ticked; 22pt on `.option` (ticked `select`, `onSelect` tick), 18pt on `.chip` (ticked `onSelect`, `select` tick) |
| `AnswerOptionButton` | `AnswerOptionButton(english: String?, arabic: String, governingParticle: String?, state: AnswerState, picking: AnswerPicking, action:)` | English + Arabic, or Arabic alone on the right · `many`: 22pt box, empty or ticked · `untouched` lifted · `picked` `selectSoft` · `correct` ✓ · `missed` dashed ✓ `· missed` (alone, `missed`, when Arabic-only) · `wrong` ✕, English struck · `rest` Arabic muted · particle `ink` before grading, `sign` in every graded state |
| `AxisGroup` | `AxisGroup(_ label: String, note: String? = nil, mark: VerdictMark? = nil, hint: String? = nil, level: AxisLevel, chips:)` | top · under (8pt, 2pt `line` rule, 12pt) · with a note · with ✓ or ✕ · with a hint under the chips · with choosing chips (ChartScope) or answer chips (parse) |
| `AxisStack` | `AxisStack(groups:)` | groups 16pt apart on one left edge |
| `ParseAxes` | `ParseAxes(_ rows: [ParseRow])`; `ParseRow(_:note:level:picking:chips:)`; `ParseChip(_:isPicked:action:)` | the card at rest · with picks: a `one` row's pick filled, a `many` row's picks filled and ticked · Iʿrāb under Tense. **Before Check only.** |
| `TypedAnswerField` | `TypedAnswerField(_ label: String, text: Binding<String>, isRight: Bool?, onSubmit:)` | idle (raised, `lineStrong` 1.5) · focused (`select` border, focus ring) · correct (`correctSoft`, `correct`) · wrong (`wrongSoft`, `wrong`); once checked it shows the word as text and takes no typing |
| `TypedAnswerBox` | `TypedAnswerBox(look: TypedAnswerLook, content:)` | any of the four looks around any content; the gallery's still focused look |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| The option view is `AnswerOptionButton` and the axis view `AxisGroup`, because SarfQuiz has `AnswerOption` and `AxisRow` | the brief's names, with `SarfQuiz.` written before the models (see *Needs the owner* 1) | the quiz screen will | those files |
| One `Chip` with two roles (`ChipRole.choosing` / `.answering`), not a second chip view | an `AnswerChip` view in its own file, repeating the chip's slots and padding | the parse card | `ChipRole`, `Chip` |
| A graded chip or option is drawn without a button. A disabled plain button dims its label: on the Tables bench, form IX's numeral draws at `#cac4ba`, not `ink-faint` `#9a9084` | `.disabled(true)`, and lose the verdict colours | no | `ChipRole.isButton`, `AnswerOptionButton.body` |
| The design system has its own `AnswerPicking` (`one`, `many`); the screen maps SarfQuiz's `SelectionRule` onto it | take a `showsTickBox: Bool` | the parse card, the options | `AnswerPicking.swift` |
| A `many` answer is a toggle to VoiceOver (`.isToggle`), a `one` answer a button, selected while picked; a graded one neither | the button-and-selected traits Tables' chips have | no | `AnswerPicking.accessibilityTraits(in:)` |
| Every missed option prints its word, on a `one` set too, and an Arabic-only option prints `missed` alone in the English slot | the design's previews: the word only after English, only on a `many` set | no | `AnswerOptionButton.verdictText` |
| `governingParticle` has no default; a caller says `nil` | default `nil`, so a meaning option could silently lose its particle | no | `AnswerOptionButton.init` |
| The particle is red in every graded state, from `state.isGraded` | only on the right option | no | `signClusters` |
| A disabled chosen chip is raised and dashed, not filled (the design's `:disabled` wins over its chosen chip) | keep the `select` fill, which hides its faint label | Practice's iʿrāb group will | `ChipRole.fill` |
| `AxisGroup` takes an optional hint, drawn inside the group's 8pt spacing | ChartScope puts its hint after the group, 16pt down | ChartScope will | `AxisGroup.init` |
| `AxisLevel` (`.top`, `.under`) with no default, not a Bool | `isUnder: Bool = false` | the parse card, ChartScope | `AxisLevel.swift` |
| `AxisStack` is its own small view (a 16pt column), so the parse card and ChartScope share it | each writes `VStack(spacing: Midad.space4)` | the parse card, ChartScope | `AxisStack.swift` |
| `ParseAxes` takes plain rows. Each chip carries `isPicked` and its own tap, so nothing picks by position; there is no graded input | generic ids with a picked set per row | the parse card | `ParseRow`, `ParseChip` |
| A parse row's note is text the screen passes, not added to every `many` row | add `select all that apply` here | the parse card | `ParseRow.note` |
| The field owns its focus; the screen cannot raise the keyboard itself | take a `FocusState<Bool>.Binding` | no | `TypedAnswerField` |
| `TypedAnswerBox` is public, so the gallery shows the focused look without a keyboard | a gallery-only init on the field | no | `TypedAnswerBox.swift` |
| The field has no placeholder; its label is for VoiceOver | a faint placeholder (the CSS styles one; no preview sets one) | no | `TypedAnswerField` |
| `arabicTitle` (28/50) for the typed word; `caption` (12/500) for `· missed`; `label` (13/600) for an option's English, as the token's note says | the design's 30/60, 11–12/600 and 14/500, which no token holds | no | `TypedAnswerBox`, `Chip`, `AnswerOptionButton` |
| The tick glyph is an SF Symbol at 13pt (option) and 11pt (chip); the marks are 17pt (option) and 13pt (chip), by eye | the design's drawn SVG sizes | no | `TickBox`, `AnswerOptionButton`, `Chip` |
| Answer states cross-fade in 120ms, and not under reduced motion. Choosing chips and the field do not fade (the CSS gives the field no transition) | no fade until the quiz screen | no | `AnswerCrossFade` |
| Four gallery pages from one bench file, each one screen tall | one page, cut off in the screenshot | the shot script's page names | `AnswerBench`, the wiring |
| Rendered sizes are compared within 0.01pt; the `line` rule is found at tolerance 1, because a strong border's soft edge comes within 6 levels of `line` | exact `==`, which fails on thirds of a point | no | the tests |

## Proof

- **App tests** (`ios/tools/agent-app-test.sh`), on the code as committed: **217 tests in 32 suites passed**,
  `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3a/tests/run5.log`). 58 tests in 12 suites are new. The base had 159 in 20.
  The only `warning:` line is Xcode's App Intents step. A build with every new file touched showed no Swift warning.
- **SarfCore and SarfQuiz untouched:** `git diff 2742c56..HEAD -- ios/Packages web-prototype` is empty.
- `ios/tools/unit-files.sh`: 29 files in the unit's own commits (15 components and 1 gallery file, of which only
  `Chip.swift` already existed, and 13 test files), and `DesignSystemGallery.swift` alone in `wiring: d3a`.
- **Tables unchanged:** the `tables-components` bench before (`2742c56`) and after, compared pixel by pixel below the
  status bar: **0 pixels differ** (1206×2622). Files: `$TMPDIR/sprint-d3a/shots/tables-before-light.png` and
  `shots/r2/tables-after-light.png`.
- **Screenshots**, looked at against `AnswerOption.html`, `Chip.html`, `ParseAxes.html`, `ChartScope.html`, `.sq-input`
  in `bundle.css` and screenshots 02, 07 and 08. All are in `$TMPDIR/sprint-d3a/shots/r2/`, which is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3a/shots/r2/`:
  - `answer-options-light.png`, `answer-options-dark.png`: the box (empty, ticked), correct, missed (`· missed`),
    wrong (struck), rest, and Arabic-only with لَمْ / لَنْ, ink before grading and red after. They match the preview's
    states and screenshot 07.
  - `answer-chips-light.png`, `answer-chips-dark.png`: answer chips in every state, then the ChartScope groups (Iʿrāb
    under Tense, greyed with its note; Voice with its hint), and the graded doer row with ✕ on its label. These match
    `ParseAxes.html`'s *missed one* figure.
  - `parse-axes-light.png`, `parse-axes-dark.png`: the five rows with Form I, present, marfūʿ and she picked. They match
    screenshot 02.
  - `typed-answer-light.png`, `typed-answer-dark.png`: empty, typed, focused (focus ring), right, wrong. They match
    screenshot 08.
  - I measured on the screenshots: an option is 65.3pt (60 designed, see *Needs the owner* 3), options sit 8pt apart,
    and a typed box is 64pt.
- The screenshots were taken before the cross-fade became a pure function (`AnswerCrossFade.animation`), which
  changes nothing at rest.

**Not checked:**
- Taps, focus and typing in the running app. The gallery's pages are static.
- The 120ms fade, by eye.
- VoiceOver, and whether `.isToggle` reads as a toggle.
- That autocorrection off also turns spell checking off on a device. UIKit's default spell checking follows
  autocorrection, and I did not test it.
- The `#Preview`s in Xcode's canvas.
- The largest Dynamic Type, beyond the previews written for it. No screenshot was taken at that size.
- `swift test` for either package. Both are untouched by diff, and I did not run them.

## Checker found

## Wiring

```diff
@@ -13,6 +13,10 @@ struct DesignSystemGallery: View {
         // CHOICE: the Tables bench's id is `tables-components`, after what it holds.
         GalleryBench(id: "tables-components", title: "Components · what Tables needs") { TablesComponentsBench() },
         GalleryBench(id: "shared-pieces", title: "Shared components") { SharedPiecesBench() },
+        GalleryBench(id: "answer-options", title: "Answer options") { AnswerBench.options },
+        GalleryBench(id: "answer-chips", title: "Answer chips · axis groups") { AnswerBench.chips },
+        GalleryBench(id: "parse-axes", title: "The parse card") { AnswerBench.parseCard },
+        GalleryBench(id: "typed-answer", title: "The typed answer") { AnswerBench.typedAnswer },
     ]
```

## Leaves for later

- **The graded parse card** waits for the owner: collapse each right row to a line, or share one Arabic line. Then
  `ParseAxes` takes a graded input. `FUTURE FIX, the graded parse card` (`ParseAxes`).
- **ChartScope** is now `AxisStack` plus three `AxisGroup`s of choosing chips and a count line. The unit that builds it
  decides Q-06 (whether the greyed iʿrāb group vanishes or stays disabled).
- **The quiz screen** maps SarfQuiz's `SelectionRule` to `AnswerPicking`, its `AxisRow`s to `ParseRow`s, and
  `AnswerState.graded(isPicked:isRight:)` to each option. It also owns the Arabic keyboard gate and whether the typed
  field takes focus on its own.
- `FUTURE FIX, Arabic line height` (`AnswerOptionButton`): an option is 65pt, not 60. The fix is in `TypeStyle`.
- `FUTURE FIX, spelled Arabic for VoiceOver` (`AnswerOptionButton`): the spec wants an Arabic answer readable letter by
  letter.
