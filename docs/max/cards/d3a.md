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
2. **Five lines in `DesignSystemGallery.swift`, not one** (two `wiring: d3a` commits). The answer options alone fill
   a screen, and a gallery screenshot does not scroll. So the one bench file, `AnswerBench`, has five pages:
   `answer-options`, `answer-options-arabic`, `answer-chips`, `parse-axes`, `typed-answer`. The fifth came in the
   fix round, when the bench had to show the Arabic-only `missed` and `wrong` options too. The other way is one page
   with most of it cut off in the screenshot.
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
7. **An answer chip is 40pt tall, under the 44pt the quiz asks of a control** (`02-quiz.md`, `platform.md`). The chip
   keeps the design's 40 in both roles, so Tables is unchanged. Which do you want for answer chips?
   - **40, the design** (built): the parse card stays as dense as the design draws it; a tap target is 4pt short.
   - **44 for answer chips only** (recommended): one value on `ChipRole`; Tables keeps 40. Each line of chips
     grows 4pt: the bench's تَنْصُرُ card has eight lines of chips, so it is 32pt taller.
   - **44 for every chip:** Tables' form chips grow too, and its bench is no longer pixel-identical.
   - **a 44pt hit area around a 40pt face:** looks like the design, taps like the spec, but the 8pt gap between chip
     rows has to shrink to 4 to keep the look, so `FlowLayout`'s spacing differs by role.

## What it is

The pieces a quiz answers with. The **answer chip** is `Chip`'s new answering role: the six answer states on the chip
surface, a tick box on a `many` row, `· missed` and the ✓/✕ after the label, and the English struck on a wrong pick.
Tables' chips are pixel-identical. **AnswerOptionButton** is the 60pt option: English and Arabic, or Arabic alone,
with a governing particle drawn through `SignText` and turning red once graded. **AxisGroup** and **AxisStack** are the
labelled chip rows and the column they stand in, built once for ChartScope and the parse card. **ParseAxes** is the
parse card's five rows before Check. **TypedAnswerField** is the right-to-left Arabic field in its four looks, with a
faint `…` while empty; the screen owns its focus, and Return checks only a word that is not blank. Every decision
about a look is a small pure function with a test.

## Picture

```
AnswerState (d3-0) ─ fill(on:) borderColor borderStyle mark word strikesEnglish englishInk(on:) arabicInk(on:) shadow(on:)
   + AnswerState+VerdictText: verdictText(followsLabel:)   "· missed" after a label, "missed" alone
     │                                 │
     │ on: .chip                       │ on: .option
     ▼                                 ▼
ChipRole                          AnswerOptionButton(english:arabic:governingParticle:state:picking:action:)
  .choosing(isSelected:isEnabled:)    ├ TickBox(isTicked: TickBox.isTicked(for: state), surface: .option)
                                     │                                     if picking.showsTickBox(in: state)
  .answering(state, picking:)        ├ VerdictMark.image  ·  state.verdictText(followsLabel: english != nil)
     │ fill · inks · border ·        └ SignText(arabicLine(word:governingParticle:),
     │ showsTickBox · isTicked ·                marking: signClusters(governingParticle:state:), .arabicTitle)
     │ mark · verdictText · strike ·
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

TypedAnswerField(_ label:, placeholder:, text:, isFocused: FocusState<Bool>.Binding, isRight: Bool?, onSubmit:)
     look = TypedAnswerLook.current(isFocused:isRight:)   .idle · .focused · .correct · .wrong
     └ TypedAnswerBox(look:) { TextField(prompt: placeholder in inkFaint) } — or { Text } once checked
                  fill · borderColor 1.5pt · shadow (.focusRing on .focused) · arabicTitle, centred, RTL
     Return → onSubmit only if TypedAnswerField.canCheck(text)   (not blank; Check can share it)

Gallery/AnswerBench  .options  .arabicOptions  .chips  .parseCard  .typedAnswer   parseRows(picks:)
     │                                    TypedAnswerSample(typed:isRight:)  holds a word and a @FocusState
     └ DesignSystemGallery.benches (wiring): answer-options · answer-options-arabic · answer-chips · parse-axes ·
                                             typed-answer
```

## Builds on

From d3-0: `AnswerState`, `AnswerSurface`, `VerdictMark`, `SignText`, `SectionLabel` (with its note and mark), `Hint`
and `MidadShadow.focusRing`. From earlier: `FlowLayout`, `ChipLabel`, `TypeStyle`, the `Midad` tokens, `GalleryBench`,
and the test helpers `RenderedView` and `ShadowLayers`.

## Files

| file | owns | used by |
|---|---|---|
| `Components/AnswerState+VerdictText.swift` | `AnswerState.verdictText(followsLabel:)`: `· missed` after a label, `missed` alone | `ChipRole`, `AnswerOptionButton` |
| `Components/AnswerPicking.swift` | `AnswerPicking`: one or many; whether a state shows a tick box; VoiceOver traits | `ChipRole`, `AnswerOptionButton`, `ParseRow` |
| `Components/TickBox.swift` | `TickBox`: which answer is ticked (`isTicked(for:)`); side, tick size, fill, border and tick ink per surface | `Chip`, `ChipRole`, `AnswerOptionButton` |
| `Components/ChipRole.swift` | `ChipRole`: choosing or answering, and every part of a chip's look for each | `Chip` |
| `Components/Chip.swift` *(edited)* | `Chip`'s two inits; one face drawn from a role | Tables' `FormChipsSection`, `ParseAxes`, `AxisGroup`'s previews, the bench |
| `Components/AnswerCrossFade.swift` | `.answerCrossFade(_:)`: 120ms between answer states, none under reduced motion | `Chip`, `AnswerOptionButton` |
| `Components/AnswerOptionButton.swift` | the option; `arabicLine`, `signClusters` | the bench; next the quiz's choice questions |
| `Components/AxisLevel.swift` | `.top`, `.under` | `AxisGroup`, `ParseRow` |
| `Components/AxisGroup.swift` | one axis: label, note, mark, chips, hint; the under rule | `ParseAxes`, the bench; next ChartScope |
| `Components/AxisStack.swift` | the column of groups, 16pt apart | `ParseAxes`, the bench; next ChartScope |
| `Components/ParseChip.swift` | one parse chip: label, picked, tap; its state | `ParseRow`, `ParseAxes` |
| `Components/ParseRow.swift` | one parse row in plain values | `ParseAxes` |
| `Components/ParseAxes.swift` | the parse card's rows before Check | the bench; next the quiz's parse question |
| `Components/TypedAnswerLook.swift` | the four looks; `current(isFocused:isRight:)`; fill, border, shadow | `TypedAnswerField`, `TypedAnswerBox` |
| `Components/TypedAnswerBox.swift` | the field's box in one look | `TypedAnswerField`, the bench |
| `Components/TypedAnswerField.swift` | the field: the screen's focus, its placeholder, keyboard traits, `canCheck`, submit; text once checked | `TypedAnswerSample`; next Write the word |
| `Gallery/AnswerBench.swift` | five gallery pages; the option sets and `parseRows(picks:)` | `DesignSystemGallery`; the previews of the option, `ParseAxes` and the field |
| `Gallery/TypedAnswerSample.swift` | a field holding its own word and focus, as the quiz screen will | `AnswerBench`, `TypedAnswerFieldTests` |
| `DesignSystemGallery.swift` *(wiring)* | five bench lines | the gallery |
| `AwzanTests/AnswerPickingTests`, `TickBoxTests`, `ChipRoleTests`, `ChipTests`, `AnswerCrossFadeTests`, `AnswerOptionButtonTests`, `AnswerStateVerdictTextTests`, `AxisGroupTests`, `ParseChipTests`, `ParseAxesTests`, `TypedAnswerLookTests`, `TypedAnswerFieldTests`, `AnswerBenchTests` | one per thing tested | app tests |
| `AwzanTests/RenderedViewRuns.swift` | `RenderedView.longestRun(of:)`: the longest stretch of one colour in a row, to find a strike | `ChipTests`, `AnswerOptionButtonTests` |
| `AwzanTests/RenderedViewArea.swift` | `RenderedView.area(of:)`: how much of a view is one colour, to find a ticked box or a faint note | `AnswerOptionButtonTests`, `ParseAxesTests` |

Paths are under `ios/Awzan/DesignSystem/` unless they start with `AwzanTests`.

## Read these first

- `ChipRole`: the whole chip look in one place. The choosing cases are what Tables drew before, and
  `ChipRoleTests` pins them. The answering cases read `AnswerState` on `.chip`. `isButton` is why a graded chip is not
  a disabled button.
- `AnswerOptionButton.signClusters(governingParticle:state:)`: the particle's clusters, and only once graded.
- `AnswerPicking.showsTickBox(in:)` and `TickBox.isTicked(for:)`: the box is a fact of the set and the state, never
  of how many answers are right; the chip and the option ask the same two functions.
- `AxisGroup.body`: the `.under` indent (8 + 2 + 12) that ChartScope and the parse card share.
- `TypedAnswerField.init` and `TypedAnswerLook.current(isFocused:isRight:)`: the screen owns the focus, grading wins
  over it, and Return checks only what `canCheck` allows.

## For this kind of unit

| component | init | every state it draws |
|---|---|---|
| `Chip`, choosing *(unchanged)* | `Chip(_ label: ChipLabel, isSelected: Bool, isEnabled: Bool = true, action:)` | selected (`select`, `onSelect` text) · unselected (raised, `ink`, Arabic `inkMuted`) · disabled (raised, `inkFaint`, dashed 4/3, dimmed by the disabled button). A **disabled chosen** chip now looks like any disabled one, not filled. |
| `Chip`, answering | `Chip(_ label: ChipLabel, answer: AnswerState, picking: AnswerPicking, action:)` | `untouched` · `picked` (`select` fill) · on `many` both with an 18pt tick box: empty, or ticked (`onSelect` box, `select` tick) · `correct` ✓ · `missed` dashed, `· missed` ✓ · `wrong` ✕, numeral and English struck · `rest` clear, faint. Graded: no box, no button. All 40pt high (*Needs the owner* 7). |
| `TickBox` | `TickBox(isTicked: Bool, surface: AnswerSurface)` | empty · ticked; 22pt on `.option` (ticked `select`, `onSelect` tick), 18pt on `.chip` (ticked `onSelect`, `select` tick) |
| `AnswerOptionButton` | `AnswerOptionButton(english: String?, arabic: String, governingParticle: String?, state: AnswerState, picking: AnswerPicking, action:)` | English + Arabic, or Arabic alone on the right · `one`: no box · `many`: 22pt box, empty or ticked · `untouched` lifted · `picked` `selectSoft` · `correct` ✓ · `missed` dashed ✓ `· missed` (alone, `missed`, when Arabic-only) · `wrong` ✕, English struck · `rest` Arabic muted · particle `ink` before grading, `sign` in every graded state |
| `AxisGroup` | `AxisGroup(_ label: String, note: String? = nil, mark: VerdictMark? = nil, hint: String? = nil, level: AxisLevel, chips:)` | top · under (8pt, 2pt `line` rule, 12pt) · with a note · with ✓ (a right row) or ✕ (a row with a miss) · with a hint under the chips · with choosing chips (ChartScope) or answer chips (parse) |
| `AxisStack` | `AxisStack(groups:)` | groups 16pt apart on one left edge |
| `ParseAxes` | `ParseAxes(_ rows: [ParseRow])`; `ParseRow(_:note:level:picking:chips:)`; `ParseChip(_:isPicked:action:)` | the card at rest · with picks: a `one` row's pick filled, a `many` row's picks filled and ticked · Iʿrāb under Tense. **Before Check only.** |
| `TypedAnswerField` | `TypedAnswerField(_ label: String, placeholder: String, text: Binding<String>, isFocused: FocusState<Bool>.Binding, isRight: Bool?, onSubmit:)` | idle (raised, `lineStrong` 1.5), empty with a faint `…` · focused (`select` border, focus ring) · correct (`correctSoft`, `correct`) · wrong (`wrongSoft`, `wrong`); once checked it shows the word as text and takes no typing. Return calls `onSubmit` only when `canCheck(text)`. |
| `TypedAnswerBox` | `TypedAnswerBox(look: TypedAnswerLook, content:)` | any of the four looks around any content; the gallery's still focused look |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| The option view is `AnswerOptionButton` and the axis view `AxisGroup`, because SarfQuiz has `AnswerOption` and `AxisRow` | the brief's names, with `SarfQuiz.` written before the models (see *Needs the owner* 1) | the quiz screen will | those files |
| One `Chip` with two roles (`ChipRole.choosing` / `.answering`), not a second chip view | an `AnswerChip` view in its own file, repeating the chip's slots and padding | the parse card | `ChipRole`, `Chip` |
| A graded chip or option is drawn without a button. A disabled plain button dims its label: on the Tables bench, form IX's numeral draws at `#cac4ba`, not `ink-faint` `#9a9084` | `.disabled(true)`, and lose the verdict colours | no | `ChipRole.isButton`, `AnswerOptionButton.body` |
| The verdict word is printed by one function, `AnswerState.verdictText(followsLabel:)`, in its own extension file, which the chip and the option both call | each view writes its own `· ` | no | `AnswerState+VerdictText.swift` |
| Which answer is ticked is one function, `TickBox.isTicked(for:)` | the chip and the option each compare with `.picked` | no | `TickBox.swift` |
| The design system has its own `AnswerPicking` (`one`, `many`); the screen maps SarfQuiz's `SelectionRule` onto it | take a `showsTickBox: Bool` | the parse card, the options | `AnswerPicking.swift` |
| A `many` answer is a toggle to VoiceOver (`.isToggle`), a `one` answer a button, selected while picked; a graded one neither | the button-and-selected traits Tables' chips have | no | `AnswerPicking.accessibilityTraits(in:)` |
| Every missed option prints its word, on a `one` set too, and an Arabic-only option prints `missed` alone in the English slot | the design's previews: the word only after English, only on a `many` set | no | `AnswerOptionButton.face` |
| `governingParticle` has no default; a caller says `nil` | default `nil`, so a meaning option could silently lose its particle | no | `AnswerOptionButton.init` |
| The particle is red in every graded state, from `state.isGraded` | only on the right option | no | `signClusters` |
| A disabled chosen chip is raised and dashed, not filled (the design's `:disabled` wins over its chosen chip) | keep the `select` fill, which hides its faint label | Practice's iʿrāb group will | `ChipRole.fill` |
| `AxisGroup` takes an optional hint, drawn inside the group's 8pt spacing | ChartScope puts its hint after the group, 16pt down | ChartScope will | `AxisGroup.init` |
| `AxisLevel` (`.top`, `.under`) with no default, not a Bool | `isUnder: Bool = false` | the parse card, ChartScope | `AxisLevel.swift` |
| `AxisStack` is its own small view (a 16pt column), so the parse card and ChartScope share it | each writes `VStack(spacing: Midad.space4)` | the parse card, ChartScope | `AxisStack.swift` |
| `ParseAxes` takes plain rows. Each chip carries `isPicked` and its own tap, so nothing picks by position; there is no graded input | generic ids with a picked set per row | the parse card | `ParseRow`, `ParseChip` |
| A parse row's note is text the screen passes, not added to every `many` row | add `select all that apply` here | the parse card | `ParseRow.note` |
| The screen owns the field's focus (`isFocused: FocusState<Bool>.Binding`), so the quiz screen raises the keyboard as the question shows, as the web quiz does, and the gallery never does | the field focuses itself on appear, with a flag the gallery turns off; or keeps its focus private, as before | the quiz screen will | `TypedAnswerField.init` |
| The gallery and the tests draw a live field through `TypedAnswerSample`, which holds a word and a focus | a host view in each test file, and `@Previewable` state in each preview | no | `Gallery/TypedAnswerSample.swift` |
| `TypedAnswerBox` is public, so the gallery shows the focused look without a keyboard | a gallery-only init on the field | no | `TypedAnswerBox.swift` |
| The empty field shows a placeholder the screen passes, required: `…` in `inkFaint`, as the web quiz and the CSS have it | `String?`; or `…` written into the component | the quiz screen will | `TypedAnswerField.init` |
| Return submits only a word that is not blank, by `TypedAnswerField.canCheck(_:)`, which is public so Check can use the same rule | pass every Return on and let the quiz model ignore a blank one | the quiz screen will | `TypedAnswerField.canCheck` |
| `arabicTitle` (28/50) for the typed word; `caption` (12/500) for `· missed`; `label` (13/600) for an option's English, as the token's note says | the design's 30/60, 11–12/600 and 14/500, which no token holds | no | `TypedAnswerBox`, `Chip`, `AnswerOptionButton` |
| The tick glyph is an SF Symbol at 13pt (option) and 11pt (chip); the marks are 17pt (option) and 13pt (chip), by eye | the design's drawn SVG sizes | no | `TickBox`, `AnswerOptionButton`, `Chip` |
| Options and answer chips cross-fade in 120ms, and not under reduced motion. Choosing chips and the field do not fade. The CSS gives only the option a transition, so the answer chip's fade is mine | fade only the option, as the CSS does; or no fade until the quiz screen | no | `AnswerCrossFade` |
| An answer chip is 40pt, the design's chip, under the quiz's 44pt for a control (*Needs the owner* 7) | 44 for answer chips; 44 for every chip; a 44pt hit area | no | `Chip.face` |
| The under rule is 2pt, one named value, as no token holds a rule's width | a new token | no | `AxisGroup.ruleWidth` |
| Five gallery pages from one bench file, each one screen tall; the Arabic-only options have their own page | one page, cut off in the screenshot | the shot script's page names | `AnswerBench`, the wiring |
| Rendered sizes are compared within 0.01pt; the `line` rule is found at tolerance 1, because a strong border's soft edge comes within 6 levels of `line`. A ticked box and a faint note are found by the difference in area from the same view without them, because Paper's `select` is the Arabic's ink and a chip's soft edges come near `inkFaint` | exact `==`, which fails on thirds of a point; `contains`, which finds stray pixels | no | the tests |

## Proof

*Fix round, 2026-11-05. The first round's numbers were 217 tests in 32 suites; these replace them.*

- **App tests** (`ios/tools/agent-app-test.sh`), on the code as committed: **226 tests in 33 suites passed**,
  `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3a/r3/run-final.log`). 67 tests in 13 suites are new since the base (159
  in 20). The one Swift warning in that build is in `Features/Tables/ChartPickersSection.swift`, which this unit does
  not touch. Two warnings the fix round's first build showed (a main-actor pure function called from a non-view type,
  in `AnswerCrossFadeTests` and `ChipRole`) are gone: both functions are `nonisolated`.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue) (`$TMPDIR/sprint-d3a/r3/sarfcore.log`, `sarfquiz.log`). `git diff 2742c56..HEAD -- ios/Packages
  web-prototype` is empty.
- `ios/tools/unit-files.sh`: 33 files in the unit's own commits (16 components, of which only `Chip.swift` already
  existed; 2 gallery files; 15 test files) plus the card, and `DesignSystemGallery.swift` alone in the two
  `wiring: d3a` commits.
- **The checker's five uncaught breaks, re-made:** 6 (numeral strike), 9 (box never ticked), 10 (option mark), 14
  (row note) and 20 (`missed` without `· `), all at once in a scratch tree. Each failed its new test, 8 issues in
  all; then the three files were checked out again (`$TMPDIR/sprint-d3a/r3/breaks.txt`, `breaks.log`).
- **Tables unchanged:** the `tables-components` bench at the base and now, compared pixel by pixel below the status
  bar: **0 pixels differ** (`shots/tables-before-light.png`, `shots/r3/tables-after-light.png`). The parse card page
  is also unchanged from the first round (0 pixels, light and dark).
- **Screenshots**, looked at against `AnswerOption.html`, `Chip.html`, `ParseAxes.html`, `ChartScope.html`, `.sq-input`
  in `bundle.css` and screenshots 02, 07 and 08. All are in `$TMPDIR/sprint-d3a/shots/r3/`, which is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3a/shots/r3/`:
  - `answer-options-light.png`, `-dark.png`: a `one` option before a tap, the box (empty, ticked), correct, missed
    (`· missed`), wrong (struck), rest. They match the preview's states and screenshot 07.
  - `answer-options-arabic-light.png`, `-dark.png`: "they two (m) did not teach" before a tap (لَمْ and لَنْ in
    ink), picked right (✓, the other at rest), picked wrong (✕) with لَمْ يُعَلِّمَا missed (`missed` alone, dashed);
    every graded particle red. I measured the ✓ on the Arabic-only option against the English one: the same 46×44
    pixels.
  - `answer-chips-light.png`, `-dark.png`: answer chips in every state, the ChartScope groups, then a graded row that
    is right (Voice ✓) and one with a miss (✕). These match `ParseAxes.html`'s figures.
  - `parse-axes-light.png`, `-dark.png`: the five rows with Form I, present, marfūʿ and she picked. They match
    screenshot 02.
  - `typed-answer-light.png`, `-dark.png`: empty with a faint `…`, typed, focused (focus ring), right, wrong, with
    QuizFlow's تَدْرُسُ / تَدْرُسَ. They match screenshot 08.

**Not checked:**
- Taps, focus and typing in the running app. The gallery's pages are static.
- That a screen setting `isFocused` to true raises the keyboard, and when; and that Return on a blank field keeps it
  up. Nothing in this unit sets the focus, and SwiftUI may drop it on Return.
- **Turning autocorrection off, and the field's direction** (the checker's breaks 16 and 17). Neither shows in an
  offscreen drawing: `ImageRenderer` does not draw a `TextField`, and a still screenshot of an empty or set field
  looks the same either way. That autocorrection off also turns spell checking off on a device is likewise untested.
- The placeholder in a drawn test, for the same reason; it is seen on the screenshot only.
- The 120ms fade, by eye.
- VoiceOver, and whether `.isToggle` reads as a toggle.
- The `#Preview`s in Xcode's canvas.
- The largest Dynamic Type, beyond the previews written for it. No screenshot was taken at that size.

## Checker found

*First pass, 2026-11-05. Status before the first break: clean (`git status --short` empty). After the last break and
the final run: clean again.*

**Gates, re-run.**

- **App tests:** 217 tests in 32 suites passed, before the breaks and again after them
  (`$TMPDIR/sprint-d3a-check/tests/baseline.log`, `final.log`). The card's 58 new tests in 12 suites add up.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). `git diff 2742c56..HEAD -- ios/Packages web-prototype` is empty.
- **`unit-files.sh`:** 29 code and test files plus the card in the unit's own commits, and `DesignSystemGallery.swift`
  alone in `wiring: d3a`. That is the brief's list (`Chip.swift`, new files in `Components/`, `Gallery/`,
  `AwzanTests/`). The one gap is four gallery lines, not one (*Needs the owner* 2).
- **Screenshots:** I took all eight again from the committed code (`$TMPDIR/sprint-d3a-check/shots/`). Each one
  matches the writer's `r2` shot exactly below the status bar (0 pixels differ). The Tables bench, shot again, also
  matches the writer's base shot with 0 pixels different. I did not build the base myself.
- **By eye**, against `AnswerOption.html`, `Chip.html`, `ParseAxes.html`, `ChartScope.html` and `.sq-input`: the slot
  order (box, mark, English, Arabic on an option; box, numeral, English, Arabic, `· missed`, mark on a chip), the
  fills, borders, dashes, strike, the under rule at 8 + 2 + 12, the hint inside the Voice group, the focus ring, and
  Night all match. One thing looks odd: a struck numeral on a wrong Form chip (`III`) reads like a hash mark
  (`shots/zoom-wrong-chip.png`). The design strikes the numeral too, so this is how the design looks, not a mistake.
- **Name clash** (*Needs the owner* 1): confirmed. SarfQuiz has public `AnswerOption` (`Models/AnswerOption.swift:14`)
  and `AxisRow` (`Models/AxisRow.swift:15`). I did not rerun the `swiftc` experiment.

**Gate 2: 23 breaks, one at a time, each put back. 16 were caught and 7 were not.**

| # | break | caught by |
|---|---|---|
| 1 | `AnswerPicking.showsTickBox`: a `many` set always shows its box | `AnswerPickingTests.aManySetShowsItsTickBoxUntilGraded`, `ChipRoleTests.onlyAManyRowBeforeGradingShowsATickBox`, `ChipTests.aGradedChipDrawsNoTickBox`, `AnswerOptionButtonTests.aManyOptionIsWiderByItsTickBoxUntilGraded` |
| 2 | `accessibilityTraits`: the toggle and button traits swapped | `AnswerPickingTests` (2), `ChipRoleTests.anAnswerChipIsWhatItsPickingSays` |
| 3 | `TickBox.fill`: ticked option and ticked chip swapped | `TickBoxTests` (2) |
| 4 | `ChipRole.fill`: a disabled chip filled with `select` | `ChipRoleTests.aChipTheSetLacksIsFaintAndDashed`, `aChosenChipThatIsDisabledIsNotFilled` |
| 5 | `ChipRole.isButton`: a graded answer is a button | `ChipRoleTests.aGradedAnswerIsNotAButton` |
| 6 | `Chip`: a wrong pick's **numeral** is no longer struck | **nothing: a missing test** |
| 7 | `Chip`: a wrong pick's English is no longer struck | `ChipTests.aWrongPicksEnglishIsStruckThrough` |
| 8 | `signClusters`: the graded guard dropped | `AnswerOptionButtonTests.nothingIsRedBeforeGrading`, `aGradedParticleIsDrawnInSign` |
| 9 | `AnswerOptionButton`: the tick box is never ticked | **nothing: a missing test** |
| 10 | `AnswerOptionButton`: the ✓/✕ mark is not drawn | **nothing: a missing test** |
| 11 | `verdictText`: always `· word` | `AnswerOptionButtonTests.theWordFollowsTheEnglishOrStandsAlone` |
| 12 | `AxisGroup`: the under indent is 12, not 14 | `AxisGroupTests.anUnderGroupSitsTwentyTwoPointsIn`, `ParseAxesTests.anUnderRowSitsBehindItsRule` |
| 13 | `ParseAxes`: every row drawn as `.one` | `ParseAxesTests.aManyRowDrawsATickBoxOnEveryChip` |
| 14 | `ParseAxes`: the row's note is dropped | **nothing: a missing test** |
| 15 | `TypedAnswerLook.current`: focus wins over the verdict | `TypedAnswerLookTests.onceCheckedTheVerdictDecidesTheLook` |
| 16 | `TypedAnswerField`: `.autocorrectionDisabled()` removed | **nothing** (hard to test headless; say so) |
| 17 | `TypedAnswerBox`: right to left becomes left to right | **nothing** (hard to test headless; say so) |
| 18 | `AnswerCrossFade.animation`: reduced motion ignored | `AnswerCrossFadeTests.reducedMotionDropsTheFade` |
| 19 | a stored name: the page id `parse-axes` renamed `parse-card` | `AnswerBenchTests.eachPageIsShownAloneByItsName` |
| 20 | `Chip`: `· missed` printed as `missed` | **nothing: a missing test** |
| 21 | `ParseChip.state`: picked inverted | `ParseChipTests.aChipIsPickedOrUntouchedBeforeCheck` |
| 22 | `AxisStack`: 12pt apart, not 16 | `ParseAxesTests.rowsStackSixteenPointsApart` |
| 23 | `ChipRole.isTicked`: an untouched answer ticked | `ChipRoleTests.onlyAPickedAnswerIsTicked` |

Every break compiled (`$TMPDIR/sprint-d3a-check/breaks/<n>.log`, `results.txt`).

**Findings.** All open.

1. **Missing tests for things the spec requires (medium; breaks 6, 9, 10, 14, 20).** The option's ✓/✕ is what keeps a
   graded option from being colour only (*"Colour is never the only signal"*, `02-quiz.md`). Nothing fails without
   it. The option's ticked box is worked out inline (`state == .picked`), not by a pure function like
   `ChipRole.isTicked`. A wrong Form chip's struck numeral, a `many` row's `select all that apply` (which ParseAxes only
   passes through), and the chip's `· ` are untested too. Possible tests, all headless:
   - the ticked fact as a pure function, tested like `ChipRole.isTicked`;
   - `longestRun(of: Midad.ink)` on a wrong `III` chip;
   - `contains(Midad.inkFaint)` on a ParseAxes row with a note and without one;
   - a rendered check that a `correct` or `wrong` option draws its mark.
   Breaks 16 and 17 belong under *Not checked*: the card names spell checking, but not the field's direction.

   Writer: fixed. Each of the five has a drawn test (`64aadf5`); the ticked fact is `TickBox.isTicked(for:)`, which
   the chip shares (`091561d`). Breaks 16 and 17 are under *Not checked*.
2. **Choices on the card with no `CHOICE:` comment in the code (medium, item 22).** These rows have none where they
   apply:
   - a graded answer drawn without a button (`ChipRole.isButton`, `AnswerOptionButton.body`, which have plain
     comments);
   - `AnswerPicking` as the design system's own type;
   - `.isToggle` for `many`;
   - `governingParticle` with no default;
   - the particle red in every graded state (`signClusters`);
   - `AxisLevel` rather than a Bool;
   - `AxisStack` as its own view;
   - the field owning its focus;
   - `TypedAnswerBox` being public;
   - no placeholder;
   - `label` for an option's English;
   - only answers cross-fading.

   Writer: fixed in `5b1ac3c`; every row of *Choices to veto* has its `CHOICE:` where it applies.
3. **The typed field's focus can't do what the JS does (medium; JS port, card consistency).** `renderInput` in
   `quiz.js` focuses the field as soon as it is shown (`box.focus()`) and sets the placeholder `…`. In Swift,
   `TypedAnswerField` keeps its `@FocusState` private, so the quiz screen cannot focus it without changing the
   component. Yet *Leaves for later* hands "whether the typed field takes focus on its own" to the quiz screen. The
   choice row ("the screen cannot raise the keyboard itself", *built on: no*) takes that away, and one of the two
   should change. The placeholder row's reason ("no preview sets one") leaves out that the JS sets `…`.

   Writer: fixed in `299a9b8`. The screen owns the focus (`isFocused`), and the field takes a required placeholder,
   `…` on the bench.
4. **Return on an empty field calls `onSubmit` (low; spec, JS).** The spec disables **Check** until the field is
   non-empty. The JS submits on Enter only when `box.value.trim()` is non-empty. The field's doc says "Return calls
   `onSubmit`, as Check does". Either guard it in the field, or add a line to *Leaves for later* saying the quiz
   model must ignore an empty submit.

   Writer: fixed in `299a9b8`; Return calls `onSubmit` only when `TypedAnswerField.canCheck(text)`, which Check can use.
5. **Answer chips are 40pt tall (low; spec).** `02-quiz.md` and `reference/platform.md` say controls are at least
   44pt. The chip keeps the CSS's 40px, and `ChipTests` pins 40. That was fine for Tables. As a quiz answer control
   it breaks the quiz's accessibility line. The card does not mention it. The owner needs to choose: 40 (the design),
   44 (the spec), or a 44pt hit area around a 40pt chip.

   Writer: left at 40 and put to the owner (*Needs the owner* 7), with a `CHOICE:` at the chip's height.
6. **Some states never appear on the bench (low; the brief says the bench shows every state).** These are only in
   `#Preview`s, which the card says were not opened:
   - the Arabic-only `missed` and `wrong` options;
   - a `one` option with English before grading;
   - an axis group with ✓.
   So the gallery check in Paper and Night never shows the `missed`-alone look that *Choices to veto* asks the owner
   to judge (`verdictText`).

   Writer: fixed in `a3f1e60` and the second `wiring: d3a`: an `answer-options-arabic` page with `missed` and
   `wrong`, a `one` option before a tap, and a Voice ✓ row.
7. **Doc comments without `Used by:` (low, item 19).** `TypedAnswerLook.current(isFocused:isRight:)`,
   `AnswerCrossFade.animation(for:reduceMotion:)`, `ParseChip.state`, and `TypedAnswerLook`'s
   `isChecked`/`fill`/`borderColor`/`shadow`. `TickBox`'s look functions share one MARK line instead.

   Writer: fixed in `091561d` and `5b1ac3c`, and `ChipRole`'s members too.
8. **Small things (low).**
   - `ParseAxes`' FUTURE FIX says "waits for the owner", which is context a reader doesn't have (item 20).
   - `AxisGroup` indents with a literal `14` (`space3` plus the rule) and draws a 2pt rule. Neither is a token.
   - The bench's correct meaning option is لَمْ تَضْرِبَا, from another verb, under "they two (m) did not teach".
     The doc says "the words are the design previews'", but the preview's correct answer is لَمْ يُعَلِّمَا.
   - Item 14: one commit, `ead7849`, both moves `Chip`'s look into `ChipRole` and adds the answer role. A refactor
     commit first, then the new role, would read more easily. The Tables bench being pixel-identical shows the
     refactor changed nothing.

   Writer: the FUTURE FIX is reworded, the indent is `ruleWidth + Midad.space3` with a `CHOICE:` for the 2pt, and the
   meaning set's right answer is لَمْ يُعَلِّمَا throughout (`5b1ac3c`, `a3f1e60`).

   Writer: `ead7849` stays as it is, since history is not rewritten; the Tables bench's 0-pixel difference is the
   proof that its refactor half changed nothing.

**Checklist items checked:** 1–4, 7, 8, 10–14, 16–24, 25 (gate 2), 26–28, 30, 31. Items 5, 6, 9 and 15 do not
apply: this unit has no domain, engine or plan code. For item 29, I ran the tests through `agent-app-test.sh` myself.
The card matches the diff: the file table, the wiring diff, and the test and suite counts.

## Wiring

Two `wiring: d3a` commits (`2912d1d`, then `ea9b2d9` for the fifth page). Together, from the base:

```diff
@@ -13,6 +13,11 @@ struct DesignSystemGallery: View {
         // CHOICE: the Tables bench's id is `tables-components`, after what it holds.
         GalleryBench(id: "tables-components", title: "Components · what Tables needs") { TablesComponentsBench() },
         GalleryBench(id: "shared-pieces", title: "Shared components") { SharedPiecesBench() },
+        GalleryBench(id: "answer-options", title: "Answer options") { AnswerBench.options },
+        GalleryBench(id: "answer-options-arabic", title: "Answer options · Arabic only") { AnswerBench.arabicOptions },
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
  `AnswerState.graded(isPicked:isRight:)` to each option. For Write the word it holds the field's `@FocusState` and
  sets it as the question shows (the web quiz focuses the field at once), passes the placeholder `…`, and keeps Check
  disabled until `TypedAnswerField.canCheck(text)`. It also owns the Arabic keyboard gate.
- **An answer chip's height** waits for the owner (*Needs the owner* 7): 40, 44 for answer chips, or a hit area.
- `FUTURE FIX, Arabic line height` (`AnswerOptionButton`): an option is 65pt, not 60. The fix is in `TypeStyle`.
- `FUTURE FIX, spelled Arabic for VoiceOver` (`AnswerOptionButton`): the spec wants an Arabic answer readable letter by
  letter.
