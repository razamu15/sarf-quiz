# d3c · the Practice and Home components

*Branch `u/d3c` · base `99391e7` · kind: Component · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **The live kinds are ticked pills, as the brief says; the design ticks plain labels.** The setup bar's preview,
   screenshots 09 and 10 and `bundle.css` all draw `✓ Form  ✓ Tense` as bare ticked words (`.sq-kind`, 13/600), and the
   CSS says why: *"the ticked kinds were pills, and a pill indents its own text, so the panel had three different left
   edges and two line rhythms."* The brief asks for "live kinds as ✓ pills", and d3-0's `Pill(isTicked:)` was built for
   it, so that is what is drawn. Which do you want?
   - **pills (built):** `Pill(label, isTicked: true)` in a wrapping row, 30pt high, on `fill`. The kinds read as tags.
   - **the design's ticked words:** a ✓ in `correct` and the label in `label` ink, on the reasons' left edge, 18pt a line.
     The panel is about 12pt shorter for each line of kinds. It is one `case` in `SetupBar.asksPanel`, and `SetupBarTests` keeps passing.
2. **Five lines in `DesignSystemGallery.swift`, not one.** The components fill five screens and a gallery screenshot
   does not scroll, so `PracticeHomeBench` has five pages, as d3a's bench did: `chart-scope`, `setup-bar`, `stat-strip`,
   `drill-card`, `list-and-quote`. The other way is one page with four fifths of it cut off in the screenshot.
3. **Fifteen sizes the design uses have no type style**, so each takes the nearest token, with a `CHOICE:` where it is
   set (the token files are generated, so a new style is yours):

   | where | the design | built with |
   |---|---|---|
   | setup bar's count | 17/22 · 700 | `headline` 17/24 · 600 |
   | chart scope's count | 14/20 · 700 | `label` 13/18 · 600 |
   | the words after each count (`words`, `charts in scope`) | 13 · 500 | `caption` 12/16 · 500 |
   | a retired kind's reason · a list row's line | 13/18 · 400 | `caption` 12/16 · 500 |
   | stat numbers, and `No drills yet` | 28/32 · 600 | `numeral` 32/38 · 600 |
   | the weakest question's name | 15/20 · 600 | `headline` 17/24 · 600 |
   | the drill card's title | serif 26/32 · 500 | `screenTitle` 30/36 · 500 |
   | the drill card's Arabic · the screen title's Arabic | 28/40 · 30/36 | `arabicTitle` 28/50 |
   | a list row's Arabic | 21/30 | `arabicBody` 21/36 |
   | the quote's Arabic | 26/48 | `arabicBody` 21/36, whose token names the quote |
   | the quote's translation | serif italic 17/24 | `reading` 19/26, whose token names it |

   The quote is the visible one: its Arabic is 21pt where the design's is 26. The token's note and the CSS disagree, as
   they did for the pill in d3-0.
4. **"This setup asks" and "Weakest question" are in sentence case**, as section labels (13/600, `ink-muted`). The
   design sets both in tracked capitals at 10pt, but `tokens.json` says *"Sentence case everywhere; no tracked
   capitals"*, the glossary's writing rules say the same, and no style holds 10pt. Say if you want the capitals back.
5. **The Arabic line height makes rows taller than the design** (d3-0's open item 6). A list row with Arabic is about
   76pt where the design's is 66, because Scheherazade's own line at 21pt is taller than `arabicBody`'s 36. A row
   without Arabic is the design's 64. The drill card's title line is likewise taller. The fix is in `TypeStyle`.
6. **A chosen chip on an axis that cannot apply now shows its choice, at about half strength.** d3a's third check made
   a disabled chosen chip keep its `select` border, so on the amr-alone page marfūʿ and maʿrūf stand out from the
   chips beside them, in Paper and Night (`shots/rebased/chart-scope-*.png`). A disabled chip is a disabled button,
   and SwiftUI draws it at about half strength, so the dashed border is a mid grey where the design's CSS
   (`.sq-chip:disabled` over `[aria-pressed="true"]`) keeps it full `select`, near black in Paper. Which do you want?
   - **half strength (built):** `Chip` as d3a left it. The choice reads, but quietly.
   - **full strength:** `Chip` draws a disabled chosen chip without the button's dimming. That is d3a's file, not
     this unit's. If every disabled chip lost the dimming, Tables' form IX would change too (d3a's
     `aChipTheSetLacksIsDimmed` pins it).

## What it is

The pieces the Practice and Home screens are built from, all in plain values and closures. **ChartScope** is the three
chart axes in d3a's `AxisStack` and `AxisGroup`: Tense, Iʿrāb under it, Voice with the amr's hint, and the count; an axis
that cannot apply disables its chips in place, Q-06's default. **SetupBar** is what a setup asks, how many to play, and
Start, which follows from `SetupBarAsks`. **StatStrip** shows three numbers and the weakest question, or one line before
any history. **DrillCard**, **Quote**, **ListRow** in a **ListGroup**, and **ScreenTitle** finish Home. The quiz-type cards
and Results' pieces are screen sections, not built here.

## Picture

```
ChartScope(tense:mood:voice:count:countLabel:)
  └ AxisStack (d3a)
      ├ AxisGroup(label, note, hint, level: .top)   ◄─ ChartScopeAxis(_:note:hint:applies:chips:)  Tense
      ├ AxisGroup(…, level: .under)                 ◄─ ChartScopeAxis                              Iʿrāb
      ├ AxisGroup(…, level: .top)                   ◄─ ChartScopeAxis                              Voice
      │     └ Chip(chip.label, isSelected: chip.isSelected, isEnabled: axis.applies)  ◄─ ChartScopeChip(_:isSelected:action:)
      └ count · countLabel                          "2 of 9" "charts in scope"

SetupBar<Length>(heading:count:countLabel:asks:retired:lengthLabel:lengths:length:startLabel:start:)
  ├ SectionLabel(heading) ……………… count countLabel          "This setup asks"  "≈ 1,400" "words"
  ├ asks: SetupBarAsks  .liveKinds([String]) → Pill(label, isTicked: true) …   .nothing(line) → line in `wrong`
  ├ retired: [RetiredQuestionKind(_:reason:)] → "**Voice** — only one voice reachable"
  ├ ─ hairline ─  SectionLabel(lengthLabel) ……… SegmentedRow(lengths, selection: $length, size: .small)  (d3-0)
  └ Button(startLabel).midadPrimary  .disabled(!asks.canStart)

StatStrip(streak:thisWeek:accuracy:weakest:)  ─┐
StatStrip(noHistory:explanation:)             ─┴► content: StatStripContent  .history(…, weakest: WeakestQuestion?) · .noHistory(title, explanation)
  StatFigure(_ figure:, label:) ×3 in equal columns · WeakestQuestion(heading:question:accuracyText:accuracy:) → Meter(accuracy, .light) (d3-0)

DrillCard(kicker:title:arabic:description:length:quizType:startLabel:startDisabledReason:start:)
  └ kicker · title + Arabic · description · Pill(length) Pill(quizType) (d3-0) · Start · Hint(reason) (d3-0)

ListGroup { ListRow(_:arabic:subtitle:action:) … }   hairline between rows (Group(subviews:))
Quote(arabic:translation:sourceKind:source:)          Quote.quotation(_:) adds “ ”
ScreenTitle(_:arabic:)

Gallery/PracticeHomeBench ── DesignSystemGallery.benches (wiring): chart-scope · setup-bar · stat-strip · drill-card · list-and-quote
```

## Builds on

From d3a: `AxisStack`, `AxisGroup` (the brief's "AxisRow"), `AxisLevel`, and `ChipRole`'s disabled chosen chip (raised,
dashed, not filled, keeping its `select` border: d3a's choice row 11, now built on by the Iʿrāb and Voice groups). From
d3-0: `Pill` (with `isTicked`), `Meter` and `MeterWeight.light`, `Hint`, `SectionLabel`, `SegmentedRow` at `.small`,
`MidadButtonStyle.midadPrimary`, and `MidadShadow.raised` and `.sheet`. From earlier: `Chip`, `ChipLabel`, `FlowLayout`, `TypeStyle`, the `Midad` tokens,
`String.bidiIsolated`, `GalleryBench`, and the test helper `RenderedView` with its `area(of:)` and `pixel(at:)`.

## Files

| file | owns | used by |
|---|---|---|
| `Components/ScreenTitle.swift` | the tab title, with an optional Arabic slot | the bench; next Home and Practice |
| `Components/ChartScopeChip.swift` | one axis value: label, chosen, tap | `ChartScopeAxis`, `ChartScope` |
| `Components/ChartScopeAxis.swift` | one axis: label, note, hint, `applies`, chips | `ChartScope` |
| `Components/ChartScope.swift` | the three axes and the count | the bench; next Practice |
| `Components/SetupBarAsks.swift` | `.liveKinds` or `.nothing`; `canStart` | `SetupBar` |
| `Components/RetiredQuestionKind.swift` | a retired kind's label and reason | `SetupBar` |
| `Components/SetupBar.swift` | the asks panel, the length row, Start | the bench; next Practice |
| `Components/StatFigure.swift` | one number and its words | `StatStrip` |
| `Components/WeakestQuestion.swift` | the weakest row's heading, name, text and fraction | `StatStrip` |
| `Components/StatStripContent.swift` | the strip's two states (internal) | `StatStrip`, `StatStripTests` |
| `Components/StatStrip.swift` | the stats card in both states | the bench; next Home |
| `Components/DrillCard.swift` | the hero drill card | the bench; next Home |
| `Components/Quote.swift` | the quote; `quotation(_:)` | the bench; next Home |
| `Components/ListRow.swift` | one row; `minHeight` | `ListGroup`'s callers; next Home and More |
| `Components/ListGroup.swift` | the bordered group and its hairlines; the Tables `FUTURE FIX` | the bench; next Home and More |
| `Gallery/PracticeHomeBench.swift` | five gallery pages and every sample | `DesignSystemGallery`; every component's previews but `ScreenTitle`'s |
| `DesignSystemGallery.swift` *(wiring)* | five bench lines | the gallery |
| `AwzanTests/RenderedViewBounds.swift` | `RenderedView.bounds(of:)`: where a colour is drawn; `FUTURE FIX, one pixel scan` | the tests below |
| `AwzanTests/RenderedViewDifference.swift` | `RenderedView.difference(from:)`: where two drawings of one size differ, and how much; draw a view twice with one text changed, and it says where that text is | the tests below but `ScreenTitleTests` and `ListGroupTests` |
| `AwzanTests/RenderedViewSwatch.swift` | `RenderedView.swatch(_:)`: the pixel a colour is drawn as, to compare with one point of a drawn view | `ListGroupTests`, `StatStripTests` |
| `AwzanTests/ScreenTitleTests`, `ChartScopeTests`, `SetupBarAsksTests`, `SetupBarTests`, `StatStripTests`, `DrillCardTests`, `QuoteTests`, `ListRowTests`, `ListGroupTests`, `PracticeHomeBenchTests` | one per thing tested | app tests |

Paths are under `ios/Awzan/DesignSystem/` unless they start with `AwzanTests`. Every file is under 300 lines.

## Read these first

- `SetupBarAsks` and `SetupBar.asksPanel`: one value decides the ticks, the nothing line and Start, so they cannot
  disagree. The pill-or-tick question (*Needs the owner* 1) is the `.liveKinds` case.
- `ChartScopeAxis.applies` and `ChartScope.group(_:level:)`: an axis applies or not as a whole, and its chips are
  disabled in place with their choice kept and shown.
- `StatStrip`'s two inits and `StatStripContent`: the empty state replaces it all, and the weakest row is drawn only
  when the screen passes one.
- `ListGroup.body`: the hairline between rows, from `Group(subviews:)`, and the `FUTURE FIX` for Tables' rows.
- `RenderedView.difference(from:)` and `SetupBarTests.itsPartsReadDownInOrder`: a part is found by drawing the view
  again with only that part changed, so the tests pin each text a caller passes, and where it sits.

## For this kind of unit

| component | init | every state it draws |
|---|---|---|
| `ScreenTitle` | `ScreenTitle(_ title: String, arabic: String? = nil)` | English alone (`Practice`) · English and Arabic in `ink-muted` after it (`Sarf Quiz الصَّرْف`) |
| `ChartScope` | `ChartScope(tense: ChartScopeAxis, mood: ChartScopeAxis, voice: ChartScopeAxis, count: String, countLabel: String)`; `ChartScopeAxis(_ label:, note:, hint:, applies: Bool, chips: [ChartScopeChip])`; `ChartScopeChip(_ label: ChipLabel, isSelected:, action:)` | every axis applying (chosen chips filled) · Iʿrāb that cannot apply (`needs the muḍāriʿ`, chips dashed and faint; a chosen one keeps its `select` border, dimmed with the chip, *Needs the owner* 6) · Voice that cannot apply, with the amr's hint under it · Iʿrāb always under Tense behind its 2pt rule · `N of 9 charts in scope` |
| `SetupBar` | `SetupBar(heading:count:countLabel:asks: SetupBarAsks, retired: [RetiredQuestionKind], lengthLabel:lengths: [Segment<Length>], length: Binding<Length>, startLabel:start:)` | asking: heading and count on one line, each live kind a ticked pill, each retired kind a line `**label** — reason`, Start enabled · nothing: `Nothing in scope`, the nothing line in `wrong`, every reason, Start disabled at full size · the small length row under a hairline in both · raised, casting `.sheet` |
| `StatStrip` | `StatStrip(streak: StatFigure, thisWeek: StatFigure, accuracy: StatFigure, weakest: WeakestQuestion?)`; `StatStrip(noHistory: String, explanation: String)` | three numbers in equal columns with the weakest row (hairline, heading, name, `58% of 40 answers`, light meter) · three numbers alone (`weakest: nil`) · before any history: `No drills yet` and its line. No button, no chevron. |
| `DrillCard` | `DrillCard(kicker:title:arabic:description:length:quizType:startLabel:startDisabledReason: String?, start:)` | ready (Start filled) · cannot start (Start disabled, the reason under it) |
| `Quote` | `Quote(arabic:translation:sourceKind:source:)` | one centred block: Arabic, “translation”, **kind** · source; a long quote wraps. No box. |
| `ListRow` | `ListRow(_ title: String, arabic: String? = nil, subtitle: String, action:)` | with Arabic · without · always a chevron in `ink-faint`; at least 64pt |
| `ListGroup` | `ListGroup { rows }` | one row · several, with a 1pt `line` hairline between each two and none after the last |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| Live kinds are ticked pills (*Needs the owner* 1) | the design's ticked words | no | `SetupBar.asksPanel` |
| `SetupBarAsks` (`.liveKinds([String])` or `.nothing(line)`) is said by the screen, and Start's state follows from it. `.liveKinds([])` stops the app. | a `liveKinds` array the bar reads as empty, with the nothing line always passed; or a separate `isStartEnabled` | no | `SetupBarAsks`, `SetupBar.init` |
| A retired kind is one paragraph, its label in semibold and its reason not (`aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`), so a long reason wraps under the label | a label and a reason side by side, the reason hanging | no | `SetupBar.retiredLine` |
| The nothing line is in `wrong`, as the design has it | `ink-muted` | no | `SetupBar.asksPanel` |
| The bar draws no border or radius; the setup bar preview's border belongs to its demo frame | the preview's border and `radius-md` | no | `SetupBar.body` |
| An axis applies or not as a whole (`ChartScopeAxis.applies`), and its chips are disabled in place, keeping their choice (Q-06's default) | an `isEnabled` per chip; or the axis vanishes | no | `ChartScopeAxis`, `ChartScope.group` |
| Each chart-scope chip carries its own tap, as a parse chip does, so nothing picks a value by its position | one tap per axis, given the chip's index | no | `ChartScopeChip` |
| The Iʿrāb axis is passed as `mood:`, after the plan's `moods`; its label is the text `Iʿrāb` | `irab:` | no | `ChartScope.init` |
| A chart axis's note and hint have no default, as `ParseRow`'s note has none | `= nil` | no | `ChartScopeAxis.init` |
| Each count is two strings the screen words (`2 of 9` · `charts in scope`; `≈ 1,400` · `words`) | numbers, with the words here | no | `ChartScope`, `SetupBar` |
| `StatStrip` has two inits over an internal `StatStripContent`; the empty state cannot carry a weakest row | one public enum the screen builds | no | `StatStrip`, `StatStripContent` |
| `WeakestQuestion` takes its accuracy twice, as text and as the meter's fraction, both from the screen | a percentage and a count, formatted here | no | `WeakestQuestion` |
| The two pills are named `length` and `quizType`, so the length always comes first | `pills: [String]` | no | `DrillCard.init` |
| The drill card takes `startDisabledReason: String?` with no default, for the spec's "Start disabled, one line saying why" | no disabled state until a preset can fail | no | `DrillCard.init` |
| The quote adds the curly quotation marks; `quotes.json` keeps bare text | the screen passes them | no | `Quote.quotation` |
| The quote's source kind is in ink and bold, joined to the source by ` · `, as the design draws it (the JS joins with a space) | a space; colour only | no | `Quote.body` |
| The quote's fields are `sourceKind` and `source`, as `quotes.json` names them (`kind`, `source`) | `source` and `reference` | no | `Quote.init` |
| A list group is our own bordered box, not SwiftUI's `List` (plan Appendix B's default) | `List` with `.insetGrouped` | the More screen will | `ListGroup` |
| The hairline runs the row's full width, as the CSS draws it | inset to the text, as iOS lists do | no | `ListGroup.body` |
| The hairline and the group's border are 1pt, as the design draws them; no token holds a rule's width | a rule-width token in `tokens.json` (the token files are generated) | no | `ListGroup.ruleWidth` |
| A list row's subtitle is required, as every row in Home and More has a line under it | `String?` | no | `ListRow.init` |
| A row is at least 64pt, the design's, and takes the tap across its width | 44pt | no | `ListRow.minHeight` |
| The tracked-capital labels are sentence-case section labels (*Needs the owner* 4) | capitals and tracking on `caption` | no | `SetupBar`, `StatStrip` |
| The nearest type style where the design's size has none (*Needs the owner* 3) | new styles in `tokens.json` | no | each `CHOICE:` |
| The design's own 6pt between the panel's lines and between pills | `space1` or `space2` | no | `SetupBar`, `DrillCard` |
| Five gallery pages from one bench file (*Needs the owner* 2) | one page, cut off | the shot script's page names | `PracticeHomeBench`, the wiring |
| Every component's previews but `ScreenTitle`'s draw the bench's samples | samples written again in each file | no | `PracticeHomeBench` |
| Tests find a part by where its colour is drawn (`bounds(of:)`), by how much of it there is (`area(of:)`), or by drawing the view twice with only that part changed and seeing where the two differ (`difference(from:)`). The last finds each text a caller passes, and its place, even where its colour is used elsewhere in the view | exact pixels; sizes alone | no | the tests, `RenderedViewDifference` |
| A text's weight, or a pair of quotation marks, is judged against the same text the test draws each way: the retired label's ink must be the semibold word's, the reason's the caption weight's, and the quote's marks the curly pair's, each within half the gap between the two drawings, so a third weight or mark (a bold label, `« »`) fails too | a fixed amount of ink, which a change of font would move; or only nearer the one wanted, which a bold label and guillemets pass | no | `SetupBarTests.aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`, `QuoteTests.theTranslationIsBetweenCurlyQuotationMarks` |

## Proof

- **After the fifth check.** The fifth checker's card is `b1449cb`. Two commits answer its finding 6, each extending
  one test: `b06789b` and `d7b0a5b`. No test is added, so the count stays at 290. No component draws differently:
  `git diff b1449cb..HEAD -- ios/Awzan` is empty, so the screenshots were not taken again.
  - `b06789b` (V1): `aRetiredKindsLabelIsSemibold` is now `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`. It also
    measures the reason's ink, drawn with its label, and judges it against the same reason drawn by the test in the
    caption's weight and in semibold, as the label is judged. The reason measured 285.7 square points: 285.7 at the
    caption's weight, 338.3 in semibold. The label is 78.8 (78.8 and 66.8), as before.
  - `d7b0a5b` (V3): `theTranslationIsBetweenCurlyQuotationMarks` also measures how much the body's drawing differs
    between an empty translation and eight spaces, where only the two marks move: 73.6 square points. The test makes
    the same two drawings of the curly marks alone (73.6) and of the straight ones (65.3).
  - Both tests now want the drawn ink **within half the gap** between the two drawings of the expected one, not only
    nearer it. A bold label (91.8) is nearer semibold than the caption's weight, and guillemets (115.6) are nearer
    curly than straight, so "nearer" passes both. Each test's `CHOICE:` says so, and one row under *Choices to veto*
    covers both.

    The numbers were measured by a calibration test that was not committed (`$TMPDIR/sprint-d3c/fix5/calibrate.log`).
- **App tests** (`ios/tools/agent-app-test.sh`, with `-collect-test-diagnostics never`), on `d7b0a5b` as committed,
  after the breaks: **290 tests in 43 suites passed**, `** TEST SUCCEEDED **` (`fix5/test-full.log`), and on the same
  code before it was committed (`fix5/test-precommit.log`). The unit's ten test files still hold 51 of them.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). Both re-run on `d7b0a5b` (`fix5/sarfcore.log`, `fix5/sarfquiz.log`). `git diff 99391e7..HEAD --
  ios/Packages web-prototype` is still empty. Every file is under 300 lines.
- **The fifth check's two uncaught breaks, made again** with the checker's own replacements, one at a time on
  `d7b0a5b`, each with the full app tests, each file put back as it was; the status was clean before the first and
  after each (`$TMPDIR/sprint-d3c/fix5/breaks.py`, with diffs and logs in `fix5/breaks/`; the folder is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c/fix5/`). Each now fails its extended test, and only it.
  Two of my own, one part over, check what the new `CHOICE:` comments claim:

  | # | break | caught by | measured |
  |---|---|---|---|
  | V1 | a retired kind's reason in semibold too | `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot` | reason 52.7 from the caption's weight; half the gap is 26.3 |
  | V3 | the quote's body puts straight marks round the translation | `theTranslationIsBetweenCurlyQuotationMarks` | marks 8.2 from the curly pair; half the gap is 4.1 |
  | G1 | a retired kind's label in bold, not semibold | `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot` | label 13.0 from semibold; half the gap is 6.0 |
  | G2 | the quote's body puts guillemets round the translation | `theTranslationIsBetweenCurlyQuotationMarks` | marks 42.0 from the curly pair; half the gap is 4.1 |

**Before the fifth check:**

- **After the fourth check.** The fourth checker's card is `ebfe95d`. Six commits answer its finding 5, `a149b3d` to
  `f9bb470`: five of tests, one of a comment. No component draws differently: `git diff ebfe95d..HEAD -- ios/Awzan`
  is empty, so the screenshots were not taken again.
  - `a149b3d` moves `ListGroupTests`' private `swatch` into `RenderedView.swatch(_:)`, in its own file, because the
    stat strip's new test reads one point against a colour too. No test changes what it checks.
  - **Three new tests, and one that now checks what its name says**, a commit each:
    - `aHairlinePartsTheNumbersFromTheWeakestRow` (N11): a `line` pixel at the card's left, middle and right
      (17, 180 and 343pt), in the band between the numbers' words and the weakest row's heading. The card's border
      is `line` too, so only that band is read. The hairline was found at 84.7 to 85.3pt, between 71 and 100.
    - `theTranslationIsBetweenCurlyQuotationMarks` (N16) still checks `Quote.quotation`, and now also draws the quote
      with an empty translation and with eight spaces. Where the two differ is the two marks: from 22pt left of the
      middle to 26pt right of it, under the Arabic and over the source. The test wants each side past 12pt.
    - `eachHairlineRunsTheRowsFullWidth` (N19): the hairline between two rows is `line` at 1.5, 180 and 358.5pt, just
      inside the 1pt border at each side.
    - `aRetiredKindsLabelIsSemibold` (N8): the label's ink, drawn with an empty reason, is 79 square points; `Voice`
      drawn by the test in semibold is 79, and in the caption's own weight 67. The label must be nearer the
      semibold. `f9bb470` gives the test its `CHOICE:` (a row under *Choices to veto*).

    The numbers were measured by a calibration test that was not committed (`$TMPDIR/sprint-d3c/fix4/calibrate.log`,
    `calibrate2.log`).
- **App tests** (`ios/tools/agent-app-test.sh`, with `-collect-test-diagnostics never`), on `f9bb470` as committed:
  **290 tests in 43 suites passed**, `** TEST SUCCEEDED **` (`fix4/test-tip.log`), and on `e948bba`, before the comment
  (`fix4/test-full.log`). The base has 239 tests in 33 suites; the 51 tests in 10 suites are this unit's: 31 before
  the first check, 7 after it, 1 after the rebase, 9 after the third check, and 3 after the fourth.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). Both re-run on `e948bba` (`fix4/sarfcore.log`, `fix4/sarfquiz.log`); `f9bb470` changes one app test file.
  `git diff 99391e7..HEAD -- ios/Packages web-prototype` is still empty. Every file is under 300 lines.
- **The fourth check's four uncaught breaks, made again** with the checker's own replacements, one at a time on
  `e948bba`, each with the full app tests, each file put back as it was; the status was clean before the first and
  after each (`$TMPDIR/sprint-d3c/fix4/breaks.py`, with diffs and logs in `fix4/breaks/`; the folder is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c/fix4/`). Each now fails its new test, and only it:

  | # | break | now caught by |
  |---|---|---|
  | N8 | a retired kind's label not in semibold | `aRetiredKindsLabelIsSemibold` |
  | N11 | the hairline over the weakest row not drawn | `aHairlinePartsTheNumbersFromTheWeakestRow` |
  | N16 | the quote's translation drawn without its quotation marks | `theTranslationIsBetweenCurlyQuotationMarks` |
  | N19 | the list's hairline inset 16pt from the left | `eachHairlineRunsTheRowsFullWidth` |
- **Four breaks of my own**, one part over from those, made the same way. Each fails a test:

  | # | break | caught by |
  |---|---|---|
  | F1 | the list's hairline inset 16pt from the right | `eachHairlineRunsTheRowsFullWidth` |
  | F2 | the strip's hairline drawn under the weakest row, not over it | `aHairlinePartsTheNumbersFromTheWeakestRow`, `theMeterFillsToTheAccuracy` |
  | F3 | the quote's opening mark only, no closing one | `theTranslationIsBetweenCurlyQuotationMarks` |
  | F4 | a retired kind's label in the caption's weight, and its reason in semibold | `aRetiredKindsLabelIsSemibold` |

**Before the fourth check:**

- **After the third check.** The third checker's card is `12f0912`, on `162894b`. Eight commits answer it, `f752c08`
  to `c81f54c`: seven of tests, one of a comment. No component draws differently.
  - `f752c08` moves the pixel-difference scan out of `ChartScopeTests` into `RenderedView.difference(from:)`, in its
    own file, which returns the area that differs and where (finding 4). Drawing a view twice with only one text
    changed now says where that text is drawn, even where its colour is used elsewhere in the view.
  - Six test commits, one per suite (finding 1). **Nine new tests**: `voiceItsHintAndTheCountFollowIʿrāb`,
    `everyChipIsDrawnInTheOrderGiven` (ChartScope); `everyLiveKindIsDrawnInTheOrderGiven`,
    `eachRetiredKindPrintsItsLabelThenItsReason`, `itsPartsReadDownInOrder` (SetupBar);
    `theWeakestRowReadsHeadingQuestionThenMeter` (StatStrip); `itsPartsReadDownInOrder` (DrillCard);
    `itsLinesReadArabicTranslationThenSource`, `theSourceIsDrawnAfterItsKind` (Quote). **Five tests now check what
    their names say**: `iʿrābSitsUnderTenseBehindItsRule` (Tense above the rule, Iʿrāb beside it),
    `theReasonIsPrintedUnderStart` (the reason's place, not only the height), `aHairlineSitsBetweenRowsOnly` (the
    pixels where each row ends, and above the bottom border), `theArabicFollowsTheTitle` (where each is drawn), and
    `theNoteFollowsItsLabelInFaintInk` (the second check's nit). Three were renamed as they grew:
    `liveKindsAreTicked…` is `eachLiveKindIsTickedAndNothingIsSaidInWrong` (a tick per kind),
    `theNumbersStandInThreeEqualColumnsInOrder` is `eachNumberStandsOverItsWordsInItsOwnColumn`, and
    `theTitlesArabicIsDrawn` is `theTitlesArabicIsDrawnBesideIt`. Each new threshold is about half of what was
    measured (`$TMPDIR/sprint-d3c/fix3/calibrate.log`: a tick 20 square points, `Voice` 79, the quote's source 196).
  - `c81f54c` gives `SetupBar.retiredLine` its `Used by:` (finding 2). The `ListGroup.ruleWidth` row is under
    *Choices to veto* (finding 3).
- **App tests** (`ios/tools/agent-app-test.sh`, with `-collect-test-diagnostics never`), on `c81f54c` as committed:
  **287 tests in 43 suites passed**, `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3c/fix3/test-full.log`). The base has
  239 tests in 33 suites; the 48 tests in 10 suites are this unit's: 31 before the first check, 7 after it, 1 after
  the rebase, and 9 after the third check.
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). Both re-run on `c81f54c` (`fix3/sarfcore.log`, `fix3/sarfquiz.log`). `git diff 99391e7..HEAD --
  ios/Packages web-prototype` is still empty.
- **The third check's breaks, made again**, with the checker's own replacements, one at a time on `c81f54c`, each with
  the full app tests, each file put back as it was; the status was the same after the last as before the first
  (`$TMPDIR/sprint-d3c/fix3/breaks.py`, with diffs and logs in `fix3/breaks/`; the folder is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c/fix3/`). All twelve visible ones now fail:

  | # | break | now caught by |
  |---|---|---|
  | 2 | Tense and Voice swapped | `iʿrābSitsUnderTenseBehindItsRule`, `voiceItsHintAndTheCountFollowIʿrāb` |
  | 3 | the count's words not drawn | `voiceItsHintAndTheCountFollowIʿrāb` |
  | 4 | a retired kind's reason without its label | `eachRetiredKindPrintsItsLabelThenItsReason`, `SetupBarTests.itsPartsReadDownInOrder` |
  | 6 | the weakest question's name not drawn | `theWeakestRowReadsHeadingQuestionThenMeter` |
  | 7 | each number's words not drawn | `eachNumberStandsOverItsWordsInItsOwnColumn` |
  | 9 | the drill card's description not drawn | `DrillCardTests.itsPartsReadDownInOrder` |
  | 10 | the drill card's reason above Start | `theReasonIsPrintedUnderStart` |
  | 11 | the drill card's kicker not drawn | `DrillCardTests.itsPartsReadDownInOrder` |
  | 12 | a hairline after every row but the first | `aHairlineSitsBetweenRowsOnly` |
  | 13 | a list row's Arabic before its title | `theArabicFollowsTheTitle` |
  | 14 | the quote's source not drawn | `itsLinesReadArabicTranslationThenSource`, `theSourceIsDrawnAfterItsKind` |
  | 17 | only the first live kind drawn | `eachLiveKindIsTickedAndNothingIsSaidInWrong`, `everyLiveKindIsDrawnInTheOrderGiven` |

  Break 15 (Start's action replaced with `{}`) was not made again: no headless test reaches a button's action.
- **Fourteen breaks of my own**, one part over from the checker's, made the same way. Each fails a test:

  | # | break | caught by |
  |---|---|---|
  | E1 | only each axis's first chip drawn | `everyChipIsDrawnInTheOrderGiven` |
  | E2 | the count's words before the count | `voiceItsHintAndTheCountFollowIʿrāb` |
  | E3 | Voice's hint drawn on Tense and Iʿrāb, not on Voice | `voiceItsHintAndTheCountFollowIʿrāb` |
  | E4 | the retired kinds in reverse order | `eachRetiredKindPrintsItsLabelThenItsReason` |
  | E5 | the length row's label not drawn | `SetupBarTests.itsPartsReadDownInOrder` |
  | E6 | the setup bar's Start label not drawn | `SetupBarTests.itsPartsReadDownInOrder` |
  | E7 | the weakest row's heading not drawn | `theWeakestRowReadsHeadingQuestionThenMeter` |
  | E8 | the weakest row's accuracy before the question's name | `theWeakestRowReadsHeadingQuestionThenMeter` |
  | E9 | the drill card's title not drawn | `DrillCardTests.itsPartsReadDownInOrder`, `theTitlesArabicIsDrawnBesideIt` |
  | E10 | the quiz type's pill says the length | `bothPillsAreDrawn`, `DrillCardTests.itsPartsReadDownInOrder` |
  | E11 | the drill card's description above its title | `DrillCardTests.itsPartsReadDownInOrder` |
  | E12 | the quote's source line above its translation | `itsLinesReadArabicTranslationThenSource` |
  | E13 | each number's words above it | `eachNumberStandsOverItsWordsInItsOwnColumn` |
  | E14 | the retired kinds above the live kinds | `eachRetiredKindIsOneLine`, `eachRetiredKindPrintsItsLabelThenItsReason`, `SetupBarTests.itsPartsReadDownInOrder` |
- **Screenshots** were not taken again: since `aece556`, when the last were taken, no component's code has changed but
  a doc comment.

**Before the third check:**

- **Rebased.** The branch was cut from `495eb91`, d3a's tip after its second check. d3a then had a third check and a
  fix round, ending at `99391e7`, so the unit's eighteen commits were rebased onto it. No file is in both, so nothing
  conflicted. The old tip was `ea0afd2`. *Checker found* below is the check of the old branch, under the old ids:
  `3c97f01` `e0121db` `8c559b5` `9f85ca9` are now `94c6835` `ccf6c33` `9404362` `2453ff6`; the wiring `98f7fa6` is
  `4e855f8`; `cdd2674` is `17ff1be`; `3cc1b0e` `2149a50` `d65c896` are `5d7be62` `0871352` `32f7a3d`. Two things in
  d3a's fix round reach this unit, and a commit answers each:
  - `ChipRole.borderColor` now keeps a disabled chosen chip's `select` border, so the amr-alone scope shows what is
    chosen (*Needs the owner* 6). `aece556` adds `aChosenChipStillShowsItsChoiceWhileItsAxisIsOff`, which pins that
    `ChartScope` passes the choice through while its axis is off.
  - d3a's new `RenderedView.span(of:)` is the left and right of this unit's `bounds(of:)`, found by the same scan.
    Merging them changes d3a's files, so `763c5f3` names it `FUTURE FIX, one pixel scan`.
- **App tests** (`ios/tools/agent-app-test.sh`, with `-collect-test-diagnostics never`), on `aece556` as committed:
  **278 tests in 43 suites passed**, `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3c/rebase/test-full.log`). The base has
  239 tests in 33 suites; the 39 tests in 10 suites are this unit's: 31 before the first check, 7 after it, and 1 after
  the rebase. The rebased branch before the two new commits passed too, 277 tests (`rebase/test-rebased.log`).
- **SarfCore:** 250 tests in 51 suites passed (1 known issue). **SarfQuiz:** 86 tests in 14 suites passed (1 known
  issue). Both re-run on the rebased branch (`rebase/sarfcore.log`, `rebase/sarfquiz.log`).
  `git diff 99391e7..HEAD -- ios/Packages web-prototype` is empty.
- **Every commit builds:** before the rebase, each component commit was built for testing on its own (`xcodebuild
  build-for-testing`, generic simulator) before it was made. After the rebase, only `9452fd1` and the tip were built
  and tested; the rebased commits were not rebuilt one by one. **Not every commit passes as committed:**
  `PracticeHomeBenchTests` lands in `94c6835`, but the five page names it pins only arrive in `wiring: d3c`
  (`4e855f8`), so `eachPageIsShownAloneByItsName` fails on `94c6835`, `ccf6c33`, `9404362` and `2453ff6`. Those commits
  were run in full with the wiring in the tree, not committed. On the old base, every commit from the wiring on passed
  as committed.
- **The checker's eight uncaught breaks**, made again one at a time before the rebase, on `2149a50` (now `0871352`), by
  `$TMPDIR/sprint-d3c/fix/breaks.py`, each with the full app tests, each put back with `git checkout`; the tree was
  clean after the last (diffs and logs in `$TMPDIR/sprint-d3c/fix/breaks/`). Each now fails one new test, and only it:

  | # | break | now caught by |
  |---|---|---|
  | 3 | the first retired kind not drawn | `eachRetiredKindIsOneLine` (one kind against none, three against none, and its words) |
  | 8 | an axis's note never drawn | `theNoteFollowsItsLabelInFaintInk` (both notes) |
  | 10 | the empty strip draws its explanation where `No drills yet` goes | `theEmptyStripDrawsItsTitleOverItsLine` |
  | 12 | the weakest row's `58% of 40 answers` not drawn | `theWeakestRowPrintsItsAccuracy` |
  | 14 | the drill card's Arabic not drawn | `theTitlesArabicIsDrawn` |
  | 17 | the quote's translation not drawn | `theTranslationIsDrawn` |
  | 19 | a list row's subtitle not drawn | `theSubtitleIsDrawnUnderTheTitle` |
  | 24 | the length row at `.regular` | `theLengthRowIsTheSmallSize` (38pt high and 124pt wide, against 30 and under 60) |

  Each text test compares the text's colour drawn with the text and without it. Each threshold is about half of what
  the text measured (`$TMPDIR/sprint-d3c/fix/calibrate2.log`), and each break measured 0.
- **Three breaks of my own**, made together and put back (`$TMPDIR/sprint-d3c/selfbreaks.log`): the streak and this
  week swapped in the strip's body, the two pills swapped, and Voice drawn `.under`. Each failed its own test
  (`theNumbersStandInThreeEqualColumnsInOrder`, `theLengthsPillComesFirst`, `iʿrābSitsUnderTenseBehindItsRule`). The
  first two tests were added for that, in `e0121db` (now `ccf6c33`).
- **One break after the rebase:** `ChartScope` passing `isSelected: chip.isSelected && axis.applies`, so an off axis
  drops its choice. It fails `aChosenChipStillShowsItsChoiceWhileItsAxisIsOff` (0 square points differ, against about
  130) and no other ChartScope test. Only `ChartScopeTests` was run for it, then the file was put back with `git
  checkout` (`rebase/break-chosen-off.log`, `.diff`).
- **Screenshots**, looked at against `ChartScope.html`, `SetupBar.html`, `StatStrip.html`, `DrillCard.html`,
  `Quote.html`, `HomeScreen.html`, `PracticeScreen.html` and screenshots 01, 09, 10, 15 and 18. All ten were taken
  again after the rebase, on `aece556`, into `$TMPDIR/sprint-d3c/shots/rebased/`, which is
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c/shots/rebased/`. Compared pixel by pixel with the
  shots from before the rebase (`shots/final/`, taken on `3c97f01` with the wiring), eight are the same below the
  status bar; only the chart scope's two off axes differ, in both appearances (`rebase/compare.swift`).
  - `chart-scope-light.png`, `-dark.png`: Practice's title; the default setup's scope (māḍī and muḍāriʿ chosen,
    Iʿrāb `of the muḍāriʿ` under its rule, `2 of 9 charts in scope`); the amr alone (Iʿrāb `needs the muḍāriʿ` and
    Voice dashed and faint in place, the amr's hint, `1 of 9`). They match screenshot 10 and `ChartScope.html`. Since
    the rebase, the chosen marfūʿ and maʿrūf have a darker dashed border than the chips beside them: mid grey in
    Paper, light grey in Night, which I zoomed in to check (*Needs the owner* 6).
  - `setup-bar-light.png`, `-dark.png`: asking (heading and `≈ 1,400 words` on one line, three ticked pills, two
    reasons, Start filled) and nothing (`Nothing in scope`, the nothing line, three reasons, Start disabled at full
    size). They match `SetupBar.html` and screenshot 09 but for the pills and the sentence-case heading (*Needs the
    owner* 1 and 4). The reasons' labels are semibold, which I zoomed in to check.
  - `stat-strip-light.png`, `-dark.png`: `Sarf Quiz الصَّرْف`; the strip with Iʿrāb at 58% of 40 and its meter; three
    numbers alone; `No drills yet`. They match `StatStrip.html` and screenshots 01 and 15, without *Drill it* (Q-04).
  - `drill-card-light.png`, `-dark.png`: Weak verbs ready, and Sound verbs with Start disabled and its reason. They
    match `DrillCard.html` and screenshot 01.
  - `list-and-quote-light.png`, `-dark.png`: the two other drills in one group with a hairline between, a settings
    row without Arabic in its own group, and the quote. They match `DrillCard.html`'s list and `Quote.html`, with the
    quote's Arabic smaller (*Needs the owner* 3).

**Not checked:**
- Taps in the running app: the gallery's pages are static, so no chip, length, Start or row was tapped.
  No headless test reaches a button's action either, so a Start that calls nothing (the third check's break 15)
  passes every test.
- The eight commits after the third check one by one: only `c81f54c` was built and tested. Each adds tests that use
  `difference(from:)`, which the first of them adds.
- The six commits after the fourth check one by one: only `e948bba` and `f9bb470` were built and tested. The swatch
  the new tests use lands first, in `a149b3d`.
- `b06789b` alone: only `d7b0a5b` was built and tested. The two commits change one test file each, and neither file
  uses the other.
- VoiceOver, and how each combined element reads.
- The largest Dynamic Type beyond the previews written for it; no screenshot was taken at that size, and the previews
  were not opened in Xcode's canvas.
- Tabular figures: the numbers use `numeral`, whose figures are tabular, but no test measures them.
- The setup bar's `.sheet` shadow, except by eye on the screenshots. The tests draw Paper only; Night is seen on the
  screenshots alone.
- That `.liveKinds([])` stops the app: an exit test cannot run on the simulator.
- The rebased commits one by one; only `9452fd1` and the tip were built and tested after the rebase.
- The punctuation a component writes itself, except by eye on the screenshots: the checker's W4 (the quote's curly
  marks reversed), W5 (the retired line's em dash as a hyphen) and W6 (the source line's middle dot as a hyphen) pass
  every test. These are `Quote.swift` lines 49 and 68 and `SetupBar.swift` line 148. Ink can't tell a mark's
  direction, so W4 would need a pixel-by-pixel test; W5 and W6 could use the unit's ink method. Left after three fix
  rounds as not worth a fourth.

## Checker found

*Written by the checker, on `cdd2674`. Status before the first break: clean. After the last: clean.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **257 tests in 43 suites
passed**. SarfCore: 250 tests in 51 suites passed (1 known issue). SarfQuiz: 86 tests in 14 suites passed (1 known
issue). `git diff 495eb91..HEAD -- ios/Packages web-prototype` is empty. The card's numbers hold, and its count of 31
new tests in 10 suites is right. Logs in `$TMPDIR/sprint-d3c-check/`.

**Gate 6, the files.** `unit-files.sh` lists 27 files in the unit's own commits, all new, all under
`DesignSystem/Components/`, `DesignSystem/Gallery/` and `ios/AwzanTests/`, plus this card; the `wiring:` commit
touches only `DesignSystemGallery.swift`. That is the brief's list. Every commit ends with the attribution line.

**Screenshots.** I took all ten again (`$TMPDIR/sprint-d3c-check/shots/`, which is
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c-check/shots/`) and looked at them against
`ChartScope.html`, `SetupBar.html`, `StatStrip.html`, `DrillCard.html`, `Quote.html` and `bundle.css`. They match the
previews except where the card already says why: the pills, the sentence-case headings, the quote's smaller Arabic,
and the taller Arabic lines. Night draws all five pages with the night tokens.

### Gate 2: 26 breaks, 18 caught, 8 not

Each break was made alone, the app tests run, then the file was put back with `git checkout`. The diffs and logs are
in `$TMPDIR/sprint-d3c-check/breaks/`.

| # | break | caught by |
|---|---|---|
| 1 | `SetupBarAsks.canStart`: `.nothing` answers true | `onlyASetupWithALiveKindCanStart`, `startIsDisabledWhenNothingIsLive`, `theCountEndsTheHeadingsLine` |
| 2 | live kinds drawn as unticked pills | `liveKindsAreTickedAndNothingIsSaidInWrong` |
| 3 | the first retired kind not drawn (`retired.indices.dropFirst()`) | **nothing** |
| 4 | the nothing line in `inkMuted`, not `wrong` | `liveKindsAreTickedAndNothingIsSaidInWrong` |
| 5 | chart-scope chips always enabled (`isEnabled: true`) | `anAxisThatCannotApplyDisablesItsChipsInPlace` |
| 6 | Voice drawn before Iʿrāb, so Iʿrāb is not under Tense | `iʿrābSitsUnderTenseBehindItsRule` |
| 7 | an axis's hint never drawn | `theHintIsALineUnderVoice` |
| 8 | an axis's note (`of the muḍāriʿ`, `needs the muḍāriʿ`) never drawn | **nothing** |
| 9 | `StatStrip(noHistory:explanation:)` swaps its two fields | `eachInitHoldsItsState` |
| 10 | the empty strip draws its explanation where `No drills yet` goes | **nothing** |
| 11 | the meter fixed at 0.58 whatever the accuracy | `theMeterFillsToTheAccuracy` |
| 12 | the weakest row's `58% of 40 answers` not drawn | **nothing** |
| 13 | the drill card's Start disabled when there is no reason | `aReasonDisablesStart`, `theLengthsPillComesFirst` |
| 14 | the drill card's Arabic title not drawn | **nothing** |
| 15 | the reason under a disabled Start not drawn | `theReasonIsPrintedUnderStart` |
| 16 | `Quote.quotation` uses straight quotation marks | `theTranslationIsBetweenCurlyQuotationMarks` |
| 17 | the quote's translation not drawn | **nothing** |
| 18 | `ListRow.minHeight` 44 | `aRowIsSixtyFourPointsHighWhenItsTextIsShorter`, `aHairlineSitsBetweenRowsOnly` |
| 19 | a list row's subtitle not drawn | **nothing** |
| 20 | a hairline after every row, the last too | `aHairlineSitsBetweenRowsOnly` |
| 21 | the chevron in `inkMuted` | `theChevronIsFaintAtTheRightEdge` |
| 22 | the screen title laid out right to left | `theArabicFollowsTheTitleInMutedInk`, `theTitleStartsAtTheLeadingEdge` |
| 23 | the `stat-strip` bench id renamed `stats` | `eachPageIsShownAloneByItsName` |
| 24 | the length row at `.regular`, not `.small` | **nothing** |
| 25 | the quote's source kind in `inkMuted`, not `ink` | `theSourcesKindIsInInk` |
| 26 | the count follows the heading instead of ending its line | `theCountEndsTheHeadingsLine` |

### Findings

1. **Medium. Eight breaks pass every test (gate 2, CHECKLIST 25).** Seven of them are the same gap: the tests check
   layout and colour, but no test checks that a text the caller passes is drawn. Dropping a retired kind's line
   (`eachRetiredKindIsOneLine` only compares two lines with three), the Iʿrāb note that carries the spec's
   *needs the muḍāriʿ*, the weakest row's accuracy text, the drill card's Arabic, the quote's translation, or a row's
   subtitle all go unnoticed. The empty strip (break 10) is checked only as a `StatStripContent` value, so how it
   draws is not tested at all. The setup bar's length row (break 24) can grow to the regular size, which the spec
   argues against ("a full-size segmented control beside Start read as a second action"). Each gap needs one test,
   in the style the unit already uses: compare `area(of:)` of the text's colour with the text and without it, draw
   the empty strip once, and check the length row's height.
   Writer: fixed in `3cc1b0e`, seven tests; all eight breaks now fail one each (*Proof*).
   **Final: fixed.** I made all eight again on `d65c896` and each fails one new test (*Second pass*).
2. **Low. `PracticeHomeBenchTests` fails on four commits as committed.** It lands in `3c97f01`, but the five ids it
   pins only arrive in `98f7fa6` (`wiring: d3c`), so `eachPageIsShownAloneByItsName` fails on `3c97f01`, `e0121db`,
   `8c559b5` and `9f85ca9`. The card says those later commits "were run in full". They were, but with the wiring
   still uncommitted in the tree (`stage.sh` copies files in from a backup). Either commit that test with or after
   the wiring, or say so on the card.
   Writer: said so under *Proof*; history is not rewritten, and every commit from `98f7fa6` on passes.
   **Final: answered.** *Proof* now says it plainly. The code from `98f7fa6` to `cdd2674` is what I tested on the
   first pass, `2149a50` differs from `3cc1b0e` only in comments and a preview's name, and `d65c896` passes.
3. **Low. `RenderedView.bounds(of:)`'s `Used by:` misses three callers (CHECKLIST 19).** SetupBarTests, StatStripTests
   and DrillCardTests call it too.
   Writer: fixed in `3cc1b0e`.
   **Final: fixed.** It names the seven suites that call it, and only those.
4. **Low. Two type substitutions have no `CHOICE:` and are missing from *Needs the owner* 3 (CHECKLIST 22).** The
   count's unit (`charts in scope`, `words`, design 13/500) is set in `caption` (12/500) in both `ChartScope` and
   `SetupBar`. `No drills yet` uses `numeral` with no comment where it is set; the `CHOICE:` is on the figures only.
   The table has fifteen sizes, not thirteen.
   Writer: `CHOICE:` comments in `2149a50`; the table has the fifteen.
   **Final: fixed.** The three `CHOICE:` comments sit where each style is set, and the table's rows count fifteen.
5. **Low. The parts this unit builds on still name their old callers only.** The `Used by:` lines of `Pill`, `Meter`,
   `Hint`, `SectionLabel`, `SegmentedRow`, `Chip`, `FlowLayout`, `AxisStack`, `AxisGroup`, `MidadButton` and
   `RenderedView.area(of:)` don't name the new components and tests. Those files are not on this unit's list, so it
   could not change them, but the card should list them under *Leaves for later* so the merge updates them.
   Writer: listed under *Leaves for later*, each with its new callers.
   **Final: answered.** I checked each new caller listed against the code, and the list is right.
6. **Low, for the owner. "Choice kept" is not visible.** On the amr-alone page, a disabled marfūʿ or maʿrūf chip
   looks exactly like an unchosen disabled chip (zoomed, Paper and Night). The design's CSS draws it that way too
   (`.sq-chip:disabled` overrides the chosen look). The choice is kept in the draft, not on screen, so the card's
   "chips dashed and faint, choice kept" is about data, not about what a student sees.
   Writer: now *Needs the owner* 6, and the states table says the choice is kept but not shown.
   **Final: answered.** It is the owner's call now; the card no longer says more than a student sees.
7. **Low. Two components state the same kind of fact differently (CHECKLIST 4).** `SetupBar` says whether Start is
   available with an explicit `SetupBarAsks`. `DrillCard` reads it from whether `startDisabledReason` is nil. That
   is a valid use of nil, and it is already a choice on the card, so this is only a note on consistency. Similarly,
   *never empty* is a rule of `SetupBarAsks.liveKinds`, but `SetupBar.init` enforces it, not `SetupBarAsks`, so
   `SetupBarAsks.liveKinds([]).canStart` is true.
   Writer: kept. `startDisabledReason` follows `Segment.disabledReason`, where the reason is the fact; an enum case cannot refuse an empty list, so `SetupBar.init`, the one place a `SetupBarAsks` is read, checks it once.
   **Final: answered.** `Segment.disabledReason` does state a disabled segment the same way (`isEnabled` is
   `disabledReason == nil`), and `canStart` is internal and read only by `SetupBar`. Both stay choices on the card.
8. **Nits.** `ChartScopeChip`'s `CHOICE:` (each chip carries its own tap) has no row under *Choices to veto*. The
   preview "ListGroup · three rows" draws two groups, of two rows and one row.
   Writer: a *Choices to veto* row for the chip's tap, and the preview renamed `ListGroup · two rows, and one alone` (`2149a50`).
   **Final: fixed.** Both.

**Checklist items checked:** 1, 2, 4 (finding 7), 11 (one type per file, every file under 300 lines, no duplicate
file name under `ios/`), 12 (only `import SwiftUI`; no domain type; no literal colour or hand-drawn shadow; the one
`.font(.system(size:))` is the chevron, as `VerbResultsSection` and `WordBar` size their symbols), 13, 16, 17 (no
`Codable`; the gallery ids are pinned), 18, 19 (finding 3), 20 (I searched for decision ids, slice numbers, plan
references and "the JS" and found none), 21, 22 (findings 4 and 8), 23 (`FUTURE FIX, Tables' result rows`, and it
is on the card), 24, 25 (finding 1), 26 to 31. Items 3, 5, 6, 7 to 10, 14 and 15 don't apply to display-only
components.

**Against the spec and the JS:** `01-home.md` and `03-practice.md` (anatomy, states, acceptance), `design-system.md`
(components and bidi). The bench's labels and reasons match `parse-axes.js`'s rules word for word, both quotes match
`quotes.json`, and `Kind · source` is joined as the design draws it, not with `home.js`'s space. Every Arabic run
inside English is isolated, and the quote's Arabic is set alone, right to left.

### Second pass

*On `d65c896`, after the fix commits `3cc1b0e`, `2149a50` and `d65c896`. Status before the first break: clean. After
the last: clean.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **264 tests in 43 suites
passed**, `** TEST SUCCEEDED **`. That is 7 more than the first pass, the seven new tests. SarfCore: 250 tests in 51
suites passed (1 known issue). SarfQuiz: 86 tests in 14 suites passed (1 known issue). `git diff 495eb91..HEAD --
ios/Packages web-prototype` is still empty. `unit-files.sh` lists the same 27 files and the same one wiring file; the
fix commits touch only seven test files, four components (comments and a preview's name) and this card. Each ends
with the attribution line. Every file is still under 300 lines. The card's new numbers hold. Logs are in
`$TMPDIR/sprint-d3c-check/final/`.

**The eight uncaught breaks, made again**, one at a time with the full app tests, each put back with `git checkout`
(diffs and logs in `$TMPDIR/sprint-d3c-check/final/breaks/`). Each fails one test, and nothing else fails. I added three
variants to check that the new tests look at the right thing. Each measured 0 where the test wants the text:

| # | break | caught by |
|---|---|---|
| 3 | the first retired kind not drawn | `eachRetiredKindIsOneLine` (height off by 22, words 0) |
| 8 | an axis's note never drawn | `theNoteFollowsItsLabelInFaintInk` (faint 0) |
| 10 | the empty strip draws its explanation where `No drills yet` goes | `theEmptyStripDrawsItsTitleOverItsLine` (title ink 0) |
| 12 | the weakest row's `58% of 40 answers` not drawn | `theWeakestRowPrintsItsAccuracy` (words 0) |
| 14 | the drill card's Arabic not drawn | `theTitlesArabicIsDrawn` (0) |
| 17 | the quote's translation not drawn | `theTranslationIsDrawn` (words 0) |
| 19 | a list row's subtitle not drawn | `theSubtitleIsDrawnUnderTheTitle` (words 0, and no subtitle found) |
| 24 | the length row at `.regular` | `theLengthRowIsTheSmallSize` (8pt too high, 124pt wide) |
| v1 | the last retired kind not drawn, not the first | `eachRetiredKindIsOneLine` |
| v2 | `No drills yet` in `inkMuted`, not `ink` | `theEmptyStripDrawsItsTitleOverItsLine` |
| v3 | the weakest row prints the question's name where its accuracy goes | `theWeakestRowPrintsItsAccuracy` |

Gate 2 now holds: all 26 first-pass breaks and the three variants fail a test.

**One nit, not a finding.** `theNoteFollowsItsLabelInFaintInk` checks that the note is drawn in faint ink, not where
it sits, though its name says "follows its label". Where a note sits is `AxisGroup`'s layout, which is d3a's code, and
`AxisGroupTests` does not pin it either. It is outside this unit, so it is only a note for whoever next touches
`AxisGroup`.

**Final states.** Findings 1, 3, 4 and 8 are fixed. Findings 2, 5, 6 and 7 are answered: 2 on the card's *Proof*, 5
under *Leaves for later*, 6 under *Needs the owner*, and 7 as choices on the card. None is open.

### Third pass, after the rebase

*On `162894b`, the branch rebased onto `99391e7`, by a checker that had not seen it before. Status before the first
break: clean. After the last: clean. Logs, diffs and shots are in `$TMPDIR/sprint-d3c-check3/`, which is
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c-check3/`.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **278 tests in 43 suites
passed**, `** TEST SUCCEEDED **`. The unit's ten test files hold 39 of them, as the card says. SarfCore: 250 tests in
51 suites passed (1 known issue). SarfQuiz: 86 tests in 14 suites passed (1 known issue). `git diff 99391e7..HEAD --
ios/Packages web-prototype` is empty.

**Gate 6, the files.** `unit-files.sh` against `99391e7` lists the same 27 files and the one wiring file,
`DesignSystemGallery.swift`: the brief's list. The three commits since the last check touch `RenderedViewBounds.swift`
(a `FUTURE FIX`), `ChartScopeChip.swift` and `PracticeHomeBench.swift` (a comment each), `ChartScopeTests.swift` (one
test and its helper) and the card. d3a's fix round, from `495eb91` to `99391e7`, changes only `ChipRole.borderColor`,
and comments, in the files this unit calls. Every file is under 300 lines, no file name under `ios/` repeats, the
only imports are SwiftUI, Testing and `@testable import Awzan`, and there is no literal colour or hand-drawn shadow.
The card matches the diff: its file table, its 39 tests, and its states table, checked against the code and the shots.

**Screenshots.** All ten again on `162894b` (`shots/`), looked at against `ChartScope.html`, `SetupBar.html`,
`StatStrip.html`, `DrillCard.html`, `bundle.css` and the two screen specs. They match, but for what the card already
puts to the owner: the pills, the sentence-case headings, the quote's smaller Arabic and the taller Arabic lines. On
the amr-alone page the chosen marfūʿ and maʿrūf have a mid-grey dashed border where their neighbours' is faint
(`shots/crop-scope-off-light.png`), so *Needs the owner* 6 says what is drawn. Night uses the night tokens on all five
pages.

#### Gate 2: 17 breaks, 4 caught, 13 not

I chose breaks the first two passes did not make. Each was made alone by `breaks.py`, the full app tests run, and the
file put back with `git checkout`; the tree was clean after each (`breaks/`).

| # | break | caught by |
|---|---|---|
| 1 | `ChartScope` passes `isSelected: chip.isSelected && axis.applies` | `aChosenChipStillShowsItsChoiceWhileItsAxisIsOff` |
| 2 | Tense and Voice swapped in `ChartScope.body`: Iʿrāb hangs under Voice, and Tense comes last | **nothing** |
| 3 | the count's words (`charts in scope`) not drawn | **nothing** |
| 4 | a retired kind's line prints its reason without its label (`only one voice reachable`, no `Voice —`) | **nothing** |
| 5 | the setup bar's heading not drawn | `theCountEndsTheHeadingsLine` |
| 6 | the weakest question's name (`Iʿrāb`) not drawn | **nothing** |
| 7 | each number's words (`day streak`, `this week`, `accuracy`) not drawn | **nothing** |
| 8 | the weakest row's meter at `.heavy` | `theMeterFillsToTheAccuracy` |
| 9 | the drill card's description not drawn | **nothing** |
| 10 | the drill card's reason drawn above Start, not under it | **nothing** |
| 11 | the drill card's kicker not drawn | **nothing** |
| 12 | a list group's hairline after every row but the first: one after the last, none between the first two | **nothing** |
| 13 | a list row's Arabic drawn before its title | **nothing** |
| 14 | the quote's source (`Sūrat Ṭāhā 20:114`) not drawn, only its kind | **nothing** |
| 15 | the setup bar's Start calls nothing (`action: {}`) | **nothing** |
| 16 | the empty strip's explanation not drawn | `theEmptyStripDrawsItsTitleOverItsLine` |
| 17 | only the first live kind drawn (`labels.prefix(1)`) | **nothing** |

#### Findings

1. **High. Gate 2 does not hold: 13 of 17 breaks pass every test (CHECKLIST 25).** The fix round after the first pass
   added one test for each break that got through, and those tests catch exactly those breaks. The same break one
   text or one part over still passes. Twelve of the thirteen change what a student sees:
   - **A text the caller passes is not drawn** (3, 6, 7, 9, 11, 14): the first pass's finding 1 again, for the texts
     it did not name. Each needs the test style the unit already has: the text's colour drawn with it and without it.
   - **A retired kind's label** (4): `eachRetiredKindIsOneLine` checks the line's height and its muted ink, and the
     reason alone fills both. D-38 and the Practice acceptance want the label and the reason printed as given.
   - **Order and place are not pinned** (2, 10, 12, 13, 17). Five tests say more in their names than they check:
     - `iʿrābSitsUnderTenseBehindItsRule` finds the rule, not which axis is above it, so Voice above Iʿrāb passes.
     - `theReasonIsPrintedUnderStart` compares heights only.
     - `aHairlineSitsBetweenRowsOnly` counts hairlines by height, so it cannot tell where they are.
     - `theArabicFollowsTheTitle` compares the title's right edge with all the muted ink, and the subtitle under it is
       muted and longer, so the Arabic can sit anywhere.
     - `liveKindsAreTickedAndNothingIsSaidInWrong` asks only whether any `correct` is drawn, so one tick passes for
       three.

   Break 15 is a tap. No headless test in the app reaches a button's action, and the card says taps were not checked,
   so it is listed, not counted against the unit. Fix: a test for each of the twelve, then the same breaks again.
   **Open.**
   Writer: fixed in `4b202f9` to `473c4e1`: nine new tests, and the five above check what their names say. All twelve
   breaks now fail a test, and so do fourteen of my own one part over (*Proof*). Break 15 is under *Not checked*.
   **Final: fixed.** I made all twelve again on `2788437` with the same replacements, and each fails the tests the
   writer names (*Fourth pass*). I read the five tests named above, and each now checks what its name says; breaks 2,
   10, 12, 13 and 17 fail them. Break 15 is still a tap that no headless test reaches.
2. **Low. `SetupBar.retiredLine` has a doc comment without `Used by:` (CHECKLIST 19).** Every other documented helper
   in the unit's code keeps one. **Open.**
   Writer: fixed in `c81f54c`.
   **Final: fixed.** It names its one caller, the asks panel.
3. **Low. `ListGroup.ruleWidth`'s `CHOICE:` (1pt; no token holds a rule's width) has no row under *Choices to veto*
   (CHECKLIST 22).** **Open.**
   Writer: a row under *Choices to veto*, in the card's commit.
   **Final: fixed.** The row is there, and it matches the `CHOICE:` on `ListGroup.ruleWidth`.
4. **Low. `ChartScopeTests.areaThatDiffers` is a fifth copy of the pixel scan**, in this unit's own file, but
   `FUTURE FIX, one pixel scan` and *Leaves for later* name only four (`bounds`, `area`, `span`, `longestRun`)
   (CHECKLIST 23). **Open.**
   Writer: fixed in `f752c08`. The scan is `RenderedView.difference(from:)` in its own file, and both `FUTURE FIX`
   comments and *Leaves for later* name all five.
   **Final: fixed.** `areaThatDiffers` is gone. The two `FUTURE FIX, one pixel scan` comments, in
   `RenderedViewBounds` and `RenderedViewDifference`, and *Leaves for later* name the same five scans. No sixth copy
   is in `AwzanTests`.

**Earlier findings.** Their final states hold after the rebase, with one change. Finding 6 ("choice kept" not visible)
no longer describes the screen: d3a's fix keeps a disabled chosen chip's `select` border, so the choice is drawn, and
*Needs the owner* 6 asks how strongly. Finding 2 is still true under the new ids: `PracticeHomeBenchTests` fails on
`94c6835`, `ccf6c33`, `9404362` and `2453ff6` as committed, as *Proof* says.

**Checklist items checked:** 1, 2, 4, 8 (finding 4), 11, 12, 13, 16, 17 (no `Codable`; the five gallery ids are
pinned), 18, 19 (finding 2), 20 (no decision ids, slice numbers, doc references or "the JS"), 21, 22 (finding 3; every
other `CHOICE:` has its row), 23 (finding 4), 24, 25 (finding 1), 26 to 31. Items 3, 5, 6, 7, 9, 10, 14 and 15 don't
apply to display-only components with no JS twin.

**Against the spec and the JS.** The bench's retired-kind labels and reasons are `parse-axes.js`'s word for word, and
the nothing line is the classic Practice's `Nothing — widen the selection`. The components draw every state that
`03-practice.md` (anatomy, D-38, D-39, acceptance) and `01-home.md` (anatomy, states, acceptance) give them; the
screens' own parts are under *Leaves for later*. Every Arabic run beside English is isolated, and each Arabic title
sits in its own slot.

**Not checked:** the rebased commits one by one; any Dynamic Type size on a screenshot; VoiceOver.

### Fourth pass

*On `2788437`, after the fix commits `f752c08` to `2788437`. Status before the first break: clean. After the last:
clean. Logs, diffs and the break script are in `$TMPDIR/sprint-d3c-check4/`, which is
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c-check4/`.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **287 tests in 43 suites
passed**, `** TEST SUCCEEDED **`. The unit's ten test files hold 48 of them, nine more than on the third pass, as the
card says. SarfCore: 250 tests in 51 suites passed (1 known issue). SarfQuiz: 86 tests in 14 suites passed (1 known
issue). `git diff 99391e7..HEAD -- ios/Packages web-prototype` is empty.

**Gate 6, the files.** `unit-files.sh` against `99391e7` lists 28 files and the one wiring file,
`DesignSystemGallery.swift`. The new file is `AwzanTests/RenderedViewDifference.swift`, in a folder the brief names,
and it is in the card's file table. The fix commits touch seven test suites, the two `RenderedView` helpers, one doc
comment in `SetupBar.swift`, and the card. Each ends with the attribution line. Every file is under 300 lines, no file
name under `ios/` repeats, and the new lines hold no decision ids, slice numbers or doc references. No component draws
differently (`git diff 12f0912..HEAD -- ios/Awzan` is one doc comment), so the third pass's screenshots stand, and I did
not take them again.

#### Gate 2: 31 breaks, 27 caught, 4 not

Each break was made alone by `breaks.py`, the full app tests run, and the file put back with `git checkout`. The tree
was clean after each one (`breaks/`).

**The third pass's twelve visible breaks, made again with the same replacements.** Each one now fails:

| # | break | caught by |
|---|---|---|
| 2 | Tense and Voice swapped | `iʿrābSitsUnderTenseBehindItsRule`, `voiceItsHintAndTheCountFollowIʿrāb` |
| 3 | the count's words not drawn | `voiceItsHintAndTheCountFollowIʿrāb` |
| 4 | a retired kind's reason without its label | `eachRetiredKindPrintsItsLabelThenItsReason`, `SetupBarTests.itsPartsReadDownInOrder` |
| 6 | the weakest question's name not drawn | `theWeakestRowReadsHeadingQuestionThenMeter` |
| 7 | each number's words not drawn | `eachNumberStandsOverItsWordsInItsOwnColumn` |
| 9 | the drill card's description not drawn | `DrillCardTests.itsPartsReadDownInOrder` |
| 10 | the drill card's reason above Start | `theReasonIsPrintedUnderStart` |
| 11 | the drill card's kicker not drawn | `DrillCardTests.itsPartsReadDownInOrder` |
| 12 | a hairline after every row but the first | `aHairlineSitsBetweenRowsOnly` |
| 13 | a list row's Arabic before its title | `theArabicFollowsTheTitle` |
| 14 | the quote's source not drawn | `itsLinesReadArabicTranslationThenSource`, `theSourceIsDrawnAfterItsKind` |
| 17 | only the first live kind drawn | `eachLiveKindIsTickedAndNothingIsSaidInWrong`, `everyLiveKindIsDrawnInTheOrderGiven` |

**Nineteen new breaks**, each one part away from every break made so far, the writer's fourteen included:

| # | break | caught by |
|---|---|---|
| N1 | Iʿrāb drawn at the top level, with no rule | `iʿrābSitsUnderTenseBehindItsRule`, `voiceItsHintAndTheCountFollowIʿrāb` |
| N2 | each axis's note and hint swapped | `theNoteFollowsItsLabelInFaintInk`, `theHintIsALineUnderVoice`, `voiceItsHintAndTheCountFollowIʿrāb`, `theCountClosesTheStack` |
| N3 | each axis's chips in reverse order | `everyChipIsDrawnInTheOrderGiven` |
| N4 | the chart scope's count not drawn, only its words | `voiceItsHintAndTheCountFollowIʿrāb`, `theCountClosesTheStack` |
| N5 | the setup bar's count words (`words`) not drawn | `theCountEndsTheHeadingsLine` |
| N6 | the hairline above the length row not drawn | `SetupBarTests.itsPartsReadDownInOrder` |
| N7 | the nothing line not drawn | `eachLiveKindIsTickedAndNothingIsSaidInWrong`, `SetupBarTests.itsPartsReadDownInOrder` |
| N8 | a retired kind's label not in semibold | **nothing** |
| N9 | the live kinds in reverse order | `everyLiveKindIsDrawnInTheOrderGiven` |
| N10 | the stat numbers not drawn, only their words | `eachNumberStandsOverItsWordsInItsOwnColumn`, `theWeakestRowReadsHeadingQuestionThenMeter` |
| N11 | the hairline over the weakest row not drawn | **nothing** |
| N12 | the weakest row's meter above the question's name | `theWeakestRowReadsHeadingQuestionThenMeter` |
| N13 | the empty strip's explanation above its title | `theEmptyStripDrawsItsTitleOverItsLine` |
| N14 | the drill card's two pills stacked, not side by side | `DrillCardTests.itsPartsReadDownInOrder` |
| N15 | the drill card's kicker under its title | `DrillCardTests.itsPartsReadDownInOrder` |
| N16 | the quote's translation drawn without its quotation marks | **nothing** |
| N17 | the quote's Arabic not drawn | `itsLinesAreCentred`, `itsLinesReadArabicTranslationThenSource` |
| N18 | a list row's subtitle above its title | `theSubtitleIsDrawnUnderTheTitle` |
| N19 | the list's hairline inset 16pt from the left, not across the row | **nothing** |

#### Findings

5. **Medium. Gate 2 still does not hold: 4 of 19 new breaks pass every test (CHECKLIST 25).** The fix round closed
   the gap the third pass named. Every text a caller passes, and the order of every part, is now pinned, and 15 of
   the 19 new breaks fail a test. The four that pass are details no test looks at:
   - **N11, the strip's hairline over the weakest row.** The states table lists it. No `StatStrip` test looks for
     `line` there, and the card's border is also `line`, so finding the colour anywhere proves nothing.
   - **N16, the quote's curly quotation marks.** `theTranslationIsBetweenCurlyQuotationMarks` tests
     `Quote.quotation(_:)` alone, not that the body calls it, so its name says more than it checks.
     `theTranslationIsDrawn` compares a translation with an empty one, and under the break neither has marks.
   - **N19, the list's hairline across the row's full width**, a `CHOICE:` with its row on the card.
     `aHairlineSitsBetweenRowsOnly` reads one pixel 300pt in, so a hairline inset at the left still passes.
   - **N8, a retired kind's label in semibold.** The card says this was checked on the screenshot.
     `eachRetiredKindPrintsItsLabelThenItsReason` wants more than 40 square points of label ink, out of about 80, and
     a regular-weight label still has more than 40.

   Each needs one small test in the style the unit already uses. For N11, a `line` pixel between the numbers and
   the weakest row's heading. For N16, the quote drawn as it is, and again with the marks gone. For N19, a `line`
   pixel near the left end of the hairline. For N8, the label's ink against the same label at regular weight.
   **Open.**
   Writer: fixed in `a149b3d` to `f9bb470`: three new tests, and `theTranslationIsBetweenCurlyQuotationMarks` now
   draws the marks. All four breaks now fail a test, and so do four of my own one part over (*Proof*).
   **Final: fixed.** I made all four again on `4078684` with the same replacements, and each fails its new test and
   no other (*Fifth pass*). Two of three new breaks one part over still pass: finding 6.

**A nit, not counted.** The new fixture builders in `ChartScopeTests` (`tense`, `mood`, `voice`, `amrHint`) have doc
comments without `Used by:`. Every test in the suite uses them, and fixtures elsewhere in `AwzanTests`
(`DesignSystemGalleryTests.shown`, `SettingsTests.onDisk`) are written the same way, so this is the house style for
tests, not a finding.

**Final states.** Findings 1 to 4 of the third pass are fixed. Finding 5 is open. The first two passes' findings keep
their final states: 1, 3, 4 and 8 fixed; 2, 5, 6 and 7 answered.

**Checklist items checked**, on the fix commits' diff: 11, 12, 18, 19 (finding 2, and the nit), 20, 21, 22 (finding
3; `difference(from:)`'s `CHOICE:` has its row), 23 (finding 4), 24, 25 (findings 1 and 5), 26 to 31. No component
draws differently, so items 1, 2, 4, 13, 16 and 17 stand as the third pass found them. Items 3, 5 to 10, 14 and 15
don't apply to display-only components with no JS twin.

**Not checked:** the eight fix commits one by one (only the tip was built and tested, as the card says); screenshots,
since no component draws differently; VoiceOver; Dynamic Type.

### Fifth pass

*On `4078684`, after the fix commits `a149b3d` to `f9bb470`. Status before the first break: clean. After each break
and after the last: clean. Logs, diffs and the break script are in `$TMPDIR/sprint-d3c-check5/`, which is
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c-check5/`.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **290 tests in 43 suites
passed**, `** TEST SUCCEEDED **`. The unit's ten test files hold 51 of them, three more than on the fourth pass, as
the card says. SarfCore: 250 tests in 51 suites passed (1 known issue). SarfQuiz: 86 tests in 14 suites passed (1
known issue). `git diff 99391e7..HEAD -- ios/Packages web-prototype` is empty.

**Gate 6, the files.** `unit-files.sh` against `99391e7` lists 29 files and the one wiring file. The new file is
`AwzanTests/RenderedViewSwatch.swift`, in the card's file table. The fix commits touch four test suites, the new
helper and the card; `git diff ebfe95d..HEAD -- ios/Awzan` is empty, so no component draws differently and the
screenshots stand. Each commit ends with the attribution line. Every file is under 300 lines, and the new lines hold
no decision ids, slice numbers or doc references. The swatch's `Used by:` names its two callers, and only those. The
new `CHOICE:` in `aRetiredKindsLabelIsSemibold` has its row under *Choices to veto*. The card's measurements hold:
under N8 the label measured 66.8 square points, against 78.8 for semibold and 66.8 for the caption's weight.

#### Gate 2: 7 breaks, 5 caught, 2 not

Each break was made alone by `breaks.py`, the full app tests run, and the file put back with `git checkout`.

| # | break | caught by |
|---|---|---|
| N8 | a retired kind's label not in semibold | `aRetiredKindsLabelIsSemibold` |
| N11 | the hairline over the weakest row not drawn | `aHairlinePartsTheNumbersFromTheWeakestRow` |
| N16 | the quote's translation drawn without its quotation marks | `theTranslationIsBetweenCurlyQuotationMarks` |
| N19 | the list's hairline inset 16pt from the left | `eachHairlineRunsTheRowsFullWidth` |
| V1 | a retired kind's reason in semibold too, so the label is no heavier than it | **nothing**. Writer, since `b06789b`: `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot` |
| V2 | the hairline over the weakest row inset 16pt at each side | `aHairlinePartsTheNumbersFromTheWeakestRow` |
| V3 | the quote's body puts straight marks round the translation (`"\(translation)"`), not `Quote.quotation`'s curly ones | **nothing**. Writer, since `d7b0a5b`: `theTranslationIsBetweenCurlyQuotationMarks` |

V1 to V3 are one part over from the four above and from the writer's F1 to F4.

#### Findings

6. **Medium. Gate 2 still does not hold: 2 of 3 new breaks pass every test (CHECKLIST 25).** Both are a test whose
   name or doc comment says more than it checks.
   - **V1.** `aRetiredKindsLabelIsSemibold` says the label is *heavier than its reason*, but it measures the label
     alone, drawn with an empty reason. A whole line in semibold passes it, and `eachRetiredKindIsOneLine` only wants
     more than 150 square points of reason ink, which a heavier reason has.
   - **V3.** `theTranslationIsBetweenCurlyQuotationMarks` checks that `Quote.quotation` returns curly marks, and that
     the body draws a mark on each side. A body that writes its own straight marks passes both parts.

   Each needs one small extension in the style the unit already uses. For V1, the reason's ink against the same
   reason drawn by the test in the caption's weight and in semibold, as the label's is judged. For V3, the marks the
   body draws against the same two marks drawn by the test curly and straight. **Open.**
   Writer: fixed in `b06789b` (V1, the test renamed `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`) and `d7b0a5b`
   (V3). Each judges the drawn ink within half the gap between the two drawings, so it is nearer the one wanted and a
   third weight or mark fails too. Both breaks now fail their test and only it, and so do two of my own one part over,
   a bold label and guillemets (*Proof*).
   **Final: fixed.** I made V1 and V3 again on `615f308` with the same replacements, and each fails its extended test
   and no other, by the writer's numbers (*Sixth pass*). Three new breaks one part over still pass: finding 7.

**Final states.** Finding 5 is fixed. Finding 6 is open. The third pass's findings 1 to 4 stay fixed, and the first
two passes' findings keep their final states: 1, 3, 4 and 8 fixed; 2, 5, 6 and 7 answered.

**Checklist items checked**, on the fix commits' diff: 11, 12, 18, 19, 20, 21, 22, 24, 25 (findings 5 and 6), 26 to
31. No component draws differently, so items 1, 2, 4, 13, 16 and 17 stand as the third pass found them. Items 3, 5 to
10, 14 and 15 don't apply to display-only components with no JS twin.

**Not checked:** the six fix commits one by one (only the tip was built and tested); the writer's F1 to F4, which I
did not make again; screenshots, since no component draws differently; VoiceOver; Dynamic Type.

### Sixth pass

*On `615f308`, after the fix commits `b06789b` and `d7b0a5b`. Status before the first break: clean. After each break
and after the last: clean. Logs, diffs and the break script are in `$TMPDIR/sprint-d3c-check6/`, which is
`/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-d3c-check6/`.*

**Gates re-run.** App tests (`agent-app-test.sh`, `-collect-test-diagnostics never`): **290 tests in 43 suites
passed**, `** TEST SUCCEEDED **`, as the card says: one test renamed, none added. I did not run SarfCore or SarfQuiz
again: `git diff 99391e7..HEAD -- ios/Packages web-prototype` is still empty.

**Gate 6, the files.** `unit-files.sh` against `99391e7` lists the same 29 files and the one wiring file as the fifth
pass: the brief's list and the card's file table. The three commits touch `SetupBarTests.swift`, `QuoteTests.swift`
and the card, one file each, and each ends with the attribution line. `git diff b1449cb..HEAD -- ios/Awzan` is empty,
so no component draws differently and the screenshots stand. Both test files are under 200 lines, and each one's first
line now says what it checks.

**The two tests.**
- **Names and doc comments.** `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot` checks what its name says, and a little
  more: the reason must be in the caption's own weight, which its doc comment says. `theTranslationIsBetweenCurlyQuotationMarks`
  checks that `quotation` returns curly marks, that the body draws a mark on each side between the Arabic and the
  source, and that the drawn marks have the curly pair's ink. Its `CHOICE:` says more than that: *"the marks' shape is
  judged by their ink"*. Ink tells how much is drawn, not the shape, and a reversed pair has the same ink (W4,
  finding 7).
- **The `CHOICE:` comments are real.** A fixed amount of ink, "only nearer" and pixel by pixel are each a working
  alternative. One row under *Choices to veto* covers both comments.
- **The half-gap rule is sound.** On the side of the other drawing it is the same as "nearer". On the far side it fails
  anything a whole weight or a whole mark away: a regular reason (W1), and the writer's bold label and guillemets. It
  does not fail code that is fine. On clean code each measure equals its reference exactly (label 78.8, reason 285.7,
  marks 73.6), because the test draws its references in the same font and at the same pixel phase. A new font moves
  both sides alike, and the setup bar test fails loudly if semibold and the caption's weight ever draw the same. Two
  probes moved the quote's translation and each retired line half a point, the worst pixel phase at 3x, and both tests
  still pass, the quote's band of 4.1 square points included (P1, P2).
- **One coupling, not a finding.** Each test draws its references in the component's own style (`caption`, `reading`,
  `inkMuted`). If the owner answers *Needs the owner* 3 with a new style for the reason or the translation, the
  references must change with it. The failure prints its numbers, so the cause shows.

#### Gate 2: 8 breaks, 5 caught, 3 not

Each break was made alone by `breaks.py`, the full app tests run, and the file put back with `git checkout`.

| # | break | caught by |
|---|---|---|
| V1 | a retired kind's reason in semibold too | `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`: the reason 52.7 off, half the gap 26.3 |
| V3 | the quote's body puts straight marks round the translation | `theTranslationIsBetweenCurlyQuotationMarks`: the marks 8.2 off, half the gap 4.1 |
| W1 | a retired kind's reason in regular (400), lighter than the caption's 500 | `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`: 229.1 against 285.7 |
| W2 | the label's and the reason's weights swapped | `aRetiredKindsLabelIsSemiboldAndItsReasonIsNot`: the label 12.0 off (half the gap 6.0), the reason 52.7 |
| W3 | the quote's body draws only the opening curly mark | `theTranslationIsBetweenCurlyQuotationMarks`: the marks do not straddle the middle; ink 17.2 against 73.6 |
| W4 | the quote's body draws the curly marks reversed, `”…“` | **nothing** |
| W5 | the retired line's em dash drawn as a hyphen | **nothing** |
| W6 | the quote's source line's middle dot drawn as a hyphen | **nothing** |

V1 and V3 are the fifth pass's, with the same replacements. W1 to W6 are one part over from them. A reason in medium
weight is not a break: the caption's own weight is 500, so it draws what is built. W1 is the regular weight instead.

Two probes, which change nothing a reader would see, to learn whether the half-gap rule fails code that is fine:

| # | probe | result |
|---|---|---|
| P1 | the quote's translation moved 0.5pt right | every test passes |
| P2 | each retired line moved 0.5pt right | every test passes |

#### Findings

7. **Medium. Gate 2 still does not hold: 3 of 6 new breaks pass every test (CHECKLIST 25).** Finding 6's two breaks
   fail now, and so do three one part over. The three that pass are punctuation a component writes itself:
   - **W4, the marks reversed.** `”` is `“` turned round, so a reversed pair has the curly pair's ink and passes the
     half-gap rule. The test's `CHOICE:` says the marks' shape is judged by their ink. Only how much ink is judged. No
     amount of ink can tell a mark's direction. The test needs where the ink sits. One way: compare the two marks the
     quote draws with the same pair the test draws, pixel by pixel. In the writer's calibration log the two differences
     have the same x, width and height, and only y differs, by a whole 67pt. Another way: check which half of each
     mark holds more ink.
   - **W5 and W6, the separators.** No test looks at the em dash between a retired kind's label and its reason, or at
     the middle dot between the source's kind and the source. The design draws both (`SetupBar.html`: `<b>Voice</b> —
     only one voice reachable`; `Quote`'s `CHOICE:` names the dot). The unit's own style catches each: the
     separator's ink against the same separator drawn by the test, and against a hyphen.

   These three are every glyph the unit's components write themselves (`Quote.swift` 49 and 68, `SetupBar.swift`
   148), so one more round of tests covers the whole class. **Open.**

**Final states.** Finding 6 is fixed. Finding 7 is open. Finding 5 stays fixed, the third pass's findings 1 to 4
stay fixed, and the first two passes' findings keep their final states: 1, 3, 4 and 8 fixed; 2, 5, 6 and 7 answered.

**Checklist items checked**, on the fix commits' diff: 11, 18, 19, 20, 21, 22 (the two new `CHOICE:` comments and
their row; the quote's says more than its test checks: finding 7), 24, 25 (finding 7), 26 to 31. No component draws
differently, so items 1, 2, 4, 12, 13, 16 and 17 stand as the third pass found them. Items 3, 5 to 10, 14 and 15 don't
apply to display-only components with no JS twin.

**Not checked:** the writer's G1 (a bold label) and G2 (guillemets), which I did not make again; `b06789b` alone; the
SarfCore and SarfQuiz suites, since no package file changed; screenshots, since no component draws differently;
VoiceOver; Dynamic Type.

## Wiring

One `wiring: d3c` commit (`4e855f8`):

```diff
@@ -18,6 +18,11 @@ struct DesignSystemGallery: View {
         GalleryBench(id: "answer-chips", title: "Answer chips · axis groups") { AnswerBench.chips },
         GalleryBench(id: "parse-axes", title: "The parse card") { AnswerBench.parseCard },
         GalleryBench(id: "typed-answer", title: "The typed answer") { AnswerBench.typedAnswer },
+        GalleryBench(id: "chart-scope", title: "Practice · chart scope") { PracticeHomeBench.chartScopePage },
+        GalleryBench(id: "setup-bar", title: "Practice · setup bar") { PracticeHomeBench.setupBarPage },
+        GalleryBench(id: "stat-strip", title: "Home · stat strip") { PracticeHomeBench.statStripPage },
+        GalleryBench(id: "drill-card", title: "Home · drill cards") { PracticeHomeBench.drillCardPage },
+        GalleryBench(id: "list-and-quote", title: "Home · list and quote") { PracticeHomeBench.listAndQuotePage },
     ]
```

## Leaves for later

- **The Practice screen** makes the three `ChartScopeAxis` values from its draft each time it draws: Iʿrāb applies only
  with the muḍāriʿ in the draft (its note then `of the muḍāriʿ`, else `needs the muḍāriʿ`), Voice not with the amr
  alone (with the hint). It words the counts (`N of 9`; `≈ N words` for Parse the word, `questions` for the rest;
  `Nothing` · `in scope`), and builds `SetupBarAsks` and the retired kinds from the rule registry, printed as given.
  It pins the bar above the tab bar.
- **The Home screen** makes the strip's two states, the weakest row only past about 20 answers (D-48), and records
  Q-08 (accuracy mixes recognition and production) as an `ACCEPTED TRADE-OFF:` in its model. Q-04 (*Drill it*) and
  Q-05 (the hero's kicker) are still open; the drill card's Start reason is for a preset that cannot build.
- `FUTURE FIX, Tables' result rows` (`ListGroup`): swap `VerbResultsSection`'s private row and box for `ListGroup` once
  `ListRow` can lead with an Arabic title.
- `FUTURE FIX, one pixel scan` (`RenderedViewBounds`, `RenderedViewDifference`): d3a's `RenderedView.span(of:)` is
  this unit's `bounds(of:)`'s left and right, and `area(of:)`, `longestRun(of:)` and this unit's `difference(from:)`
  repeat the same scan. One scan should serve all five; three of the files are d3a's, not on this unit's list.
- **`Used by:` lines for the merge to bring up to date.** The shared parts this unit builds on still name only their
  old callers, and their files are not on this unit's list: `Pill` (now `SetupBar`, `DrillCard`), `Meter`
  (`StatStrip`), `Hint` (`DrillCard`), `SectionLabel` (`SetupBar`, `StatStrip`), `SegmentedRow` (`SetupBar`), `Chip`
  (`ChartScope`), `FlowLayout` (`SetupBar`, `DrillCard`), `AxisStack` and `AxisGroup` (`ChartScope`),
  `MidadButtonStyle.midadPrimary` (`SetupBar`, `DrillCard`), and in the tests `RenderedView` (`ScreenTitleTests`,
  `ChartScopeTests`, `SetupBarTests`, `StatStripTests`, `DrillCardTests`, `QuoteTests`, `ListRowTests`,
  `ListGroupTests`) and `RenderedView.area(of:)` (the same, but for `ListGroupTests`).
- The open items this unit meets again, already named: `FUTURE FIX, Arabic line height` (rows and the drill card's
  title are taller than the design) and `FUTURE FIX, segment accessibility label` (`∞` is read as "infinity").
