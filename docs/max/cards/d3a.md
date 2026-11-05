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
about a look is a small pure function with a test, and the tests read each view's pixels for what it draws from
those functions, except where *Not checked* says they can't.

## Picture

```
AnswerState (d3-0) ─ fill(on:) borderColor borderStyle mark word strikesEnglish englishInk(on:) arabicInk(on:) shadow(on:)
   + AnswerState+VerdictText: verdictText(followsLabel:)   "· missed" after a label, "missed" alone
     │                                 │
     │ on: .chip                       │ on: .option
     ▼                                 ▼
ChipRole                          AnswerOptionButton(english:arabic:governingParticle:state:picking:action:)
  .choosing(isSelected:isEnabled:)    a Button only if isButton(in: state)
                                     ├ TickBox(isTicked: TickBox.isTicked(for: state), surface: .option)
                                     │                                     if picking.showsTickBox(in: state)
  .answering(state, picking:)        ├ VerdictMark.image  ·  verdictText(english:state:)
     │ fill · inks · border ·        └ SignText(arabicLine(word:governingParticle:),
     │ showsTickBox · isTicked ·                marking: signClusters(governingParticle:state:), .arabicTitle)
     │ mark · verdictText · strike ·            takes the row, on the right, if arabicStandsAlone(english:state:)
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
| `Components/AnswerOptionButton.swift` | the option; its decisions `isButton(in:)`, `verdictText(english:state:)`, `arabicStandsAlone(english:state:)`; what it prints, `arabicLine`, `signClusters` | the bench; next the quiz's choice questions |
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
| `AwzanTests/RenderedViewArea.swift` | `RenderedView.area(of:)`: how much of a view is one colour, to find a ticked box, a faint note or a ✕ | `AnswerOptionButtonTests`, `ParseAxesTests`, `AxisGroupTests` |
| `AwzanTests/RenderedViewSpan.swift` | `RenderedView.span(of:)`: from the leftmost to the rightmost point a colour is drawn, to find where a rule or a word sits | `AxisGroupTests`, `AnswerOptionButtonTests` |

Paths are under `ios/Awzan/DesignSystem/` unless they start with `AwzanTests`.

## Read these first

- `ChipRole`: the whole chip look in one place. The choosing cases are what Tables drew before, and
  `ChipRoleTests` pins them. The answering cases read `AnswerState` on `.chip`. `isButton` is why a graded chip is not
  a disabled button.
- `AnswerOptionButton`'s static functions: `signClusters(governingParticle:state:)`, the particle's clusters and only
  once graded; and `isButton(in:)`, `verdictText(english:state:)` and `arabicStandsAlone(english:state:)`, the three
  decisions the body and face only read.
- `AnswerPicking.showsTickBox(in:)` and `TickBox.isTicked(for:)`: the box is a fact of the set and the state, never
  of how many answers are right; the chip and the option ask the same two functions.
- `AxisGroup.body`: the `.under` indent (8 + 2 + 12) that ChartScope and the parse card share.
- `TypedAnswerField.init` and `TypedAnswerLook.current(isFocused:isRight:)`: the screen owns the focus, grading wins
  over it, and Return checks only what `canCheck` allows.

## For this kind of unit

| component | init | every state it draws |
|---|---|---|
| `Chip`, choosing *(unchanged)* | `Chip(_ label: ChipLabel, isSelected: Bool, isEnabled: Bool = true, action:)` | selected (`select`, `onSelect` text) · unselected (raised, `ink`, Arabic `inkMuted`) · disabled (raised, `inkFaint`, dashed 4/3, dimmed by the disabled button). A **disabled chosen** chip is raised and faint like any disabled one, not filled, but keeps its `select` border, dashed. |
| `Chip`, answering | `Chip(_ label: ChipLabel, answer: AnswerState, picking: AnswerPicking, action:)` | `untouched` · `picked` (`select` fill) · on `many` both with an 18pt tick box: empty, or ticked (`onSelect` box, `select` tick) · `correct` ✓ · `missed` dashed, `· missed` ✓ · `wrong` ✕, numeral and English struck · `rest` clear, faint. Graded: no box, no button. All 40pt high (*Needs the owner* 7). |
| `TickBox` | `TickBox(isTicked: Bool, surface: AnswerSurface)` | empty · ticked; 22pt on `.option` (ticked `select`, `onSelect` tick), 18pt on `.chip` (ticked `onSelect`, `select` tick) |
| `AnswerOptionButton` | `AnswerOptionButton(english: String?, arabic: String, governingParticle: String?, state: AnswerState, picking: AnswerPicking, action:)` | English + Arabic, or Arabic alone on the right · `one`: no box · `many`: 22pt box, empty or ticked · `untouched` lifted · `picked` `selectSoft` · `correct` ✓ · `missed` dashed ✓ `· missed` (alone, `missed`, when Arabic-only) · `wrong` ✕, English struck · `rest` Arabic muted · particle `ink` before grading, `sign` in every graded state · lifted (`raised` shadow) and a button until graded |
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
| A graded chip or option is drawn without a button. A disabled plain button dims its label: on the Tables bench, form IX's numeral draws at `#cac4ba`, not `ink-faint` `#9a9084` | `.disabled(true)`, and lose the verdict colours | no | `ChipRole.isButton`, `AnswerOptionButton.isButton(in:)` |
| The verdict word is printed by one function, `AnswerState.verdictText(followsLabel:)`, in its own extension file, which the chip and the option both call | each view writes its own `· ` | no | `AnswerState+VerdictText.swift` |
| Which answer is ticked is one function, `TickBox.isTicked(for:)` | the chip and the option each compare with `.picked` | no | `TickBox.swift` |
| The design system has its own `AnswerPicking` (`one`, `many`); the screen maps SarfQuiz's `SelectionRule` onto it | take a `showsTickBox: Bool` | the parse card, the options | `AnswerPicking.swift` |
| A `many` answer is a toggle to VoiceOver (`.isToggle`), a `one` answer a button, selected while picked; a graded one neither | the button-and-selected traits Tables' chips have | no | `AnswerPicking.accessibilityTraits(in:)` |
| Every missed option prints its word, on a `one` set too, and an Arabic-only option prints `missed` alone in the English slot | the design's previews: the word only after English, only on a `many` set | no | `AnswerOptionButton.verdictText(english:state:)` |
| `governingParticle` has no default; a caller says `nil` | default `nil`, so a meaning option could silently lose its particle | no | `AnswerOptionButton.init` |
| The particle is red in every graded state, from `state.isGraded` | only on the right option | no | `signClusters` |
| A disabled chosen chip is raised, faint and dashed, not filled, and keeps its `select` border: the design's `:disabled` sets the fill, ink and dash and leaves the border colour | keep the `select` fill, which hides its faint label | Practice's iʿrāb group will | `ChipRole.fill`, `ChipRole.borderColor` |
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
| Rendered sizes are compared within 0.01pt; the `line` rule is found at tolerance 1, because a strong border's soft edge comes within 6 levels of `line`. A ticked box, a faint note and a row's ✕ are found by the difference in area from the same view without them, because Paper's `select` is the Arabic's ink and a chip's soft text edges come near `inkFaint` and `wrong`. A shadow or a focus ring is found by one pixel's alpha just outside the view, and a disabled chip's dimming by its numeral never drawing at full `inkFaint` | exact `==`, which fails on thirds of a point; `contains`, which finds stray pixels; screenshots only | no | the tests |

## Proof

*Fourth round, 2026-11-05, after the checker's third pass. The fix round's numbers were 226 tests in 33 suites; these
replace them.*

- **App tests** (`ios/tools/agent-app-test.sh`), on the code as committed: **239 tests in 33 suites passed**,
  `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3a/r4/run-final.log`). 80 tests in 13 suites are new since the base (159
  in 20). This round's builds show no Swift warning. They were incremental, so only the files this round changed
  were compiled again.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue) (`$TMPDIR/sprint-d3a/r4/sarfcore.log`, `sarfquiz.log`). `git diff 2742c56..HEAD -- ios/Packages
  web-prototype` is empty.
- `ios/tools/unit-files.sh`: 34 files in the unit's own commits (16 components, of which only `Chip.swift` already
  existed; 2 gallery files; 16 test files) plus the card, and `DesignSystemGallery.swift` alone in the two
  `wiring: d3a` commits.
- **The checker's uncaught breaks, made again** (`$TMPDIR/sprint-d3a/r4/breaks.py`, `breaks.txt`, `batch-1.log`,
  `batch-2.log`). Each batch was applied at once, run, then checked out again. After both, `git status` was clean and
  a last run passed 239.
  - **Batch 1, eleven breaks, eleven tests failed, one for each break and no others:**

    | break | caught by |
    |---|---|
    | A: the option's fill read `on: .chip` | `AnswerOptionButtonTests.anOptionTakesTheOptionsFill` |
    | C: the option casts no shadow | `AnswerOptionButtonTests.anOptionLiftsOffThePageUntilGraded` |
    | S: the lone Arabic's frame never takes the row | `AnswerOptionButtonTests.anArabicOnlyOptionsWordSitsOnTheRight` |
    | 11b: the face prints the word as if after a label | `AnswerOptionButtonTests.aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish` |
    | D: the group passes no mark to its label | `AxisGroupTests.aGradedGroupDrawsItsMark` |
    | E: the rule drawn at the stack's edge, the indent still 22pt | `AxisGroupTests.theUnderRuleSitsEightPointsIn` |
    | F: the typed box casts no shadow, so no focus ring | `TypedAnswerFieldTests.onlyTheFocusedBoxDrawsTheFocusRing` |
    | G: a checked field draws `Text("")` | `TypedAnswerFieldTests.aCheckedFieldShowsTheWord` |
    | H: `.disabled(!role.isEnabled)` removed | `ChipTests.aChipTheSetLacksIsDimmed` |
    | I: `· missed` loses the mark's colour | `ChipTests.aMissedChipsWordIsInItsMarksColour` |
    | finding 12 undone: a disabled chosen chip's border `lineStrong` | `ChipRoleTests.aChosenChipThatIsDisabledKeepsOnlyItsBorder` |

  - **Batch 2, the option's three functions broken:** `isButton(in:)` always true (K),
    `arabicStandsAlone(english:state:)` ignoring the word (S), `verdictText(english:state:)` always after a label
    (11b). Each failed its own test (`onlyAnUngradedOptionIsAButton`, `theArabicStandsAloneOnlyWithNothingBeforeIt`,
    `aMissedOptionPrintsItsWordAfterItsEnglishOrAlone`). The last two also failed the drawn
    `aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish`.
  - The checker's K, made in the body (`if true` for `isButton(in:)`), is not caught. It is under *Not checked*, with
    break 25.
- **Tables unchanged:** the `tables-components` bench at the base and now, compared pixel by pixel below the status
  bar: **0 pixels differ** (`shots/tables-before-light.png`, `shots/r4/tables-after-light.png`).
- **Screenshots**, all ten answer pages again, in `$TMPDIR/sprint-d3a/shots/r4/`, which is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3a/shots/r4/`. Below the status bar, nine have 0 pixels
  different from the fix round's `r3` shots. The tenth, `answer-chips`, changed as finding 12 meant it to: in the
  greyed Iʿrāb and Voice groups, the kept marfūʿ and maʿrūf now draw their dashed border in `select`, dimmed with the
  chip, so it is darker than the others' in Paper and Night (`zoom/greyed-light.png`, `greyed-dark.png`). I looked at
  them against `AnswerOption.html`, `Chip.html`, `ParseAxes.html`, `ChartScope.html`, `.sq-input` in `bundle.css`,
  and screenshots 02, 07 and 08:
  - `answer-options-light.png`, `-dark.png`: a `one` option before a tap, the box (empty, ticked), correct, missed
    (`· missed`), wrong (struck), rest. They match the preview's states and screenshot 07.
  - `answer-options-arabic-light.png`, `-dark.png`: "they two (m) did not teach" before a tap (لَمْ and لَنْ in
    ink), picked right (✓, the other at rest), picked wrong (✕) with لَمْ يُعَلِّمَا missed (`missed` alone, dashed);
    every graded particle red.
  - `answer-chips-light.png`, `-dark.png`: answer chips in every state, the ChartScope groups with their kept value,
    then a graded row that is right (Voice ✓) and one with a miss (✕). These match `ParseAxes.html`'s figures.
  - `parse-axes-light.png`, `-dark.png`: the five rows with Form I, present, marfūʿ and she picked. They match
    screenshot 02.
  - `typed-answer-light.png`, `-dark.png`: empty with a faint `…`, typed, focused (focus ring), right, wrong, with
    QuizFlow's تَدْرُسُ / تَدْرُسَ. They match screenshot 08.

**Not checked:**
- Taps, focus and typing in the running app. The gallery's pages are static.
- **That a graded option or chip, or a chip the set lacks, takes no taps** (the checker's break K, and the tap half of
  H). A tap can't be made headless. The decisions are tested (`AnswerOptionButton.isButton(in:)`,
  `ChipRole.isButton`, `ChipRole.isEnabled`), and a disabled chip's dimming is tested on its pixels, but a body that
  wrote `if true` in place of `isButton(in:)` would still pass.
- **The `canCheck` guard at Return** (the checker's break 25): Return needs a running field. `canCheck` itself is
  tested.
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

*Written by the checker. First pass on the card as `da25c1b` left it, committed as `1cf563a`. Second pass on `7ef7fd3`,
after the writer's fixes. Third pass on `495eb91`, which changes no code since `7ef7fd3`: every gate re-run and 17 new
breaks (see *Third pass* below), committed as `16aa292`. Fourth and final pass on `f93be38`, after the writer's second
fix round (see *Fourth pass* below). Each time `git status --short` was empty before the first break and after the
last.*

**Verdict: ready to merge.** Every finding is fixed or answered. Every gate passes. Of the 18 breaks in the fourth
pass, 16 fail a test. The other two need a tap or a running field, and *Not checked* names both. What still waits is
the owner's: *Needs the owner* 1 (the two names) and 7 (an answer chip's height), and the graded parse card.

### Final state of each finding

| # | finding | final | what I checked |
|---|---|---|---|
| 1 | Missing tests: the option's ✓/✕, its ticked box, a wrong chip's struck numeral, a row's note, the chip's `· ` (medium) | **fixed** | Each break re-made on the new code, and each one now fails a test (6, 9, 10, 14, 20a, 20b below). The ticked fact is `TickBox.isTicked(for:)`, shared by the chip and the option. Breaks 16 and 17 are under *Not checked*, both named. |
| 2 | Twelve rows of *Choices to veto* with no `CHOICE:` in the code (medium) | **fixed** | Every row I listed has its `CHOICE:` where it applies. Rows added in the fix round don't all have one: new finding 9. |
| 3 | The field kept its focus private, though the JS focuses it at once and shows `…` (medium) | **fixed** | The screen passes `isFocused: FocusState<Bool>.Binding`. The placeholder is required, and the bench passes `…`, as `renderInput` does. The choice row and *Leaves for later* now agree. |
| 4 | Return on a blank field called `onSubmit` (low) | **fixed** | Return calls it only when `TypedAnswerField.canCheck(text)`, the JS's `box.value.trim()`. `canCheck` is tested (break 24). The `if` at Return is not (break 25, new finding 10). |
| 5 | Answer chips are 40pt, under the quiz's 44pt (low) | **answered** | Put to the owner as *Needs the owner* 7, with a `CHOICE:` at the chip's height. Nothing to fix until he picks. |
| 6 | States missing from the bench (low) | **fixed** | My shots show them. The `answer-options-arabic` page has the Arabic-only `missed` (the word alone) and `wrong`. The options page has a `one` option before a tap. The chips page has a Voice ✓ row. |
| 7 | Doc comments without `Used by:` (low) | **fixed** | `TypedAnswerLook`'s members, `AnswerCrossFade.animation`, `ParseChip.state`, each `TickBox` look function and `ChipRole`'s members all have one. |
| 8 | Small things (low) | **fixed**, one part **answered** | The FUTURE FIX no longer says who it waits for. The indent is `ruleWidth + Midad.space3`, with a `CHOICE:` for the 2pt rule. The meaning set's right answer is لَمْ يُعَلِّمَا throughout. `ead7849` keeps the refactor and the new role in one commit, because history is not rewritten. Tables' 0-pixel difference shows the refactor changed nothing. |
| 9 | *New.* Five rows added to *Choices to veto* in the fix round have no `CHOICE:` where they apply (low, item 22) | **fixed** (fourth pass) | Third pass: still open. Fourth pass: all five now have a `CHOICE:` where they apply: `AnswerState.verdictText(followsLabel:)`, `TickBox.isTicked(for:)`, `TypedAnswerSample`, above `TypedAnswerField.init` (the placeholder is required), and `TypedAnswerField.canCheck` (public). The card's claim that every row has one now holds. |
| 10 | *New.* Two breaks pass every test (gate 2) | **11b fixed, 25 answered** (fourth pass) | **11b** (medium): the option always passed `followsLabel: true`, so an Arabic-only missed option printed `· missed` with nothing before the dot. It is now the tested function `AnswerOptionButton.verdictText(english:state:)`. Broken in that function, it fails `aMissedOptionPrintsItsWordAfterItsEnglishOrAlone` and the drawn `aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish`. Broken in the face instead (asking as if there were English), it fails the drawn test. **25** (low): the `canCheck` guard at Return dropped. *Not checked* now names it, because Return needs a running field. `canCheck` itself is tested (break 24). I made it again: it still passes, as expected. |
| 11 | *Third pass.* Ten more breaks pass every test (gate 2, item 25) (medium) | **fixed**; K in the body **answered** (fourth pass) | I made all ten again on the new code, one at a time, and each now fails a test (*Fourth pass* below). K, S and 11b are now `isButton(in:)`, `arabicStandsAlone(english:state:)` and `verdictText(english:state:)`, beside `arabicLine` and `signClusters`, each with its own test. The body and face only read them. Breaking S or 11b in the face is also caught, by the drawn tests. K in the body (`if true` for `isButton(in:)`) still passes. A tap, and whether a `Button` wraps the face, can't be seen headless. *Not checked* names it, just as it names 25, 16 and 17. H is caught by its dimming (`ChipTests.aChipTheSetLacksIsDimmed`). *Not checked* names H's tap half. The card's sentence now says that tests read the pixels except where *Not checked* says they can't, which matches. |
| 12 | *Third pass.* A disabled chosen chip looks like an unchosen one (low) | **fixed** (fourth pass) | `ChipRole.borderColor` keeps `select` for a chosen chip, enabled or not. That is `bundle.css` lines 71–73: `:disabled` comes after `[aria-pressed="true"]` at the same specificity, and sets the background, the dash and the colour, but not `border-color`. `ChipRoleTests.aChosenChipThatIsDisabledKeepsOnlyItsBorder` catches the fix undone (break 12). On my `answer-chips` shots, the kept marfūʿ and maʿrūf have a stronger dashed border than the others: darker in Paper, lighter in Night (*Proof* says darker in both). That is the only change from the writer's `r3` shot. Two notes, not findings. First, the border is dimmed with the chip, as every disabled chip is, so it is quieter than the CSS's full `select`. The ChartScope unit can judge that when it decides Q-06. Second, the `CHOICE:` at `ChipRole.fill` says the disabled chip "takes its chosen one's fill and ink". That can read as if it copied them, but it means the disabled look replaces them. |
| 13 | *Third pass.* Four doc comments without `Used by:` (low, item 19) | **fixed** (fourth pass) | `answerChipSamples`, `optionSamples`, `groupSamples` and `typedSamples` each say `Used by:` their three previews. I counted three `#Preview`s that call each one. |

### Gates, re-run on `7ef7fd3`

- **App tests:** 226 tests in 33 suites passed, before the breaks and again after them
  (`$TMPDIR/sprint-d3a-check/r2/baseline.log`, `final.log`). That matches the card.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). `git diff 2742c56..HEAD -- ios/Packages web-prototype` is empty.
- **`unit-files.sh`:** 33 code and test files plus the card in the unit's own commits, and `DesignSystemGallery.swift`
  alone in the two `wiring: d3a` commits. That matches the card's file table and the brief's folders. Two small
  departures from the brief, for the merge: there are two `wiring:` commits, not one, and `6b1d583` (a test) comes
  after the second. The brief puts the wiring after the code and tests.
- **Screenshots:** I took all ten answer pages again from the committed code, in Paper and Night
  (`$TMPDIR/sprint-d3a-check/r2/shots/`). Each matches the writer's `r3` shot with 0 pixels different below the
  status bar. The Tables bench, shot again, matches both the writer's `r3` shot and his base shot with 0 pixels
  different. By eye, the new Arabic-only page, the `one` option before a tap and the Voice ✓ row look as the design
  draws them.
- **The JS:** `renderInput` in `quiz.js` focuses the box, sets `placeholder="…"`, and submits on Enter only when
  `box.value.trim()` is not empty. The field now does all three, with the focus held by the screen.

### Gate 2

**Second pass: 15 breaks, one at a time, each put back. 12 were caught and 3 were not.** The 7 the first pass did
not catch were made again on the new code. Break 20 was made two ways, in the role and in the view. Then 8 new breaks
went into code the fix round moved or added.

| # | break | caught by |
|---|---|---|
| 6 | `Chip`: a wrong pick's numeral is not struck | `ChipTests.aWrongPicksNumeralIsStruckThrough` |
| 9 | `AnswerOptionButton`: the box is never ticked | `AnswerOptionButtonTests.aPickedManyOptionTicksItsBox` |
| 10 | `AnswerOptionButton`: the ✓/✕ is not drawn | `AnswerOptionButtonTests.aGradedOptionDrawsItsMark` (4 issues: right and wrong, with English and without) |
| 14 | `ParseAxes`: the row's note is dropped | `ParseAxesTests.aRowsNoteFollowsItsLabel` |
| 20a | `ChipRole.verdictText`: `missed` without its `· ` | `ChipRoleTests.aMissedChipPrintsItsWordAfterADot`, `anAnswerChipTakesEachStatesChipLook`; `ChipTests.aMissedChipPrintsADotBeforeItsWord` |
| 20b | `Chip`: the drawn word drops its `· ` | `ChipTests.aMissedChipPrintsADotBeforeItsWord` |
| 16 | `TypedAnswerField`: `.autocorrectionDisabled()` removed | nothing. Can't be seen headless; under *Not checked* |
| 17 | `TypedAnswerBox`: right to left becomes left to right | nothing. Can't be seen headless; under *Not checked* |
| 11a | `verdictText(followsLabel:)`: always `· word` | `AnswerStateVerdictTextTests.theWordFollowsALabelOrStandsAlone` |
| 11b | `AnswerOptionButton`: always `followsLabel: true` | **nothing: a missing test** (finding 10) |
| 24 | `canCheck`: blank is not trimmed | `TypedAnswerFieldTests.onlyATypedWordCanBeChecked` |
| 25 | `TypedAnswerField`: Return submits without `canCheck` | **nothing** (finding 10) |
| 26 | `TickBox.isTicked`: a correct answer is ticked too | `TickBoxTests.onlyAPickedAnswerIsTicked`, `ChipRoleTests.onlyAPickedAnswerIsTicked` |
| 27 | a stored name: the page id `answer-options-arabic` renamed | `AnswerBenchTests.eachPageIsShownAloneByItsName` |
| 28 | `AxisGroup.ruleWidth`: 3, not 2 | `AxisGroupTests.anUnderGroupSitsTwentyTwoPointsIn`, `ParseAxesTests.anUnderRowSitsBehindItsRule` |

Every break compiled (`$TMPDIR/sprint-d3a-check/r2/breaks/<n>.log`, `results.txt`). From break 14 on, the runs pass
`-collect-test-diagnostics never` through `agent-app-test.sh`'s extra arguments. Before that, each failing run took
about 15 minutes more, while Xcode ran `simctl diagnose`.

**Across both passes:** of the first pass's 23 breaks, 21 now fail a test. The other two are 16 and 17, which are
under *Not checked*. Of the second pass's 8 new breaks, 6 fail a test. That leaves 11b, which can be tested, and 25.

**First pass, for the record:** 23 breaks, 16 caught (`$TMPDIR/sprint-d3a-check/breaks/results.txt`). Caught: the tick
box on a `many` set, the VoiceOver traits, the tick box fills, a disabled chip's fill, a graded chip as a button, a
wrong pick's English strike, the particle's graded guard, the verdict word, the under indent, a row's picking, the
field's look, reduced motion, the page id `parse-axes`, a parse chip's picked state, the stack's spacing, and the
ticked state.

**Checklist items checked:** 1–4, 7, 8, 10–14, 16–24, 25 (gate 2), 26–28, 30, 31. Items 5, 6, 9 and 15 do not apply,
because the unit has no domain, engine or plan code. For item 29, I ran the tests through `agent-app-test.sh` myself.
The card matches the diff: the file table, the wiring diff, the picture, and the test and suite counts. The one
exception is the claim in finding 9.

### Third pass, on `495eb91`

No code has changed since `7ef7fd3`. The two commits after it change only the card.

**Gates, re-run**

- **App tests:** 226 tests in 33 suites passed, before the breaks and again after them
  (`$TMPDIR/sprint-d3a-check/r3/baseline.log`, `final.log`). The 13 new test files hold 67 `@Test`s, and the base
  has 159. That matches the card.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). `ios/Packages` and `web-prototype` have no diff from the base.
- **`unit-files.sh`:** the same 33 files plus the card, and `DesignSystemGallery.swift` alone in the two `wiring:`
  commits. No view in the unit imports SarfCore or SarfQuiz, and none has a literal colour or a hand-drawn shadow.
  Every commit ends with the `Co-Authored-By` line.
- **Screenshots:** all ten answer pages in Paper and Night, and the Tables bench
  (`$TMPDIR/sprint-d3a-check/r3/shots/`). Below the status bar, each answer page has 0 pixels different from the
  writer's `r3` shot. The Tables bench has 0 pixels different from his `r3` shot and from his base shot. By eye,
  against `AnswerOption.html`, `ParseAxes.html`, `ChartScope.html` and `.sq-input`, they match the design. The one
  difference is finding 12.

**Gate 2: 17 breaks, one at a time, each put back. 6 were caught and 11 were not.** These breaks went where no earlier
pass had made one: what the option and the field draw from their own look, the axis group's mark and rule, and the
chip's view. 11b was made again.

| # | break | caught by |
|---|---|---|
| A | `AnswerOptionButton`: the fill read `on: .chip`, so a picked option fills `select` and a rest option is clear | **nothing** |
| B | `AnswerOptionButton`: the Arabic takes the English's muted ink | `AnswerOptionButtonTests.aWrongPicksEnglishIsStruckThrough` |
| C | `AnswerOptionButton`: no shadow before grading | **nothing** |
| D | `AxisGroup`: the row's ✓/✕ is not passed to `SectionLabel` | **nothing** |
| E | `AxisGroup`: the rule drawn at the stack's edge, with the 8pt after it, so the indent is still 22pt | **nothing** |
| F | `TypedAnswerBox`: no shadow, so the focused look has no focus ring | **nothing** |
| G | `TypedAnswerField`: a checked field draws an empty box, not the word | **nothing** |
| H | `Chip`: `.disabled(!role.isEnabled)` removed, so Tables' form IX takes taps and is not dimmed | **nothing** |
| I | `Chip`: `· missed` drawn in the English ink, not the mark's colour | **nothing** |
| K | `AnswerOptionButton`: a graded option is still a button, so it takes taps | **nothing** |
| M | a stored name: the page id `answer-chips` renamed in the wiring | `AnswerBenchTests.eachPageIsShownAloneByItsName` |
| P | `TypedAnswerLook.current`: focus no longer decides the look | `TypedAnswerLookTests.beforeCheckingFocusDecidesTheLook` |
| Q | `signClusters`: the particle counted in Unicode scalars, not clusters, so its marks and the space turn red | `AnswerOptionButtonTests.onceGradedTheParticleIsRedInEveryOption` |
| R | `ChipRole.englishInk`: a selected Tables chip's English in `ink`, not `onSelect` | `ChipRoleTests.aSelectedChipIsFilledWithSelect` |
| S | `AnswerOptionButton`: an Arabic-only option's word no longer takes the row, so it is not on the right | **nothing** |
| T | `TypedAnswerBox`: a 60pt minimum, not 64 | `TypedAnswerFieldTests.theBoxIsAtLeastSixtyFourPointsHigh` |
| 11b | `AnswerOptionButton`: always `followsLabel: true` (made again) | **nothing** (finding 10) |

Every break compiled (`$TMPDIR/sprint-d3a-check/r3/breaks/<n>.log`, `results.txt`, and the breaks themselves in
`breaks.py`). How each uncaught one could fail a test, with the helpers the tests already have:

- **A:** a picked option contains `selectSoft`, and a rest option contains `raised`.
- **C, F:** draw the option, or the focused box, with room around it, and look for the shadow's or the ring's colour
  outside the border.
- **D:** an `AxisGroup` with `mark: .tick` contains `correct`, and one without it does not.
- **E:** the `line` rule's pixels sit between 8 and 10pt from the left edge, not at 0.
- **G:** a checked field contains `ink`, the word.
- **I:** a missed chip has more `correct` in it than a right one, by the word.
- **K, S, 11b:** move the option's three inline decisions into small functions beside `arabicLine` and
  `signClusters`, as `ChipRole.isButton` is for the chip, and test those.
- **H:** only a screenshot shows the dimming today. A test could pin that Tables' disabled chip never draws its
  numeral at full `inkFaint`.

**Across three passes:** 47 different breaks. 33 now fail a test. 14 do not: 16 and 17 (under *Not checked*), 25
(belongs under *Not checked*), 11b, and the ten in finding 11.

**Checklist items checked this pass:** 1–4, 7, 8, 10–14, 16–24, 25 (gate 2), 26–28, 30, 31. Items 5, 6, 9 and 15 do
not apply. For item 29, the tests ran through `agent-app-test.sh`. The card matches the diff, except for two claims:
that every row of *Choices to veto* has a `CHOICE:` (finding 9), and that every decision about a look is a small pure
function with a test (finding 11).

### Fourth pass, on `f93be38`

The writer's eight commits after `16aa292` (`70f0c27` to `f93be38`) change ten code and test files and the card. The
new code: the option's three decisions as static functions, and a disabled chosen chip's border. The rest is `CHOICE:`
and `Used by:` comments, 13 new tests, and a new test helper, `RenderedView.span(of:)`. I read the whole diff.

**Gates, re-run**

- **App tests:** 239 tests in 33 suites passed, before the breaks and again after them
  (`$TMPDIR/sprint-d3a-check/r4/baseline.log`, `final.log`). The 13 new test files hold 80 `@Test`s. 13 of them were
  added this round, and the base has 159. That matches the card. The build shows no Swift warning.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). `ios/Packages` and `web-prototype` have no diff from the base.
- **`unit-files.sh`:** 34 code and test files plus the card in the unit's own commits: 16 components, 2 gallery
  files and 16 test files. The new one is `RenderedViewSpan.swift`. `DesignSystemGallery.swift` stands alone in the
  two `wiring:` commits. That matches the card's file table and *Proof*. No view imports SarfCore or SarfQuiz. Every
  file is under 230 lines. All nine new commits end with the `Co-Authored-By` line.
- **Screenshots:** all ten answer pages in Paper and Night, and the Tables bench (`$TMPDIR/sprint-d3a-check/r4/shots/`).
  Below the status bar, every page matches the writer's `r4` shot with 0 pixels different. Nine also match `r3` with
  0. `answer-chips` differs from `r3` by 2,433 pixels (Paper) and 2,447 (Night), all inside two chip-sized boxes:
  the kept marfūʿ, 22pt in under the Iʿrāb rule, and the kept maʿrūf in Voice (`greyed-light.png`, `greyed-dark.png`).
  The Tables bench has 0 pixels different from the writer's base shot.

**Gate 2: 18 breaks, one at a time, each put back. 16 were caught and 2 were not.** These are every break the third
pass did not catch, made again on the new code. K, S and 11b were each made twice, once in the new function and once
in the view that reads it. Break 12 undoes the fix for finding 12. U and V are new.

| # | break | caught by |
|---|---|---|
| A | `AnswerOptionButton`: the fill read `on: .chip` | `AnswerOptionButtonTests.anOptionTakesTheOptionsFill` |
| C | `AnswerOptionButton`: no shadow before grading | `AnswerOptionButtonTests.anOptionLiftsOffThePageUntilGraded` |
| D | `AxisGroup`: no mark passed to `SectionLabel` | `AxisGroupTests.aGradedGroupDrawsItsMark` |
| E | `AxisGroup`: the rule at the stack's edge, the indent still 22pt | `AxisGroupTests.theUnderRuleSitsEightPointsIn` |
| F | `TypedAnswerBox`: no shadow, so no focus ring | `TypedAnswerFieldTests.onlyTheFocusedBoxDrawsTheFocusRing` |
| G | `TypedAnswerField`: a checked field draws `Text("")` | `TypedAnswerFieldTests.aCheckedFieldShowsTheWord` |
| H | `Chip`: `.disabled(!role.isEnabled)` removed | `ChipTests.aChipTheSetLacksIsDimmed` |
| I | `Chip`: `· missed` drawn in the English ink, not the mark's colour | `ChipTests.aMissedChipsWordIsInItsMarksColour` |
| K-fn | `isButton(in:)` always true | `AnswerOptionButtonTests.onlyAnUngradedOptionIsAButton` |
| K-body | the body writes `if true` for `isButton(in:)` | **nothing**: a tap can't be made headless. *Not checked* names it |
| S-fn | `arabicStandsAlone` ignores the verdict word (`english == nil` alone) | `AnswerOptionButtonTests.theArabicStandsAloneOnlyWithNothingBeforeIt`, `aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish` |
| S-face | the lone Arabic's frame never takes the row | `AnswerOptionButtonTests.anArabicOnlyOptionsWordSitsOnTheRight` |
| 11b-fn | `verdictText(english:state:)` always `followsLabel: true` | `AnswerOptionButtonTests.aMissedOptionPrintsItsWordAfterItsEnglishOrAlone`, `aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish` |
| 11b-face | the face asks `verdictText(english: "", …)`, so an Arabic-only missed option prints `· missed` | `AnswerOptionButtonTests.aMissedOptionPrintsItsWordWithADotOnlyAfterEnglish` |
| 12 | `ChipRole.borderColor`: a disabled chosen chip `lineStrong` again | `ChipRoleTests.aChosenChipThatIsDisabledKeepsOnlyItsBorder` |
| U | `AnswerOptionButton`: draws the chip's tick box (`surface: .chip`) | `AnswerOptionButtonTests.aPickedManyOptionTicksItsBox`, `aManyOptionIsWiderByItsTickBoxUntilGraded` |
| V | `AxisGroup`: any mark drawn as ✓ | `AxisGroupTests.aGradedGroupDrawsItsMark` |
| 25 | `TypedAnswerField`: Return submits without `canCheck` | **nothing**: Return needs a running field. *Not checked* names it |

Every break compiled (`$TMPDIR/sprint-d3a-check/r4/breaks/<name>.log`, `results.txt`, and the breaks themselves in
`breaks.py`). The writer made his breaks in two batches. I made them one at a time, so each row above shows only the
tests that one break fails.

**Across four passes:** 53 different breaks, 49 of them caught. The third pass's K was the body-level break, so
K-body is it made again. K-fn, S-fn, 11b-face, 12, U and V are new. The four not caught are 16, 17, 25 and K in the
body. Each needs a running field or a tap, and *Not checked* names all four.

**Checklist items checked this pass:** 1–4, 7, 8, 10–14, 16–24, 25 (gate 2), 26–28, 30, 31. Items 5, 6, 9 and 15 do
not apply. For item 29, the tests ran through `agent-app-test.sh`. The card matches the diff: the file table, the
picture, the component table, *Choices to veto* (each row now has its `CHOICE:`), the counts in *Proof*, and the
wiring diff.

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
