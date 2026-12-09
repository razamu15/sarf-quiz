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

## ff-app-2

### Done

1. **Counts and percentages.** `Features/Shared/NumberWording.swift` (new) holds `count`, `wholePercent` and
   `percent`, moved from `HomeWording` unchanged. The three Stats wording files call it. Both comments are gone.
2. **One quoting rule.** Proved first: a test compared `quotedOnPromptCard`, `QuizCopy.quotedReading` and Tables'
   `quotedAsMeaning` on "to help", "she helps / will help", "to copy; to subscribe" and "". **They agreed on all
   four** (all three were the same one line). Now one `String.quotedAsMeaning` in
   `Features/Shared/String+QuotedAsMeaning.swift`; the prompts, the answer sheet, History, Results and Tables'
   `quotedAsMeanings` call it.
3. **One chart label.** Proved first: a test walked every form and every chart Tables can show (a verb with a
   majhūl where the form has one) and compared Tables' `ChartLine.title` with `FullTableChart.label`. **They
   agreed on all 77 charts, no difference.** Form IX was not compared, since the engine has no chart for it; its
   name is "Form IX" both ways (`VerbForm.name` against `"Form \(rawValue)"`). Now one
   `ChartWording.label(form:tense:voice:mood:)` in `Features/Shared/ChartWording.swift`. Each caller still
   decides the command shows no voice: Tables in `showsVoice` as before, the peek in `FullTableChart.label`.
4. **CategoryAccuracy's home.** `Accuracy.swift` only names it in a doc comment; only Results reads it. Moved to
   `Features/Results/CategoryAccuracy.swift`. The CHOICE in `ResultsModel` ("the app's CategoryAccuracy, not a
   Results type") is removed, since it is now a Results type.
5. **An unread date.** Nothing in the app or tests read `readAt`. Dropped from `StatsSnapshot`, from
   `read(from:calendar:)`, and from `StatsModel`'s `readHistory`. The model's `now` still dates a reset.

### Not done and why

Nothing. Changed tests, no assertion weakened: the number, quoting and chart-label assertions moved to
`NumberWordingTests`, `QuotedAsMeaningTests` and `ChartWordingTests` under the new names. `QuizPeekModelTests` now
expects the literal label. Six Stats test files lost their `readAt:` argument. `LEDGER.md` row 119 and older
cards still name the removed comments; not touched.

### Tests run

`agent-app-test.sh` on 29 suites (every suite touched, and those of the changed callers): 236 tests passed, TEST
SUCCEEDED. The proof run before the merges: 2 tests passed.

### Names chosen

`NumberWording` (enum); `String.quotedAsMeaning` (kept Tables' name) in `String+QuotedAsMeaning.swift`;
`ChartWording.label(form:tense:voice:mood:)`; tests `NumberWordingTests`, `QuotedAsMeaningTests`,
`ChartWordingTests`.

### Not checked

`ChartWordingTests` expects exactly 77 charts; a lexicon or engine change (say, Form IX gaining charts) will need
that number updated. `docs/max/MAP.md` was not updated. The whole app suite was not run.
