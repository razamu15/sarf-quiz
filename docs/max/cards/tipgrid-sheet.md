# tipgrid-sheet · how the answer sheet draws a tip

*Branch `u/tipgrid-sheet` · base `9d11d03a` · kind: Component · merged at `<commit>` (filled in at merge)*

## Why a pair came out left to right

`RunningText` cut the line into Arabic and not-Arabic runs, and the ` · ` between two example words is not Arabic, so
each word became its own isolate (FSI … PDI). To the sentence around it an isolate counts as a neutral, and so does
` · `; in a left-to-right paragraph neutrals take the paragraph's direction, so the isolates were laid out in the order
they were written, first word on the left. Checked with CoreText on the drawn string before changing anything
(`يُكْتِبُ` then ` · ` then `يُكْتَبُ`, all left to right) and kept as a test.

The punctuation that jumped (`.هُنَّ` in the owner's screenshot 14) had another cause: on iOS 26 SwiftUI's `Text` picks a
writing direction from the content, and a wrapped line that starts with Arabic was laid out right to left as a whole.

## What was built

| file | what changed |
|---|---|
| `Awzan/DesignSystem/Components/TipLine.swift` (new) | `TipLine { rule: String, arabicExample: [String]? }`: the rule, and the example as its entries, first first. A particle and its verb are one entry. **This replaces the one plain string.** |
| `Awzan/DesignSystem/Components/TipLineText.swift` (new) | Draws a `TipLine`: the rule as RunningText draws it, then the example in one right-to-left isolate (RLI … PDI), entries joined by NBSP + `· `, spaces inside an entry made no-break. On iOS 26: `.writingDirection(strategy: .layoutBased)` and `.lineHeight(.exact(36 scaled))`, plus a zero-width strut in the Arabic face at the start and after every English space, so every line sits in its height the same way. |
| `Features/Quiz/QuizWording.swift` | `QuizCopy.tipLine(_:) -> TipLine`, splitting `Tip.arabicExample` on ` · ` (FUTURE FIX comment: the tip should list them). |
| `DesignSystem/Components/AnswerSheetTip.swift` | `text: String` became `line: TipLine`. |
| `DesignSystem/Components/AnswerSheetDetails.swift` | Draws `TipLineText`. The tip list's rule and its top padding are gone; the facts row keeps both its rules. |
| `Features/Results/ResultsModel+Said.swift`, `ResultsMissCard.swift` | `Miss.tipLine` is a `TipLine?`, drawn by `TipLineText`. |
| `Features/Quiz/QuizModel+Sheet.swift` | Passes `line:`. History reads the same function, so it follows. |
| `DesignSystem/Components/AnswerSheetSamples.swift`, `Gallery/QuizComponentsBench.swift` | Samples use `TipLine`; a new bench page `quiz-sheet-tips` shows four real tips under a facts row. |
| `DesignSystem/Components/RunningText.swift` (wiring commit) | `arabicRunFont(_:)` names the Arabic run's font once, for its runs and the tip's strut; Used by lines updated. |

## Choices to veto

| the choice | instead it could | where |
|---|---|---|
| The line became a value (`TipLine`), and direction, isolation, no-break spaces and struts are all drawing, in `TipLineText` | keep one string with the bidi marks and NBSPs written into it by `tipLine` | `TipLine.swift`, `TipLineText.swift`, `QuizWording.swift` |
| A line breaks only between entries, after the `·`; an entry never breaks | keep the whole example on one line | `TipLineText.attributed` |
| Every tip line is 36 pt (scaled), Arabic body's line height, so an English-only line is as tall as one with Arabic (CHOICE comment) | a tighter height such as 32, which the vowelled Arabic's ink (about 32 pt) only just fits | `TipLineText` |
| A zero-width strut in the Arabic face after each English space, so English sits at one height whether or not its line holds Arabic (without it, measured: 5.5 pt lower on an Arabic line) | accept the 5.5 pt shift | `TipLineText.strutted` |
| `TipLineText` fixes its own look (body, inkMuted, Arabic in ink), so callers pass only the line | take the inks as parameters, as RunningText does | `TipLineText` |
| The tip list's top padding went with its rule; the gap above the tips is the column's `space3` | keep `space3` padding above the tips | `AnswerSheetDetails` |
| A gallery page of its own for the tips (`quiz-sheet-tips`), pinned in `QuizComponentsBenchTests` | reuse `quiz-sheet`, whose tall sheet falls below the screenshot | `QuizComponentsBench.swift` |

## Needs the owner

1. **`Tip.arabicExample` is one string.** The screens now split it on ` · `. Every one of the 167 examples splits
   cleanly today, and every two-word entry is لَنْ or لَمْ with its verb. Should `Tip` carry `[String]` instead? That is a
   SarfQuiz change (`Tip.swift` and every table), not made here.
2. **Below iOS 26** `Text` has no line height or writing-direction strategy. The struts still make every line one
   height, but at the Arabic face's own height (about 43 pt), looser than 36. Not seen: no iOS 18 simulator. The
   deployment target is 18.0; is that still the floor?
3. The other RunningText users (the word's source, the notes, the peek's heading, the diff's note) have the same two
   faults when a line wraps onto Arabic: the per-line direction, and taller Arabic lines. Fix them the same way?

## Tests run

- `ios/tools/agent-app-test.sh <worktree> -only-testing:AwzanTests/{TipLineTextTests, QuizCopyTests, AnswerSheetTests,
  QuizModelSheetTests, QuizModelTests, ResultsSaidTests, QuizComponentsBenchTests, RunningTextTests,
  ResultsMissCardTests, HistoryQuestionModelTests, AnswerDiffTests}` on the committed branch: **108 tests in 11 suites
  passed**.
- New: `TipLineTextTests` (9: the rule's Arabic isolated, the example in one RLI, a particle joined by NBSP, the struts,
  pair order, particle in front of its verb, a full stop staying after its Arabic word, an Arabic line as tall as an
  English one, English at one height with or without Arabic); `QuizCopyTests` (a tip's line, a particle stays with its
  verb, one-word example, no example); `AnswerSheetTests.theTipsDrawNoRuleAboveThem`.
- Deliberate break: with the RLI and the line height taken out, 4 of the TipLineText tests failed (isolate, pair order,
  particle, line height). Restored.
- Earlier failing runs were my test's fault: a caret offset read the wrong edge, and `يَكْتُبَا` matched inside
  `يَكْتُبَانِ`.

## Screenshots

`docs/max/cards/tipgrid-sheet/1-sheet-tips.png`, the gallery's `quiz-sheet-tips` page on Awzan Agents (iOS 26.5),
Paper. It is `AnswerSheetDetails`, the view the quiz sheet and History draw. In it I saw:

- **Arabic inside English**: Gender's second line starts with ـْنَ and stays left to right; the full stop after هُنَّ is on
  its right. Person's `(f).` follows هُمَا.
- **A pair with a particle**: Number shows يَكْتُبَانِ on the right, then `·`, then لَنْ يَكْتُبَا with لَنْ on the right
  of its verb. Voice shows يُكْتِبُ on the right of يُكْتَبُ.
- **Several tips, even gaps**: measured on the pixels, lines are 107 to 108 px apart (3x) whether they hold Arabic or
  not; each row name sits 85 to 88 px above its first line; the names are 329 to 332 px apart.
- **The single rule**: the facts row's two rules, nothing above Gender.

Not shown: a لَنْ pair wrapping at a line end (the test covers the no-break space), the Results miss card, the real
quiz sheet.

## Not checked

- Night appearance, and the largest text sizes.
- iOS below 26 (no simulator).
- The Results miss card and History's question screen by eye; both draw `TipLineText` and their suites pass.
- VoiceOver reading the line with its isolates and struts.
- The full app suite.

## Leaves for later

- `Tip` listing its example's entries (Needs the owner 1; FUTURE FIX in `QuizWording.swift`).
- Tip lines before iOS 26 (FUTURE FIX in `TipLineText.swift`).
- The same direction and line-height fixes for RunningText's other users (Needs the owner 3).
