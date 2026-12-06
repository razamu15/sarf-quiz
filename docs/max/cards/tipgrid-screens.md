# tipgrid-screens · every screen reads the new tip lookup

*Branch `u/tipgrid-screens` · base `9f5abba9` · kind: Screen + Component · merged at `<commit>` (filled in at merge)*

## Needs the owner

1. **The product spec still says two tips at most.** `product-spec/screens/02-quiz.md` line 206 (row 4, "≤ 2 tips … the
   first two of the card are shown") and line 333 (checklist: "≤2 tips total however many rows it missed") now
   contradict what the app does. The spec is outside my files, so I left it unchanged. Line 212 (on a small phone, a
   question plus a two-tip sheet does not fit) needs rewording too. With more tips the sheet scrolls; see screenshot 2.
2. **The new lookup crashes on a word option with no word spec.** `TipMistake.pickedWordSpec` (TipMistake.swift:164)
   uses a precondition. The real question builders always set `wordSpec`, but the Results test fixtures did not, and
   they crashed until I gave them specs. An answer saved before word options carried a spec would crash History,
   Results and Stats the same way. Is that possible on a device today? If it is, the lookup should return no tip
   instead of crashing.
3. **There are two rules between the facts and the tips.** The facts row has its own rule below it, and the tip list has
   a rule above it, so they stack (screenshot 5). This was already the case before this unit. It shows up more now that
   more sheets have tips. Should one of the rules go?

## What was built

| file | what changed |
|---|---|
| `Awzan/DesignSystem/Components/AnswerSheetTip.swift` | `AnswerSheetTip { rowName: String?, text }`. `hasLightbulb` is gone. A nil `rowName` means the question has one verdict and no rows. |
| `…/AnswerSheet.swift`, `AnswerSheet+Texts.swift` | Takes `tips: [AnswerSheetTip]` and draws every one. `drawnTips` and its two-tip precondition are removed. |
| `…/AnswerSheetDetails.swift` | Each tip is drawn as its row name in semibold body `inkMuted`, then the rule and Arabic example below it. One lightbulb, beside the first tip. Spacing between tips is `space3`. |
| `…/AnswerSheetSamples.swift`, `Gallery/QuizComponentsBench.swift` | The sample and the bench parse sheet now show real tips under real row names (the bench shows Tense and Who the doer can be missed). |
| `Features/Quiz/QuizModel+Sheet.swift` | `answerSheetTips(for:)` maps `Tip.forEachMissedRow(of:)` to sheet tips. `tipRowName(of:)` is an explicit switch: a parse row gets its `ParseAxis.label`; derived, produce and fromMeaning get nil. |
| `Features/Quiz/QuizModel+Types.swift`, `QuizWording.swift` | `AnswerSheetContent.tips` is now `[AnswerSheetTip]`. `QuizCopy.tipLine` is kept (rule + example). |
| `Features/History/HistoryQuestionModel.swift`, `HistoryQuestionContent.swift` | History calls the same `QuizModel.answerSheetTips(for:)`, so it shows what the sheet showed. |
| `Features/Results/ResultsModel+Misses.swift` | Still one tip per miss: the first of `forEachMissedRow`. |
| `Services/History/Stats/MistakeExample.swift` | `Tip.answering(confusion, in:)`. |
| Tests | See below. `ResultsAnswers` fixtures now give word options real word specs (`yansuru`, `istakhraja`, lam/lan/bare meaning options). |

Nothing under `ios/Awzan` or `ios/AwzanTests` calls `Tip.shown`, `Tip.first`, `Tip.all` or `TriggeredTip` any more
(checked with grep). The old API itself is still in place, and nothing under `SarfQuiz/Tips/` was edited.

## Picture

```
Answer ──Tip.forEachMissedRow──▶ [MissedRowTip(category, tip)]
                                     │ QuizModel.answerSheetTips(for:)
                                     ▼   rowName = tipRowName(category)  (nil off a parse card)
                                 [AnswerSheetTip(rowName?, text)]
                                     ├─▶ Quiz sheet (AnswerSheet → AnswerSheetDetails)
                                     └─▶ History question screen (same function)
Answer ──forEachMissedRow.first──▶ Results miss card (one tip, no row name)
Confusion ──Tip.answering──▶ Stats MistakeExample
```

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `AnswerSheetTip` carries `rowName: String?`, and the lightbulb is chosen by index | a separate `hasLightbulb` flag on each tip | yes | `AnswerSheetTip.swift`, `AnswerSheetDetails.swift` |
| One lightbulb for the whole list, beside the first tip (CHOICE comment) | a lightbulb on every tip | yes | `AnswerSheetDetails.swift` |
| The row name sits on its own line above the tip, in semibold body `inkMuted`, as `rowsMissed` sets axis names | the name inline at the start of the sentence ("**Voice** · A ḍamma…") | yes | `AnswerSheetDetails.swift` |
| Tip spacing goes from `space2` to `space3`, so each name-plus-tip reads as a group | keep `space2` | no | `AnswerSheetDetails.swift` |
| The row name comes from an explicit switch in the app over `JudgementCategory` | a `label` on `JudgementCategory` in SarfQuiz | no | `QuizModel+Sheet.swift` |
| Results keeps one tip, the first missed row's in card order, with no row name (CHOICE comment) | every tip, or the row name too | no | `ResultsModel+Misses.swift` |
| A tall sheet uses the existing scroll (details scroll between the fixed head and Continue); no layout change | cap the tips, or collapse them | yes | `AnswerSheet` |
| `QuizCopy.tipLine` is kept as the one place a tip is worded (rule + " " + example) | word it inside the view | yes | `QuizWording.swift` |

## Tests run with counts

- `swift build --package-path ios/Packages/SarfQuiz`: OK.
- `ios/tools/agent-app-test.sh` on 16 suites: **120 tests passed**. The suites were QuizModelSheetTests, QuizModelTests, QuizCopyTests, ResultsSaidTests, ResultsMissTests,
  AnswerSheetTests, HistoryQuestionModelTests, ConfusionPairsTests, ResultsStreakTests, ResultsMissCardTests,
  ResultsWordingTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsModelTests, HistorySmokeTests and
  QuizComponentsBenchTests.
- Two earlier runs did not pass. The first crashed on the fixtures with no word spec (Needs the owner 2). The second ran 0 tests because of a zsh loop mistake in my script.
- New tests:
  - every row missed gets a tip under its name, in card order;
  - one lightbulb however many tips;
  - eight tips are all drawn;
  - the row name is drawn in semibold;
  - a tip with no row name draws no name;
  - History's tips equal the sheet's.

## Screenshots

Taken in the Awzan Agents simulator, Paper appearance. They are in `docs/max/cards/tipgrid-screens-shots/`:

1. `1-three-rows-missed-tall.png`: a parse card with three rows missed. The tall sheet shows each tip under its row name.
2. `2-three-rows-missed-scrolled.png`: the same sheet with the details scrolled. Continue stays in place and reachable.
3. `3-one-row-missed-tall.png`: one row missed, one tip under its name.
4. `4-history-same-answer.png`: the same answer on History's question screen. Its tips match the sheet's.
5. `5-meaning-miss-no-row-name.png`: Pick the verb from its meaning, answered يَفْتَحُ for "they two (f) opened". The tip shows with no row name.
6. `5a-meaning-miss-cell-none.png`: a meaning miss on another doer or form. The table has no tip for it, so nothing shows and there is no filler.
7. `6-stats-mistake-cards.png`: Stats mistake cards reading `Tip.answering`.

## Not checked

- Night appearance.
- The largest text sizes.
- VoiceOver reading each name and tip as one element.
- The gallery bench screenshot.
- The full app suite.
- A card with six to eight tips in the simulator. I reached three; eight is covered only by a render test.
- When a tip's first line holds Arabic, RunningText's tall Arabic leading widens the gap below the row name. I saw this but left it.
- In screenshot 5 the Arabic example breaks across lines, with the `·` left at a line end. This is RunningText's existing wrapping.
- Stats cards still show the English only (the MistakeCard's existing choice).
- The app was left installed on the agents simulator with Detailed stats switched on.

## Wiring

None.

## Leaves for later

- The next unit deletes the old API (`Tip.shown`, `Tip.first`, `Tip.all`, `TriggeredTip`); nothing in the app or tests calls it now.
- The product spec's tip lines (Needs the owner 1).
- Decide whether the lookup's precondition on a word option with no word spec should become "no tip" (Needs the owner 2).
