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
| `AwzanTests/RunningTextTests.swift` | where the Arabic runs are; each drawn isolated (FSI … PDI) and in the Arabic ink | app tests |
| `AwzanTests/PromptCardTests.swift` | the two sizes, and the body drawing the word and the meaning smaller at `.compact`; no sign on any layout | app tests |
| `AwzanTests/QuizBarTickTests.swift` | the ticks and their fills | app tests |
| `AwzanTests/QuizBarTests.swift` | what a fixed and an endless bar draw: no right or wrong, the score's counts by colour, the height | app tests |
| `AwzanTests/AnswerDiffTests.swift` | the marked cluster on both lines; the sign, its tint, and which line each mark labels | app tests |
| `AwzanTests/AnswerSheetTests.swift` | the readings line, the tips, one lightbulb drawn for two tips, the verdict's colour, the diff slot | app tests |
| `AwzanTests/ParadigmGridLayoutTests.swift` | each layout's rows, spans, person rules and cell places | app tests |
| `AwzanTests/ParadigmGridTests.swift` | a cell's fill; the singular column on the right; the hit drawn tinted and outlined, never red | app tests |
| `AwzanTests/FullTablePeekTests.swift` | the heading; the scrim answers a tap | app tests |
| `AwzanTests/QuizComponentsBenchTests.swift` | the ten page names, pinned | app tests |
| `AwzanTests/PixelShare.swift` | `RenderedView.share(of:)` and `share(of:in:)`: how much of a drawing, or of one part of it, is one colour | `ParadigmGridTests`, `QuizBarTests`, `AnswerDiffTests`, `AnswerSheetTests` |

All paths under `ios/Awzan/DesignSystem/` unless they say `AwzanTests`. Every file is under 300 lines (`ParadigmGrid.swift`
is the longest, at 296).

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
| A test reads a colour's share of a drawing, or of one part of it, where a blended edge can match it by chance (`selectSoft`, `signSoft`, `wrong`) | `contains`, which those blends fool | no | `AwzanTests/PixelShare.swift` |
| The scrim's tap is tested by reading the peek's body type, which names its one tap gesture; it does not see what the tap calls | a UI test that taps it (the app has no UI test target) | no | `FullTablePeekTests.theDimmedQuizAnswersATap` |
| Companion types live in their component's file (`PromptPill`, `PromptCardSize`, `QuizBarTick`, `QuizBarProgress`, `AnswerSheetButton`, `AnswerSheetTip`, `ParadigmGridCell`, `ParadigmGridColumnHead`, `ParadigmGridLayout`, `ParadigmGridRow`, `RunningTextRun`), as d3-0's are | one file each (d3-0's *Needs the owner* 7) | no | those files |

## Proof

- **App tests** (`ios/tools/agent-app-test.sh`), on the committed code `be58b18`: **228 tests in 30 suites passed**,
  `** TEST SUCCEEDED **` (`$TMPDIR/sprint-d3b/round3/app-test-final.log`). 159 tests in 20 suites at base, so 69 new
  tests in ten suites. The fix round adds eight tests and one suite, `QuizBarTests`, which also takes the bar's three
  drawing tests from `QuizBarTickTests`. In the first round, a run (`app-test-1.log`) failed two checks that `wrong`
  was absent: the blended edge of ink text or an ink tick lands within 6 levels of `wrong`. Both read `wrong` as a
  share of the drawing.
- **The checker's nine uncaught breaks, made again** (`round3/app-test-breaks.log`). I made all nine at once, because
  each new test reads only the code its own break changes, then put them back with `git checkout`. These 11 tests
  failed, and no other:

  | break | now caught by |
  |---|---|
  | 3, the endless counts swapped | `theRightCountIsTheOneInCorrect` |
  | 8, the grid left to right | `theSingularColumnIsOnTheRight` |
  | 11, a lightbulb on every tip | `theSheetDrawsOneLightbulbForTwoTips` |
  | 14, the diff's marks swapped | `theCrossLabelsTheTypedWordAndTheTickTheRightOne` |
  | 15, the diff with no tint | `aMissPutsItsClusterOnTheTint`, `theDiffSlotDrawsTheDiff` |
  | 17, the word at `arabicHero` whatever the size | `theCompactCardDrawsTheWordSmaller` |
  | 18, the meaning at `meaningDisplay` whatever the size | `theCompactCardDrawsTheMeaningSmaller` |
  | 20, no isolates | `eachArabicRunIsIsolated`, `onlyTheArabicTakesTheArabicInk` |
  | 23, the scrim's tap removed | `theDimmedQuizAnswersATap` |

  The margins, on the clean code, from a throwaway test I did not commit (`round3/app-test-measure.log`): the
  diff's tint is 1.6% of the diff, against a floor of 1%; in the sheet it is 0.7%, against 0.3%, and 0.0015% with
  break 15. Inside the padding, a word card is 155pt full and 114pt compact; a meaning card is 138pt and 92pt. One
  lightbulb is 39 points of `inkMuted`; a second, hidden one adds 0.06, and 31 when break 11 shows it.
- **SarfCore**: 250 tests in 51 suites passed, 1 known issue. **SarfQuiz**: 86 tests in 14 suites passed, 1 known
  issue (`round3/sarfcore.log`, `round3/sarfquiz.log`). `git diff 2742c56..HEAD -- ios/Packages web-prototype` is
  empty.
- **Build**: no Swift warning from this unit's files. The fix round's build was incremental, so the one warning from
  before (`ChartPickersSection.swift:43`, in Tables) was not recompiled and does not show.
- `ios/tools/unit-files.sh`: 20 files plus the card in the unit's own commits (the new one is `QuizBarTests.swift`),
  and `DesignSystemGallery.swift` alone in `wiring: d3b`.
- **Bench commit and wiring.** `QuizComponentsBenchTests.eachPageIsShownAloneByItsName` passes only from the
  `wiring: d3b` commit on, because it asks the gallery for the pages.
- **Screenshots**, each page in Paper and Night (`$TMPDIR` is `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T`).
  Each is one screen, and each holds its whole page. The fix round changed one drawing, the empty cell's dash, so
  the grid page is shot again; on every other page only comments changed.
  - `$TMPDIR/sprint-d3b/round3/quiz-grid-command-{light,dark}.png`: قول's amr, and the same with a gap, its dash
    now in `ink` on `ground`, as `QuizFlow.html` draws it; looked at in both themes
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

**Not checked:** the nine breaks above were made together, not one at a time. The scrim's test sees that the dimmed
quiz has a tap gesture, not that the tap calls `onBack`. The `#Preview`s compiled, but none was rendered in Xcode's
canvas. So no component was looked at at the largest Dynamic Type. Three columns of vowelled Arabic will not fit there, and the grid's words shrink rather
than wrap (see *Leaves for later*). Nothing was tapped: not the ✕, *End quiz*, *Full table*, *Continue*, *Back to the
question*, or the scrim. VoiceOver was not run. The peek's grid was not checked on a phone smaller than an iPhone
17 Pro. The pixel tests run in Paper only. The tint behind a marked cluster is the cluster's line height (d3-0's
`SignText`), so on the second diff line it reaches about 2pt past the note's rule. In Night, the 14% scrim barely
shows over the dark ground, as the design's does.

## Checker found

*Written by the checker, not the writer.*

**Verdict: a fix round is needed, for the tests.** The components draw what the spec and the previews ask for, in
Paper and Night, and the card's numbers are true. But 9 of my 26 deliberate breaks pass every test (gate 2). The
bidi isolation, the grid's right-to-left columns, the diff's tint and the compact sizes are among them.

**Status before and after.** `git status --short` was empty before the first break and is empty after the last.
Each break was put back with `git checkout -- <file>`, one file at a time. Nothing was stashed or committed.

**Gates re-run by me** on `baef679`, logs in `$TMPDIR/sprint-d3b/checker/`:

- App tests (`agent-app-test.sh`): **220 tests in 29 suites passed**. 61 of them are new, in nine suites, as the card
  says.
- SarfCore: 250 tests in 51 suites passed, 1 known issue. SarfQuiz: 86 tests in 14 suites passed, 1 known issue.
  `git diff 2742c56..HEAD -- ios/Packages web-prototype` is empty, so gate 4 (JS) does not apply.
- Gate 6, `unit-files.sh`: the unit's own commits change 19 files plus the card, all under `DesignSystem/Components/`,
  `DesignSystem/Gallery/` and `AwzanTests/`. `wiring: d3b` changes only `DesignSystemGallery.swift`, by one line,
  exactly as *Wiring* shows. This matches the brief's file list.
- My own screenshots of all ten pages in Paper, and six in Night (bar, sheet, typed miss, grid, peek, meaning), in
  `$TMPDIR/sprint-d3b/checker/shots/`. I compared them with `PromptCard.html`, `QuizBar.html`, `AnswerSheet.html`,
  `SignText.html`, `ParadigmGrid.html` and the peek in `QuizFlow.html`. The grid has مُفْرَد on the right, rules
  above أَنْتَ and أَنَا, and نَحْنُ across two columns, with هِيَ and أَنْتَ both outlined in `select`. The ticks are one
  per question and never right or wrong. Every explanation, tip, caption and heading keeps its Arabic runs in order.
  The lightbulb is on the first tip only. The diff marks رَ and رُ on both lines. The scrim dims the quiz in Paper
  and barely shows in Night, as the card says.

**Gate 2, the deliberate breaks** (`$TMPDIR/sprint-d3b/checker/breaks/`, one log each):

| # | break | caught by |
|---|---|---|
| 1 | `QuizBarTick.ticks`: done and upcoming swapped | `theTicksBeforeNowAre…`, `theFirstQuestionHasNothingDone`, `theLastQuestionHasNothingUpcoming` |
| 2 | the `now` tick's fill `lineStrong` → `fill` | `eachTickHasItsFill` |
| 3 | endless score: the right and wrong counts swapped (✓ 3 ✕ 12) | **nothing** |
| 4 | `fullChart` row 3 (أَنْتَ) loses `opensPerson` | `theFullChartOpensAPersonBeforeRowsThreeAndFive` |
| 5 | the last row's spans `[1, 2]` → `[2, 1]` (أَنَا across two) | `theFullChartIsFiveRowsWithWeSpanningTwo` |
| 6 | `fill(of:)`: the gap checked before the hit | `aHitWinsOverAGap` |
| 7 | the hit outline in `sign` | `aHitCellIsOutlinedInSelect`, `aHitIsNeverRed` |
| 8 | the grid's layout direction `.rightToLeft` → `.leftToRight` (مُفْرَد on the left) | **nothing** |
| 9 | `reachesLastColumn`: `== 3` → `>= 2` | `onlyTheLastColumnReachesTheEdge` |
| 10 | `drawnTips`: every tip gets the lightbulb | `ofTwoTipsOnlyTheFirstHasTheLightbulb` |
| 11 | the tip list ignores `hasLightbulb` (`.opacity(1)`): a lightbulb on every tip | **nothing** |
| 12 | `readingLine` keeps only the first reading | `everyReadingIsShownJoinedByAMiddleDot` |
| 13 | `markedClusters` marks `divergeAt + 1` | five tests in `AnswerDiffTests` and `AnswerSheetTests` |
| 14 | the diff's marks swapped: ✓ beside *You wrote*, ✕ beside *Correct* | **nothing** |
| 15 | the diff drawn `.letters`, with no `signSoft` tint | **nothing** |
| 16 | `PromptCardSize.compact.wordStyle` → `arabicHero` | `theWordShrinksFromHeroToDisplayOnceGraded` |
| 17 | `PromptCard.body` draws the word at `arabicHero` whatever the size | **nothing** |
| 18 | `PromptCard.body` draws the meaning at `meaningDisplay` whatever the size | **nothing** |
| 19 | the word card's Arabic in `sign` | `noLayoutDrawsTheSign` |
| 20 | `RunningText` drops `bidiIsolated` on its Arabic runs | **nothing** |
| 21 | `runs(of:)` loses `(\s+ letters)*`, so فِعْل مُضَارِع splits | six tests in `RunningTextTests` and `FullTablePeekTests` |
| 22 | `heading`: the chart label before the citation | `theHeadingIsTheCitationThenTheChart`, `theCitationIsTheHeadingsFirstRun` |
| 23 | the scrim's `onTapGesture(perform: onBack)` removed | **nothing** |
| 24 | page `quiz-grid-command` renamed `quiz-grid-amr` | `thePageNamesArePinned` |
| 25 | the verdict word in `ink`, not the verdict's colour | `aWrongAnswersVerdictIsInWrongAndNeverRed` |
| 26 | the diff slot drops the diff | `theDiffSlotDrawsTheDiff` |

17 caught, 9 not. **What is missing:**

1. **Medium. Nothing tests the bidi isolation** (break 20). `RunningTextTests` checks where the runs are cut, never
   that each Arabic run reaches the `AttributedString` wrapped in FSI…PDI. That wrapping is the component's job
   (design-system.md calls this the rule that most often goes wrong). A test on the built string would catch it.
2. **Medium. Nothing tests that the grid reads right to left** (break 8). With `.leftToRight`, مُفْرَد and هُوَ move
   to the left edge and every test still passes. This is the grid's defining layout. A pixel or layout test (the
   singular head's frame on the right half) would catch it.
3. **Medium. The diff's tint test can't fail** (break 15). `aMissMarksItsClusterInSignOnTheTint` and
   `theDiffSlotDrawsTheDiff` use `contains(Midad.signSoft)`. The blended edge of `sign` letters on `ground` lands
   within 6 levels of `signSoft`, so they pass with no tint at all. This is the same trap `PixelShare.swift` was
   written for, but it isn't used here.
4. **Medium. The body never has to use `PromptCardSize`** (breaks 17, 18). `aCompactWordCardIsShorterThanAFullOne`
   still passes when the body ignores `wordStyle`, because the compact padding is smaller anyway. The meaning card's
   size has no drawing test at all.
5. **Medium. The diff's marks and labels are never checked as pairs** (break 14). `theLabelsAreInTheVerdictsColours`
   only asks that both colours appear somewhere, so a ✓ beside *You wrote* passes.
6. **Low.** The endless score's counts (break 3), the tip list's use of `hasLightbulb` (break 11), and the scrim's tap
   (break 23) have no test. The scrim's tap is an interaction, already under *Not checked*.

**Other findings, from reading the diff:**

7. **Medium, checklist 22. Ten rows under *Choices to veto* have no `CHOICE:` comment in the code.** They are the
   content enum (`PromptCardContent`), the size enum rather than a `Bool`, the endless case carrying *End quiz*, the
   ✕ on the gutter (a plain comment at `QuizBar.body`), the typed `AnswerDiff?` slot, the diff's 4pt line gap (a
   plain comment), cells in chart order, the column heads as text, the tap on the scrim, and the motion and haptic
   left to the screen.
8. **Low, open for the owner. One literal colour.** `FullTablePeek`'s scrim is `Color.black.opacity(0.14)`, against
   the brief's "no literal colour". It is declared under *Needs the owner* 1 with a `FUTURE FIX`, and it needs a
   token only the owner can add.
   Writer: left as it is, under its `FUTURE FIX`, until the owner adds a `scrim` colour token (*Needs the owner* 1).
9. **Low. The empty cell's dash is `inkFaint`.** The design-system table keeps `ink-faint` for *disabled only*.
   `QuizFlow.html` puts the `—` in `.sq-cell__word`, which is `ink`, on the `ground` fill. The card's "instead it
   could" names leaving the cell out, not the design's own ink dash.
10. **Low. Three more type sizes differ from `bundle.css`, and none is on the card or has a `CHOICE:`.** The diff's
    note is 13/500 in the design and `caption` (12/500) here. The grid head's English is 11/14 and `caption` here. The
    peek's heading is `.sq-sheet__answer`, 500 15/22, and `body` (400) here. Also, `6`, `2`, `1` and `-10` are
    literal spacings. `Pill`, `RootTiles` and `SegmentedRow` already do the same, so this is house practice, not a
    break.
11. **Low, checklist 19.** `PromptCardSize`'s `Used by:` names `PromptCardSizeTests`, which does not exist (the tests
    are in `PromptCardTests`). `ParadigmGridRow.reachesLastColumn(cell:)` has a doc comment but no `Used by:`. Files
    outside the unit now have stale `Used by:` lines that the card does not raise under *Needs the owner*:
    `VerdictMark` and `VerdictMark.image(size:)` (now also QuizBar, AnswerSheet, AnswerDiff), `.midadShadow(_:in:)`
    (now PromptCard, SheetSurface), and `RootTiles`' header ("later the quiz").
12. **Low, checklist 24.** `QuizBarTickTests` also holds the QuizBar drawing tests. `QuizBarTests` would name what
    the file tests.

**Checked and found right.** Spec `02-quiz.md` and `design-system.md`: one tick per question (D-80); endless shows
✓ n ✕ n and *End quiz*, with no bar; five prompt layouts in an exhaustive switch with every letter ink; the compact
word at `arabicDisplay` (Appendix B); the sheet's four blocks and one full-width action; every reading listed; *Full
table* with `square.grid.2x2`; at most two tips with the lightbulb on the first; `divergeAt: Int?` with no `-1`; the
grid's 14 and 6 cells, the band rules, the span and the `select` hit; the peek's `citation · chart label` and *Back
to the question*. The literal port: `runs(of:)` is the design's `AR_RUN`, character for character. The ticks, the
grid's rows, bands, span, hits and `—`, and the peek's heading match `QuizFlow.html`'s `render()`, `gridHtml` and
`tableHtml`. The prototype's `quiz.js` slices tips to two at the call; here a third stops the app, a declared choice.

**Checklist items checked:** 1–4, 7–13, 16–24, 25 (gate 2), 26–31. Items 5, 6, 14 and 15 do not apply (no verb type,
authored data, engine or plan). Nothing imports `SarfCore` or `SarfQuiz`. Every file has its one-line header, and
every file is under 290 lines. File names are unique. The bench's page ids are pinned.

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
