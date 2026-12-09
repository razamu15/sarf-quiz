# Future-fix tidy-up, app tests

## ff-app-1

### Done

1. **One test word-spec maker.** `AwzanTests/LexiconWordSpecs.swift` (new) makes the word spec for every test and
   loads the lexicon once. The copies in `QuizPromptWords` (file deleted), `HistoryContainer`, `QuizModelQuestions`
   and `ResultsAnswers` are gone, and every call site names `LexiconWordSpecs.wordSpec`. `QuizModelRuns.lexicon()`
   had no caller left and is removed. The preview's copy in `QuizPromptPreview.swift` stays, with one plain line
   saying why.
2. **One pixel scan.** `AwzanTests/RenderedViewScan.swift` (new) walks the pixels once (`scan(isHit:)`, and
   `scan(color:tolerance:)` for a colour) and returns area, bounds, span and longest run. `area(of:)`,
   `bounds(of:)`, `span(of:)`, `longestRun(of:)` and `difference(from:)` read their value from it. The five
   walked the same grid (a third of a point, rows top to bottom, same hit test), so nothing else changed.
3. **Previews name the doer style.** `QuizScreenPreviews.swift` and `ResultsScreen.swift` (the preview helper)
   pass `doerQuestionStyle: .pronoun` themselves; `QuizRun+PreviewStart.swift` is deleted. Two call sites.

### Not done and why

Nothing left undone. Two comments' claims were not quite true, noted here:

- `ResultsAnswers` had a fourth word-spec copy that the `FUTURE FIX` comment did not name. Its bytes matched the
  others, so it was merged too.
- The `PreviewStart` comment said some app tests start a run through that extension. They do not: the tests
  call their own `PronounCardRunStarts` (same signature, in the test module). That file's comment pointing at
  the app's copy is removed. The tests were left as they were.
- `runs(of:downAt:)`, `runs(of:acrossAt:)` and `contains(_:)` still resolve their colour and scan on their own.
  They were not among the five, and they walk differently (along a line, or native pixels).

### Tests run

`ios/tools/agent-app-test.sh <worktree>` with `-only-testing` for the 78 suites that use a word-spec maker, a
rendered-view helper, or the sample builders over them: 547 tests in 78 suites passed, TEST SUCCEEDED. No
assertion was changed.

### Names chosen

- `LexiconWordSpecs` (enum, `AwzanTests/LexiconWordSpecs.swift`) with `wordSpec(_:_:_:)`.
- `PixelScan` (struct) and `RenderedView.scan(isHit:)`, `RenderedView.scan(color:tolerance:)`
  (`AwzanTests/RenderedViewScan.swift`).

### Not checked

Preview rendering of the two edited previews (they compile; nothing was drawn). The whole app suite was not run.
