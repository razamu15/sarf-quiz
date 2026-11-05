# d3b · the quiz components

*Branch `u/d3b` · base `2742c56` · kind: Component · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **The scrim has no colour token, so `FullTablePeek` holds the one literal colour outside the tokens.** The design dims
   the quiz with black at 14% (`#00000024`) in both themes. No token is dark in both themes (`ink` is light in
   Night), so borrowing one would light the quiz up in Night instead of dimming it. The code says
   `Color.black.opacity(0.14)` under `FUTURE FIX, scrim token`. A `scrim` colour in `tokens.json`, generated like the
   rest, closes it. `generate-tokens.mjs` is yours.
2. **Ten type sizes the quiz components use have no token** (the token files are generated). Each borrows the
   nearest style, under a `CHOICE:`:

   | where | design | uses |
   |---|---|---|
   | the compact word | 42/74 | `arabicDisplay` 40/70 (Appendix B's default) |
   | the compact meaning | 21/28 italic | `reading` 19/26 |
   | a tip | 14/21 | `body` 15/22 |
   | the diff's label | 12/600 | `caption` 12/500 |
   | the endless score | 14/600 | `label` 13/600 |
   | the grid's column head, Arabic | 17/26 | `arabicLabel` 19/30 |
   | the grid's pronoun | 15/22 | `arabicLabel` 19/30 |
   | the diff's note | 13/500 | `caption` 12/500 |
   | the grid's column head, English | 11/14 | `caption` 12/16 |
   | the peek's heading | 15/22 at 500 | `body` 15/22 at 400 |

   The last two make the grid about a fifth taller than the mock. The full chart still fits the peek on an
   iPhone 17 Pro (it was not checked on a smaller phone).
3. **Arabic inside English prose doubles the line height.** `RunningText` sets each Arabic run in Scheherazade at
   `arabicBody`'s 21pt, as the design does, but a line takes the font's own height (about 43pt), not the design's
   26. So the answer sheet's explanation and tips run about twice as tall per line as the mock, and the parse-miss
   sheet is about 560pt high, not about 400. This has the same cause as d3-0's *Needs the owner* 6, which is in
   `TypeStyle`, not my file. It makes the parse card's collapse-and-scroll rule matter more on a phone.
4. **The *Full table* button is the small outlined button, not the design's capsule.** The design draws it as a 34pt
   capsule with a muted 13pt label. Its own rule says a capsule is for read-only pills only. I used `.midadSmall`
   (36pt, `radiusSm`, ink, 17/600), the one small-button look. It reads heavier than the mock (screenshot
   `quiz-sheet-light.png`). Keep it, or have `MidadButtonStyle` (not my file) gain a quieter small look.
5. **The quiz bench is ten gallery pages, not one.** Every state of these six components is several screens tall,
   and a gallery screenshot shows one screen. So the bench file makes ten `GalleryBench`es. The wiring line adds them
   all after the array: `] + QuizComponentsBench.benches`. That is still one line, but it no longer lists each bench
   in the array literal as the comment there asks. Instead, three lines in the array (fewer, longer pages that get
   cut off), or a bench that scrolls (`agent-gallery-shot.sh` can't scroll; its own `FUTURE FIX` says so).
6. **Three files outside my list need a change for fixes this unit leaves.** Each is a `FUTURE FIX` (see *Leaves for
   later*): `TypeStyle` (a run's font), `FlowLayout` (an alignment, for centred pills) and `ParadigmList` (a hit
   outline and an empty cell, so the peek can fall back to it at the largest text).
7. **`Used by:` lines in files outside my list are now out of date**, because these components use them. None is
   mine to edit:

   | file | says | now also |
   |---|---|---|
   | `VerdictMark.swift`, the type and `image(size:)` | AnswerState, SectionLabel, Pill, AnswerStateSwatch | `QuizBar` (the endless score), `AnswerSheet` (the verdict), `AnswerDiff` (the labels) |
   | `MidadShadow.swift`, `.midadShadow(_:in:)` | the gallery's shadow section | `PromptCard`, `SheetSurface` |
   | `RootTiles.swift`, its header | "later the quiz and meaning cards" | `PromptCard` |
   | `Pill.swift` | "Built for the prompt card's recipe" | `PromptCard` |
   | `FlowLayout.swift`, its header | "later Practice's chip rows" | `PromptCard`'s pills |
   | `SignText.swift` | "Built for … the typed-answer diff" | `AnswerDiff` |
   | `AwzanTests/RenderedView.swift` | SegmentedRowTests, SectionLabelTests, PillTests | this unit's drawing tests |

## What it is

The six components the quiz screen is drawn from. `PromptCard` is the card the question is about. `QuizBar` shows
where you are. `AnswerSheet` is the feedback that docks to the bottom. `AnswerDiff` is a typed miss. `ParadigmGrid`
is the chart at a glance. `FullTablePeek` lays that grid over the quiz. Two shared pieces sit under them.
`RunningText` sets English prose with every Arabic run isolated and in the Arabic face. `SheetSurface` is the
raised bottom panel the sheet and the peek share. Every component takes plain strings, numbers and closures. Each
one's logic (ticks, layout rows, marked clusters, readings, tips, Arabic runs) is a small pure function with tests.

## Picture

```
 PromptCard(_ PromptCardContent, size: PromptCardSize)          no sign on it, ever
   .word(text, gloss) · .spec(radicals, gloss, pills) · .meaning(reading, radicals)
   .derivedRequest(verb, gloss, pills) · .derivedWord(text, gloss)
   PromptCardSize .full / .compact ── wordStyle hero→display · meaningStyle → reading · padding
   └ uses RootTiles (.large, .small), Pill ◄── PromptPill(english, arabic?), FlowLayout

 QuizBar(_ QuizBarProgress, quitLabel:, onQuit:)
   .fixedLength(now, total, count) ── QuizBarTick.ticks(now:total:) → done · now · upcoming (ink · lineStrong · fill)
   .endless(right, wrong, endLabel, onEnd) ── VerdictMark ✓ n ✕ n, Button .midadSmall

 AnswerSheet(verdict: VerdictMark, verdictWord, verdictNote?, readings: [String], fullTable: AnswerSheetButton?,
             diff: AnswerDiff?, explanation, tips: [String], continueButton: AnswerSheetButton)
   readingLine(_:) → "“a” · “b”" or nil      drawnTips(_:) → [AnswerSheetTip] (lightbulb on the first; ≤ 2)
   └ SheetSurface { head · diff · RunningText(explanation) · tips · Button .midadPrimary }

 AnswerDiff(typed, typedLabel, expected, expectedLabel, divergeAt: Int?, note: String?)
   markedClusters(divergeAt:) → [i] or [] ──► SignText(…, marking:, .lettersOnTint) on both lines

 FullTablePeek(citation, chartLabel, layout, cells, columnHeads, backLabel, onBack)
   scrim (tap = back) · SheetSurface { RunningText(heading) · ParadigmGrid · Button .midadPrimary }
                                           │
 ParadigmGrid(_ ParadigmGridLayout, cells: [ParadigmGridCell], columnHeads: [ParadigmGridColumnHead])
   ParadigmGridLayout .fullChart (14) / .command (6) ── rows: [ParadigmGridRow(columnSpans, opensPerson)]
   cellIndicesByRow · reachesLastColumn(cell:) · fill(of:) hit → selectSoft, no word → ground, else raised

 RunningText(_ text, style:, arabicStyle:, arabicInk:) ── runs(of:) → [RunningTextRun]   (the design's AR_RUN)

 QuizComponentsBench(page:) ── .benches: ten GalleryBench ──► DesignSystemGallery.benches (wiring)
```

## Builds on

From d3-0: `VerdictMark`, `SignText` with `SignStyle.lettersOnTint` and `SignText.runs(of:marking:)`, `Pill`,
`.midadSmall`. From before: `.midadPrimary`, `RootTiles`, `FlowLayout`, `MidadShadow` (`.raised`, `.sheet`) and
`.midadShadow(_:in:)`, the `Midad` colours, spacing and radii, `TypeStyle` and `.typeStyle(_:)`, `bidiIsolated`,
`GalleryBench`, `DesignSystemGallery.Page`, and in the tests `RenderedView`. `AnswerState` and `Hint` are not used
here: the states belong to D3a's options and chips.

## Files

| file | owns | used by |
|---|---|---|
| `Components/RunningText.swift` | `RunningText`, `RunningTextRun`, `runs(of:)`, `attributed` | `AnswerSheet`, `AnswerDiff`, `FullTablePeek`, the bench's captions |
| `Components/PromptCard.swift` | `PromptCard`, `PromptCardContent`, `PromptCardSize`, `PromptPill` | the bench; next the quiz's prompt section |
| `Components/QuizBar.swift` | `QuizBar`, `QuizBarProgress`, `QuizBarTick` | the bench, the peek page's stand-in; next the quiz screen |
| `Components/AnswerDiff.swift` | `AnswerDiff`, `markedClusters(divergeAt:)` | `AnswerSheet`'s diff slot, the bench |
| `Components/SheetSurface.swift` | `SheetSurface`: the raised bottom panel, its shadow and grab bar | `AnswerSheet`, `FullTablePeek` |
| `Components/AnswerSheet.swift` | `AnswerSheet`, `AnswerSheetButton`, `AnswerSheetTip`, `readingLine(_:)`, `drawnTips(_:)` | the bench; next the quiz screen's bottom inset |
| `Components/ParadigmGrid.swift` | `ParadigmGrid`, `ParadigmGridCell`, `ParadigmGridColumnHead`, `ParadigmGridLayout`, `ParadigmGridRow`, `fill(of:)` | `FullTablePeek`, the bench |
| `Components/FullTablePeek.swift` | `FullTablePeek`, `heading(citation:chartLabel:)` | the bench; next the quiz screen's *Full table* |
| `Gallery/QuizComponentsBench.swift` | the ten `quiz-*` pages and their samples | `DesignSystemGallery.benches` |
| `DesignSystemGallery.swift` *(wiring)* | one line | the gallery |
| `AwzanTests/RunningTextTests.swift` | where the Arabic runs are; each drawn isolated (FSI … PDI), in the Arabic ink and at the Arabic style's size | app tests |
| `AwzanTests/PromptCardTests.swift` | the two sizes, and the body drawing the word and the meaning smaller at `.compact`; the derived request's verb at display size at both; the spec card's large tiles against the meaning card's small ones; no sign on any layout | app tests |
| `AwzanTests/QuizBarTickTests.swift` | the ticks and their fills | app tests |
| `AwzanTests/QuizBarTests.swift` | what a fixed and an endless bar draw: each tick in its fill, left to right, the count, no right or wrong; the score's counts by colour; the height | app tests |
| `AwzanTests/AnswerDiffTests.swift` | the marked cluster on both lines; the sign, its tint, which line each mark labels, and each label's word in its mark's colour | app tests |
| `AwzanTests/AnswerSheetTests.swift` | the readings line, the tips, one lightbulb drawn for two tips, the verdict's mark and colour, a given *Full table* drawn, the diff slot | app tests |
| `AwzanTests/ParadigmGridLayoutTests.swift` | each layout's rows, spans, person rules and cell places | app tests |
| `AwzanTests/ParadigmGridTests.swift` | a cell's fill; the singular column and its head on the right; نَحْنُ across the two left columns; a `lineStrong` rule at each new person, none in the command; a `line` hairline between columns; an empty cell's dash in `ink`; the hit drawn tinted and outlined, never red | app tests |
| `AwzanTests/FullTablePeekTests.swift` | the heading; the scrim answers a tap | app tests |
| `AwzanTests/QuizComponentsBenchTests.swift` | the ten page names, pinned | app tests |
| `AwzanTests/PixelShare.swift` | `RenderedView.share(of:)`, `share(of:in:)` and `points(of:)`: how much of a drawing, or of one part of it, is one colour | `ParadigmGridTests`, `QuizBarTests`, `AnswerDiffTests`, `AnswerSheetTests`, `PromptCardTests` |

All paths under `ios/Awzan/DesignSystem/` unless they say `AwzanTests`. Every file is under 310 lines (`ParadigmGrid.swift`
is the longest, at 304, after this round's doc lines).

## Read these first

- `ParadigmGridLayout.rows`: the whole grid as a table, a row per person with its pronouns in a comment, `[1, 2]`
  for أَنَا and نَحْنُ, and `opensPerson` on rows 3 and 5. The view only reads it.
- `RunningText.runs(of:)`: the design's `AR_RUN` pattern, matched scalar by scalar so a letter and its ḥaraka both
  count. Everything that mixes English and Arabic in these components goes through it.
- `PromptCard.body`: the exhaustive switch over `PromptCardContent`, with `.word` and `.derivedWord` sharing one
  layout, and `PromptCardSize` the only thing that changes after grading.
- `AnswerSheet.init` and `drawnTips(_:)`: every block's absence is an explicit `nil` or `[]`, and a third tip stops
  the app.
- `QuizBarTick.ticks(now:total:)`: done, now and upcoming by place, and the fills, none of them `correct` or `wrong`.

## For this kind of unit

| component | init | every state it draws |
|---|---|---|
| `PromptCard` | `PromptCard(_ content: PromptCardContent, size: PromptCardSize)`; `PromptPill(_ english: String, arabic: String?)` | `.word` and `.derivedWord`: the word at `arabicHero` (compact `arabicDisplay`), its gloss · `.spec`: large root tiles, gloss, pills · `.meaning`: the reading at `meaningDisplay` (compact `reading`), at most 240pt wide, small tiles · `.derivedRequest`: the verb at `arabicDisplay`, gloss, pills. Each at `.full` (20 20 24) and `.compact` (12 16 16). Raised, `line` border, `radiusLg`, `.raised` shadow; every letter ink. |
| `QuizBar` | `QuizBar(_ progress: QuizBarProgress, quitLabel: String, onQuit: () -> Void)`; `.fixedLength(now: Int, total: Int, count: String)`, `.endless(right: Int, wrong: Int, endLabel: String, onEnd: () -> Void)` | the ✕ at 44pt · fixed: a 6pt tick per question, done `ink`, now `lineStrong`, upcoming `fill`, and the count (first, middle and last question) · endless: ✓ n in `correct`, ✕ n in `wrong`, *End quiz* as `.midadSmall` |
| `AnswerSheet` | `AnswerSheet(verdict: VerdictMark, verdictWord: String, verdictNote: String?, readings: [String], fullTable: AnswerSheetButton?, diff: AnswerDiff?, explanation: String, tips: [String], continueButton: AnswerSheetButton)` | ✓ *Correct* in `correct` or ✕ *Not quite* in `wrong` · with or without the note · no, one or two readings joined by ` · ` · with or without *Full table* · with or without a diff · no, one or two tips, the lightbulb on the first · *Continue* or *See results*, full width |
| `AnswerDiff` | `AnswerDiff(typed: String, typedLabel: String, expected: String, expectedLabel: String, divergeAt: Int?, note: String?)` | ✕ label in `wrong` over ✓ label in `correct`, both words right-aligned at `arabicTitle` · the cluster at `divergeAt` in `sign` on `signSoft` on both lines · the shorter word left plain past its end · `nil` marks nothing · note or no note |
| `ParadigmGrid` | `ParadigmGrid(_ layout: ParadigmGridLayout, cells: [ParadigmGridCell], columnHeads: [ParadigmGridColumnHead])`; `ParadigmGridCell(pronoun: String, word: String?, isHit: Bool)`; `ParadigmGridColumnHead(arabic: String, english: String)` | `.fullChart`: 14 cells in five rows, نَحْنُ across two, a 1.5pt `lineStrong` rule above rows 3 and 5 · `.command`: 6 cells in two rows, no rule · a hit cell on `selectSoft`, outlined 2pt in `select` (one hit or several) · a cell with no word: a dash in `ink` on `ground` · column heads on `ground` |
| `FullTablePeek` | `FullTablePeek(citation: String, chartLabel: String, layout: ParadigmGridLayout, cells: [ParadigmGridCell], columnHeads: [ParadigmGridColumnHead], backLabel: String, onBack: () -> Void)` | the quiz dimmed behind (a tap goes back) · the panel: grab bar, `citation · chart label`, the grid, *Back to the question* · full chart and command |
| `SheetSurface` | `SheetSurface { … }` | raised, top corners `radiusLg`, `.sheet` shadow, a 36×5 grab bar, its fill under the home indicator |
| `RunningText` | `RunningText(_ text: String, style: TypeStyle, arabicStyle: TypeStyle, arabicInk: Color)`; an Arabic `arabicStyle` only | English in `style`, each Arabic run isolated in Scheherazade at `arabicStyle`'s size and ramp, in `arabicInk` |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A prompt card's content is a DesignSystem enum of its five layouts, with strings, radicals and `PromptPill`s; the quiz maps `Prompt` onto it | take `SarfQuiz.Prompt` (barred by checklist 12) | S4.11 will | `PromptCardContent` |
| The card's two sizes are an enum, `PromptCardSize` | a `Bool` `isGraded` | S4.11 will | `PromptCard.swift` |
| The compact meaning is `reading` (19/26) | keep `meaningDisplay` (28/36) after grading | no | `PromptCardSize.meaningStyle` |
| A meaning is at most 240pt wide, scaled with the text size (the design's 16ch) | the card's full width | no | `PromptCard.meaningMeasure` |
| Texts come as shown: a gloss or a reading arrives with its quotation marks, as Tables' wording quotes a gloss | the component adds the marks | S4.11, S4.12 will | `PromptCardContent`, `AnswerSheet` |
| The quiz bar's count comes in as written (`2 of 5`), beside the numbers the ticks need | the bar formats it from the numbers | the quiz screen will | `QuizBarProgress` |
| The endless case carries its *End quiz* label and action | an optional `onEnd` that only endless uses | the quiz screen will | `QuizBarProgress.endless` |
| The ✕'s glyph sits on the gutter, its 44pt tap area reaching 10pt past it (the design's `-10px`) | the whole 44pt box inside the gutter | no | `QuizBar.body` |
| The score is `label` (13/600) | the design's 14/600, which no style holds | no | `QuizBar.score` |
| The verdict is a `VerdictMark`, which carries its colour | a `Bool` and a colour at the call | the quiz screen will | `AnswerSheet.init` |
| The verdict note (which parse rows were missed) is plain; the design bolds the row name | an `AttributedString`, or the note in parts | no | `AnswerSheet.head` |
| *Full table* and *Continue* are one optional `AnswerSheetButton` each | a label and an action that must both be there or not | the quiz screen will | `AnswerSheetButton` |
| *Full table* is `.midadSmall` (see *Needs the owner* 4) | the design's 34pt capsule | no | `AnswerSheet.head` |
| A third tip stops the app; choosing two is the caller's | drop the rest silently | S4.8 will | `AnswerSheet.drawnTips` |
| A tip is `body` (15/22) | the design's 14/21 | no | `AnswerSheet.tipList` |
| The diff is a typed `AnswerDiff?` slot | a generic view slot | S4.12 will | `AnswerSheet.init` |
| The diff's labels are `caption` (12/500) | the design's 12/600 | no | `AnswerDiff.line` |
| The diff's note is `caption` (12/500) | the design's 13/500, which no style holds | no | `AnswerDiff.body` |
| The diff's two lines have 4pt between them, so the two tints don't touch | none, as the design has (its tint is the glyph's height, not the line's) | no | `AnswerDiff.body` |
| `RunningText` is one shared view for English prose with Arabic in it, porting the design's `AR_RUN` pattern | each component isolating its own runs | the sheet, the diff, the peek | `RunningText.swift` |
| `SheetSurface` is one panel for the sheet and the peek, as the design draws both with `sq-sheet` | each draws its own | the sheet, the peek | `SheetSurface.swift` |
| The grab bar is drawn though the panel does not drag; VoiceOver skips it | leave it out, since iOS reads a grabber as "drag me" | no | `SheetSurface` |
| The grid's layout is named by the caller and the cells are checked against it | read the layout off how many cells there are | the quiz screen will | `ParadigmGridLayout` |
| Cells come in chart order, the order Tables lists them, and the layout folds them into rows | the caller builds the rows | the quiz screen will | `ParadigmGrid.init` |
| A cell with no word is `word: nil`, drawn as a dash in the word's `ink` on `ground`, as the design draws it | leave the cell out, as `ParadigmRow` does; or a faint dash in `inkFaint`, which the design keeps for disabled controls | no | `ParadigmGridCell`, `ParadigmGrid.cell` |
| The column heads come in as text, three of them | written into the grid | the quiz screen will | `ParadigmGridColumnHead` |
| Grid heads and pronouns are `arabicLabel` (see *Needs the owner* 2) | the design's 17/26 and 15/22 | no | `ParadigmGrid` |
| A column head's English is `caption` (12/16) | the design's 11/14, which no style holds | no | `ParadigmGrid.headCell` |
| The scrim is black at 14%, a literal (see *Needs the owner* 1) | a token borrowed by theme | no | `FullTablePeek.body` |
| A tap on the dimmed quiz goes back, as the design's preview does | only the button goes back | no | `FullTablePeek.body` |
| The peek's heading is `body` (15/22 at 400) | the design's 15/22 at 500, which no style holds | no | `FullTablePeek.body` |
| The peek's motion (the 260ms rise, dropped under Reduce Motion) and the sheet's haptic are the quiz screen's | built into the components | the quiz screen will | `FullTablePeek`, `AnswerSheet` docs |
| Ten bench pages from one file (see *Needs the owner* 5) | one tall bench | the shot script's page names | `QuizComponentsBench` |
| The peek's bench page shows the command's chart, so the dimmed quiz shows above it | the full chart, which covers the stand-in | no | `QuizComponentsBench.peek` |
| A test reads a colour's share of a drawing, or of one part of it, where a blended edge can match it by chance (`selectSoft`, `signSoft`, `wrong`); two drawings of different sizes compare by `points(of:)`, the share times the area | `contains`, which those blends fool | no | `AwzanTests/PixelShare.swift` |
| A view test isolates the part it reads by leaving every other text empty (a sheet with no words, a grid with one head), or by comparing two drawings that differ only in that part | read a rendered view's tree, which SwiftUI does not expose | no | `AnswerSheetTests.bareSheet`, `ParadigmGridTests`, `QuizBarTests` |
| The grid's rules are found as a row or column of points that is mostly one colour (`ruledRows`, `ruledColumns`), so a test sees a 1.5pt rule without knowing where the rows fall | measure each row's height and read at the computed place | no | `ParadigmGridTests` |
| The scrim's tap is tested by reading the peek's body type, which names its one tap gesture; it does not see what the tap calls | a UI test that taps it (the app has no UI test target) | no | `FullTablePeekTests.theDimmedQuizAnswersATap` |
| Companion types live in their component's file (`PromptPill`, `PromptCardSize`, `QuizBarTick`, `QuizBarProgress`, `AnswerSheetButton`, `AnswerSheetTip`, `ParadigmGridCell`, `ParadigmGridColumnHead`, `ParadigmGridLayout`, `ParadigmGridRow`, `RunningTextRun`), as d3-0's are | one file each (d3-0's *Needs the owner* 7) | no | those files |

## Proof

- **App tests** (`ios/tools/agent-app-test.sh`), on the committed code `a2f12da`: **242 tests in 30 suites passed**,
  `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3b/round5/app-test-final.log`). 159 tests in 20 suites at base, so 83 new
  tests in ten suites. This fix round adds 14 tests and no suite: five in `ParadigmGridTests`, three in
  `QuizBarTests`, two each in `AnswerSheetTests` and `PromptCardTests`, one each in `AnswerDiffTests` and
  `RunningTextTests`. The round before added eight and `QuizBarTests`. In the first round, a run (`app-test-1.log`)
  failed two checks that `wrong` was absent: the blended edge of ink text or an ink tick lands within 6 levels of
  `wrong`. Both now read `wrong` as a share of the drawing.
- **The checker's second-pass view breaks, each made alone** (`round5/breaks.py`, one log each in `round5/breaks/`).
  Each break was written into the file, every app test run, and the file put back before the next. Each failed
  only the tests below, and `ios/` matched `a2f12da` after the last. The first pass's nine uncaught breaks were
  made alone by the checker's second pass, and each fails its own test.

  | break | now caught by |
  |---|---|
  | n1, the empty cell's dash in `inkFaint` | `aCellWithNoWordShowsADashInInk` |
  | n2, نَحْنُ across one column | `weSpansTheTwoLeftColumns` |
  | n3, the grid ignores `opensPerson` | `aRuleInLineStrongOpensEachPerson` |
  | n4, the hairline after a cell inverted | `aHairlineRunsBetweenTheColumns` |
  | n5, the person rule in `line` | `aRuleInLineStrongOpensEachPerson` |
  | n6, the column heads reversed | `theFirstHeadIsOverTheRightColumn` |
  | n7, the diff's label words in `inkMuted` | `eachLabelIsInItsMarksColour` |
  | n9, the verdict's ✓ or ✕ removed | `theVerdictDrawsItsMark` |
  | n10, *Full table* never drawn | `aGivenFullTableIsDrawn` |
  | n11, the Arabic at the English style's size | `theArabicTakesTheArabicStylesSize` |
  | n12, the bar right to left | `theBarReadsLeftToRight` |
  | n13, every tick in `fill` | `eachTickIsDrawnInItsFill`, `theBarReadsLeftToRight` |
  | n14, the derived request's verb at `arabicHero` | `theDerivedRequestsVerbIsDisplaySizeAtBothSizes` |
  | n15, the spec card's tiles `.small` | `theSpecCardsTilesAreTheLargeOnes` |
  | n16, the count dropped | `theBarDrawsItsCount` |

  n8 was already caught. n17 (*Back to the question* does nothing) is still not: see *Not checked*. The commit
  message of `a2f12da` says all sixteen; it is these fifteen.
- **The margins on the clean code**, from a throwaway test I did not commit (`round5/app-test-measure.log`, its
  source `round5/ZZMeasureD3bTests.swift.txt`). The grid: نَحْنُ's tint is 16% of each left column and 0.02% of
  the right; the two `lineStrong` rules are 196pt apart, each 2pt of rows at 99%; the command has none; the column
  hairlines are at 119 and 239 (thirds at 119.3 and 238.7), 74% of the height; the head's ink is 0.4% of the right
  column and 0 of the others; the dashes are 108 points of `ink`. The bar: 1008 points of `ink` at the last of ten,
  0 at the first; `fill` 1088 against 7; with three done, 5.3% `ink` on the left half and 0 on the right; the count
  adds 117 points of `inkMuted`. The sheet: the ✓ alone is 75 points of `correct`; the ✕ alone 108 of `wrong`
  against 0; *Full table* adds 375 of `ink`. The diff's labels add 86 points of `correct` and 104 of `wrong`. A
  sentence with its Arabic at `arabicDisplay` is 84pt tall, at `arabicLabel` 41. A derived request with no pills is
  130pt inside its padding at both sizes, a word card with the same verb 155. The spec card's tiles are 308 points
  of `ink`, the meaning card's 50.
- **SarfCore**: 250 tests in 51 suites passed, 1 known issue. **SarfQuiz**: 86 tests in 14 suites passed, 1 known
  issue (`round5/sarfcore.log`, `round5/sarfquiz.log`). `git diff 2742c56..HEAD -- ios/Packages web-prototype` is
  empty.
- **Build**: no Swift warning. The round's builds were incremental; they recompiled the five component files and seven
  test files this round changed.
- `ios/tools/unit-files.sh`: 20 files plus the card in the unit's own commits, and `DesignSystemGallery.swift`
  alone in `wiring: d3b`. This round changes only comments in five of them and tests in seven.
- **Bench commit and wiring.** `QuizComponentsBenchTests.eachPageIsShownAloneByItsName` passes only from the
  `wiring: d3b` commit on, because it asks the gallery for the pages.
- **Screenshots**, each page in Paper and Night (`$TMPDIR` is `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T`).
  Each is one screen, and each holds its whole page. This round changed no drawing, only comments and tests, so
  nothing was shot again. The grid page is from the round before, after the dash changed; the rest from round 2.
  - `$TMPDIR/sprint-d3b/round3/quiz-grid-command-{light,dark}.png`: قول's amr, and the same with a gap, its dash
    in `ink` on `ground`, as `QuizFlow.html` draws it
  - `$TMPDIR/sprint-d3b/round2/quiz-bar-{light,dark}.png`: the bar's four states, the word card full and compact
  - `…/round2/quiz-prompt-derived-{light,dark}.png`: derived word full and compact, derived request full
  - `…/round2/quiz-prompt-spec-{light,dark}.png`: the spec card full and compact
  - `…/round2/quiz-prompt-meaning-{light,dark}.png`: the meaning card full and compact, derived request compact
  - `…/round2/quiz-sheet-{light,dark}.png`: a parse miss with a note, two readings, two tips
  - `…/round2/quiz-sheet-typed-{light,dark}.png`: a typed miss with its diff, *See results*
  - `…/round2/quiz-sheet-right-{light,dark}.png`: a right answer with no chart, and the two other diff states
  - `…/round2/quiz-grid-{light,dark}.png`: نصر's muḍāriʿ, تَنْصُرُ at هِيَ and أَنْتَ
  - `…/round2/quiz-peek-{light,dark}.png`: the peek over a dimmed stand-in quiz
- **Looked at against the previews.** `ParadigmGrid.html` and screenshot 04: the same three columns read right to
  left, rules before *you* and *I*, نَحْنُ across two, the hit outlined. `AnswerSheet.html` and screenshot 03: the
  same head, explanation, rule over the tips, lightbulb on the first, and Continue. `SignText.html`: the diff's two
  lines and note. `QuizBar.html`, against `02-quiz.md`: one tick per question, not grouped by word. `PromptCard.html`:
  the five layouts, with no tag and no `citation` card (D-76, D-80). The bidi order is right in every explanation,
  tip, caption and heading, including the ones that start with an Arabic word.

**Not checked:** n17, *Back to the question* doing nothing, still fails no test: a test can't tap a button without a UI
test target, which the app does not have. For the same reason the scrim's test sees that the dimmed quiz has a tap
gesture, not that the tap calls `onBack`. The `#Preview`s compiled, but none was rendered in Xcode's canvas. So no
component was looked at at the largest Dynamic Type. Three columns of vowelled Arabic will not fit there, and the
grid's words shrink rather than wrap (see *Leaves for later*). Nothing was tapped: not the ✕, *End quiz*, *Full
table*, *Continue*, *Back to the question*, or the scrim. VoiceOver was not run. The peek's grid was not checked on a
phone smaller than an iPhone 17 Pro. The pixel tests run in Paper only. The tint behind a marked cluster is the
cluster's line height (d3-0's `SignText`), so on the second diff line it reaches about 2pt past the note's rule. In
Night, the 14% scrim barely shows over the dark ground, as the design's does.

## Checker found

*Written by the checker, not the writer. This is the second pass, on `e5d884f`; it replaces the first pass's text.
The first pass's findings keep their numbers (1–12) and each has a final state below.*

**Verdict: every finding from the first pass is fixed or answered, but a short, test-only fix round is still
needed for six drawing rules the spec names.** Each of the first pass's nine uncaught breaks now fails its own test
when made alone. All six new breaks to the pure functions and tables were caught. The screenshots of all ten pages,
in Paper and Night, match the spec and the previews. But 16 of my 17 new breaks to the views pass every test. Six of
those break a rule the spec names: the grid's span, its person rule and its column heads, the bar's tick colours,
the verdict's icon, and the *Full table* slot (findings 13 to 15). The other ten are drawing details that the
screenshots show right. For components, the brief asks for the pure functions to be broken and the screenshots
checked by eye.

**Status before and after.** `git status --short` was empty before the first break and is empty after the last.
Each break wrote back the file's own bytes, one break at a time. Nothing was stashed or committed.

**Gates re-run by me** on `e5d884f`. The logs are in `$TMPDIR/sprint-d3b/checker2/`.

- App tests (`agent-app-test.sh`): **228 tests in 30 suites passed**, `** TEST SUCCEEDED **`
  (`app-test-baseline.log`). This matches the card.
- SarfCore: 250 tests in 51 suites passed, 1 known issue. SarfQuiz: 86 tests in 14 suites passed, 1 known issue.
  `git diff 2742c56..HEAD -- ios/Packages web-prototype` is empty, so gate 4 does not apply.
- Gate 6, `unit-files.sh`: the unit's own commits change 20 files and the card. Every one is new, under
  `DesignSystem/Components/`, `DesignSystem/Gallery/` or `AwzanTests/`. `wiring: d3b` changes only
  `DesignSystemGallery.swift`, by the one line *Wiring* shows. This matches the brief's list. The fix round's five
  commits touch only those files and the card. All 16 commits end with the co-author line.
- Build: the break runs recompiled every component file except `SheetSurface`. No warning came from the unit's
  files; the only warning was one break's own unused `count`.
- Screenshots: all ten pages in both themes, at `$TMPDIR/sprint-d3b/checker2/shots/<page>-{light,dark}.png`. I
  looked at each one against `QuizBar.html`, `PromptCard.html`, `AnswerSheet.html`, `SignText.html`,
  `ParadigmGrid.html` and the peek in `QuizFlow.html`. Here is what I saw:
  - There is one tick per question, never right or wrong, and the endless bar shows ✓ 12 ✕ 3 with *End quiz*.
  - The word and derived-word cards shrink from hero to display. The derived-request verb stays at display.
  - The verdict, the readings, the rule over the tips, the lightbulb on the first tip only, and a full-width
    *Continue* are all there.
  - The diff marks رَ and رُ, and only the تْ of نَصَرَتْ.
  - The grid has مُفْرَد on the right, heavier rules above أَنْتَ and أَنَا, نَحْنُ across two columns, and هِيَ
    and أَنْتَ outlined in `select`. The empty cell's dash is now `ink` on `ground` in both themes.
  - The peek shows the citation, then the chart label, with the quiz dimmed behind it.
  - Every Arabic run in the prose keeps its order, including أ ن ي ت.

**Gate 2.** I made 32 breaks, one at a time. Each log is in `$TMPDIR/sprint-d3b/checker2/breaks/`.

*The first pass's nine uncaught breaks, each made alone this time.* The writer had made them all together.

| first-pass # | break | now caught by |
|---|---|---|
| 3 | endless score: the counts swapped | `theRightCountIsTheOneInCorrect` |
| 8 | the grid `.leftToRight` | `theSingularColumnIsOnTheRight` |
| 11 | the tip list ignores `hasLightbulb` | `theSheetDrawsOneLightbulbForTwoTips` |
| 14 | the diff's ✓ and ✕ swapped between the lines | `theCrossLabelsTheTypedWordAndTheTickTheRightOne` |
| 15 | the diff drawn `.letters`, with no tint | `aMissPutsItsClusterOnTheTint`, `theDiffSlotDrawsTheDiff` |
| 17 | the word at `arabicHero` whatever the size | `theCompactCardDrawsTheWordSmaller` |
| 18 | the meaning at `meaningDisplay` whatever the size | `theCompactCardDrawsTheMeaningSmaller` |
| 20 | no isolates on the Arabic runs | `eachArabicRunIsIsolated`, `onlyTheArabicTakesTheArabicInk` |
| 23 | the scrim's tap removed | `theDimmedQuizAnswersATap` |

*New breaks to the pure functions and tables. Every one was caught.*

| # | break | caught by |
|---|---|---|
| p1 | `cellIndicesByRow` puts each row's cells in reverse | `theCellsFillTheRowsInChartOrder`, `theSingularColumnIsOnTheRight` |
| p2 | `cellCount` counts spans, so 15 | `eachLayoutTakesItsChartsCells` |
| p3 | `runs(of:)` drops the English after the last run | seven `RunningTextTests` |
| p4 | the upcoming tick is `line` | `eachTickHasItsFill` |
| p5 | `readingLine([])` is `""`, not nil | `noReadingsIsNoLine` |
| p6 | a bench's id is its page's title | `eachPageIsABenchUnderItsName`, `eachPageIsShownAloneByItsName` |

*New breaks to the views. One was caught.*

| # | break | caught by |
|---|---|---|
| n1 | the empty cell's dash in `inkFaint` | **nothing** |
| n2 | نَحْنُ spans one column (`.gridCellColumns(1)`) | **nothing** |
| n3 | the grid ignores `opensPerson`: no heavier rule | **nothing** |
| n4 | the hairline after a cell inverted | **nothing** |
| n5 | the person rule in `line`, not `lineStrong` | **nothing** |
| n6 | the column heads reversed, so مُفْرَد sits over the plural column | **nothing** |
| n7 | the diff's label words in `inkMuted`; only the marks stay coloured | **nothing** |
| n8 | the right word's line marks nothing | `aMissPutsItsClusterOnTheTint` |
| n9 | the verdict's ✓ or ✕ removed from the sheet | **nothing** |
| n10 | *Full table* never drawn, though it is given | **nothing** |
| n11 | `RunningText` sets its Arabic at the English style's size | **nothing** |
| n12 | the quiz bar right to left: ✕ on the right, the count on the left | **nothing** |
| n13 | the bar draws every tick in `fill`, ignoring `QuizBarTick.fill` | **nothing** |
| n14 | the derived request's verb at `arabicHero` | **nothing** |
| n15 | the spec card's root tiles `.small` | **nothing** |
| n16 | the count's text dropped | **nothing** |
| n17 | *Back to the question* does nothing | **nothing** |

16 caught and 16 not. All 16 that were not caught are in view code.

**What is missing (new, open):**

13. **Medium. The grid's view can ignore its own table, and no test fails.** That covers the span (n2), the person
    rule (n3, n5) and which column each head sits over (n6). `ParadigmGridLayoutTests` pins the table, but nothing
    pins that the view draws it. This is the same gap as the first pass's 17 and 18. Some tests that would catch
    them: an outlined نَحْنُ that tints two thirds of its row; more `lineStrong` in a full chart than in a command;
    the singular head's ink in the right third.
14. **Medium. The bar's view can ignore `QuizBarTick.fill` (n13).** `eachTickHasItsFill` reads the function only.
    `ink`'s share of the bar at question 9 of 10 against question 1 of 10 would catch it.
15. **Medium. Nothing pins the verdict's icon (n9) or that a given *Full table* is drawn (n10).** The spec makes
    the verdict three channels: icon, word and colour. The tests read the word's colour only.
16. **Low.** n1, n4, n7, n11, n12, n14, n15 and n16 are drawing details, and the screenshots show each one right.
    n11 is the nearest to a rule: Arabic sits about 1.35× the English beside it. The attribute test reads the run's
    colour but not its font. n17 is an interaction; *Not checked* already says nothing was tapped. The third-tip
    and tick-bounds `precondition`s can't be tested on iOS, so I did not break them.

    Writer: n17 stays untested, because a test can't tap a button without a UI test target, which the app lacks.

**The first pass's findings, final state:**

1. Bidi isolation untested: **fixed.** `eachArabicRunIsIsolated` and `onlyTheArabicTakesTheArabicInk` catch break 20.
2. The grid's direction untested: **fixed.** `theSingularColumnIsOnTheRight` catches break 8.
3. The diff's tint test couldn't fail: **fixed.** The test now asks for a share above 1%, and it catches break 15.
4. The body never had to use `PromptCardSize`: **fixed.** The tests measure the content's height without the
   padding, and they catch breaks 17 and 18.
5. The diff's marks were never checked against their lines: **fixed.** The test reads each half of the diff, and it
   catches break 14.
6. The endless counts, the tip list's lightbulb and the scrim's tap: **fixed.** Breaks 3, 11 and 23 are caught. The
   scrim's test finds a tap gesture in the body's type, so it can't see what the tap calls. That is a declared
   `CHOICE:`.
7. Ten choices had no `CHOICE:` comment: **fixed.** Every row under *Choices to veto* now has one where it applies,
   except the scrim, which is a `FUTURE FIX`. Three companion types (`PromptCardContent`, `QuizBarProgress`,
   `ParadigmGridRow`) still lack the "lives beside" line their siblings have. The card's last row covers them.
8. One literal colour: **answered, open for the owner.** It is `FullTablePeek`'s scrim, under *Needs the owner* 1
   and `FUTURE FIX, scrim token`.

   Writer: it stays until the owner adds a `scrim` token; borrowing one would light the quiz up in Night.
9. The empty cell's dash in `inkFaint`: **fixed.** It is now `ink` on `ground`, and I looked at it in both themes.
   No test pins it (n1).
10. Three type sizes not on the card: **fixed.** All ten are in the table under *Needs the owner* 2, each with a
    `CHOICE:`. The literal spacings: **answered.** They are house practice, as in `Pill` and `RootTiles`.
11. `Used by:` lines: **fixed.** These are `PromptCardTests` and `reachesLastColumn(cell:)`. The stale lines outside
    the unit are now under *Needs the owner* 7.
12. The QuizBar drawing tests in `QuizBarTickTests`: **fixed.** They are now in `QuizBarTests`.

**Other findings this pass:**

17. **Low, checklist 19.** Several doc comments have no `Used by:`:
    - `QuizComponentsBench.Page`, which is a type, and `caption(_:)`
    - the computed properties `PromptCardSize.wordStyle`, `meaningStyle` and `padding`, `QuizBarTick.fill`, and
      `ParadigmGridLayout.rows` and `cellCount`

    Two `Used by:` lines are incomplete. `RunningText`'s leaves out the bench's captions. `share(of:)`'s leaves out
    `QuizBarTests`' read of `correct`.
18. **Low, checklist 11.** The companion types share their component's file. The card declares this, and it follows
    d3-0, whose *Needs the owner* 7 puts the question to the owner.

    Writer: they stay with their components until the owner answers d3-0; the three missing CHOICE lines are added.
19. **The card against the diff.** Its numbers match what I measured: 228 tests in 30 suites, 250 in 51 and 86 in
    14, 20 files and the card, and 296 lines at most. Its *Not checked* still says the nine breaks were made
    together. I made them one at a time, and each fails its own test.

**Checked and found right.** `bundle.css` sets the diff's words at 30/54. The spec's type table gives diff lines
`arabic-title` (28/50), so the spec wins and nothing changes. The grid's empty cell is `ground` with an `ink` dash.
`QuizFlow.html` prints `—` in `.sq-cell__word`, and `bundle.css` gives `[data-empty]` the `ground` fill.

**Checklist items checked:** 1–4, 7–13 and 16–31, with 25 as gate 2. Items 5, 6, 14 and 15 do not apply. Nothing
imports `SarfCore` or `SarfQuiz`. Every file has its one-line header, and the longest file is 296 lines. The code
has no plan or decision ids and no reference to the JS. The tests name `bundle.css` and screenshot 04 as sources,
which item 20 allows. There is one literal colour, which is declared. The four `FUTURE FIX`es all appear under
*Leaves for later*.

## Wiring

`wiring: d3b` (`d46927b`), the whole change:

```diff
--- a/ios/Awzan/DesignSystem/DesignSystemGallery.swift
+++ b/ios/Awzan/DesignSystem/DesignSystemGallery.swift
@@ -13,7 +13,7 @@ struct DesignSystemGallery: View {
         // CHOICE: the Tables bench's id is `tables-components`, after what it holds.
         GalleryBench(id: "tables-components", title: "Components · what Tables needs") { TablesComponentsBench() },
         GalleryBench(id: "shared-pieces", title: "Shared components") { SharedPiecesBench() },
-    ]
+    ] + QuizComponentsBench.benches
```

D3a and D3c add their benches to the same array. The line above is the only one this unit changes.

## Leaves for later

- **The quiz screen (S4.11 to S4.13)** maps `Prompt` onto `PromptCardContent` and draws the ask and its hint under the
  card (`headline` and `Hint`; no component here). It builds the quiz bar's count text, the sheet's verdict words,
  the note, *Continue* or *See results*, and the grid's cells in chart order with the hit slots. It docks the sheet
  with `.safeAreaInset(edge: .bottom)`, raises it and the peek in 260ms (with no motion under Reduce Motion), and
  plays the success or error haptic.
- **The tips' owner (S4.8)** chooses at most two tips. A third stops the sheet.
- `FUTURE FIX, TypeStyle font for a run` (`RunningText.swift`): `TypeStyle` keeps its font private, so `RunningText`
  names the face `ScheherazadeNew-Regular` itself, as `RootTiles` does.
- `FUTURE FIX, centred pills` (`PromptCard.swift`): `FlowLayout` is always left-aligned, so a second line of pills
  starts under the first line's start rather than centred.
- `FUTURE FIX, peek list at the largest text` (`ParadigmGrid.swift`): at the accessibility sizes the design falls
  back to Tables' 14-row list, which has no hit outline or empty cell yet. Until then the grid's words shrink to fit.
- `FUTURE FIX, scrim token` (`FullTablePeek.swift`): see *Needs the owner* 1.
- **For D3a:** `AnswerDiff` is ready for the typed-answer field's miss. `RunningText` is there for any option or
  hint with Arabic inside English.
