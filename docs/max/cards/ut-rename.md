# ut-rename · "Parse the word" reads "Break down the word"

*Branch `u/ut-rename` · base `15ac1dd5` · kind: Wording · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

- **D-82 is a guess at the next free decision number.** `product-spec/DECISIONS.md` ended at D-81 here. If another unit
  also adds a row, one of the two renumbers at merge.
- **The Stats quiz-type switch does not exist in the app yet.** `QuizType.shortLabel` ("Breakdown") is changed, but
  nothing draws it today (`SegmentedRow(StatsAndHistorySegment.segments…)` is the Stats | History switch, not the
  quiz-type one), so there is no screenshot of it and no VoiceOver reading to follow. When it is built it should pass
  `spokenName: quizType.term.english`, as Home's switch does with `$0.term.english`, which reads "Break down the word".
  `SegmentedRow`'s comment now says so.
- The Practice, Results and History rows each hold at the sizes shown. At the largest text size
  (accessibility5) the History row's subtitle wraps onto more lines than before; it does not clip.

## What it is

Only what a person reads changes: the quiz type's name, the quiz heading and Stats' one-word label. The Arabic name
`تَحْلِيل صَرْفِي`, `QuizType.identify`, `ParseAxis`, `parseQuestion` and every other name in the code stay.

## Files

- `ios/Packages/SarfQuiz/Sources/SarfQuiz/Glossary/QuizTerms.swift`: `QuizType.term` (.identify), `QuizType.shortLabel`
  (.identify) and `Question.ask` (.parse), plus their doc examples. Nothing else in the file.
- `ios/Awzan/Features/Stats/StatsWording.swift`: `noDoerAnswers` reads "Break down the word's doer row fills this in."
- `ios/Awzan/Features/Practice/PracticeQuizTypeRow.swift` and its preview; `Gallery/PracticeHomeBench.swift`,
  `Gallery/StatsComponentsBench.swift`: the drawn name and sample rows.
- `ios/Awzan/DesignSystem/Components/SegmentedRow.swift`: comment now `Breakdown` is read as `Break down the word`.
- Doc-comment examples that quote the screen (Practice, Quiz, Results, History, Stats, More debug seed, Services,
  `SarfQuiz` `QuizType.swift` and `PlanDraft.swift`); column-aligned diagrams were re-aligned.
- Tests that assert the strings: `QuizTermsTests`, `SessionRowTests`, `StatsModelTests`, `ResultsWordingTests`,
  `HistoryWordingTests`, `HistoryListModelTests`, `HistorySessionModelTests`, `PracticeCardAnswersTests`,
  `PracticeQuizTypeRowTests`, `PracticeQuizTypeSectionTests`, and the comments in six more test files.
- `product-spec/`: `screens/01-home`, `02-quiz`, `03-practice`, `05-results`, `reference/questions.md` use the new
  words; `DECISIONS.md` gets **D-82** (section "Decided after user testing, 2026-12-06"), and D-12, D-35, D-79 point
  to it. `docs/ARCHITECTURE.md` names none of these strings (it describes the web prototype), so it is unchanged.

## Every sentence worded

| Where it shows | Words |
|---|---|
| Quiz type name (Practice card and pills, Results setup label, History rows and header, Home drill pill) | Break down the word |
| Quiz screen heading, and History's question heading | Break down this word |
| Stats switch label (not drawn yet) | Breakdown |
| Stats empty line for the doer chart | Break down the word's doer row fills this in. |

## Choices made

- A test whose bounds-by-difference needed two subtitles of the same line count (`SessionRowTests`, largest text)
  now compares "Today 21:30 · …" with "Today 09:05 · …" instead of "Sun · Write the word", which wraps
  differently now that the word is longer.
- Left alone on purpose: product-spec's D-72 and D-79 rows and the superseded-table row, because they record what was
  decided then; `docs/PARSE_CARD_PLAN_v1.md`, `web-prototype/`, `design/`, `docs/max/` untouched.

## Left as "Parse"/"parse", by reason

- **The code's own names (about 730 identifier hits):** `ParseAxis`, `ParseAxisRule`, `parseQuestion`,
  `QuizParseAnswers`, `ShownParseRow`, `QuestionSamples.parseCard()`, `.parse` cases (about 270 more).
- **Comments and messages about the parse card as a concept (about 475):** "the parse card's rows", "a parse row
  graded right", `Issue.record("not a parse card")`, `preconditionFailure("a parse card has rows")`, the gallery
  caption "a parse card with two rows missed".
- **Test suite names (9):** `@Suite("Parse rows for one word")` and its siblings.
- **Product-spec history:** D-72, D-79 and the superseded row, as above.
- **Plain English, not the label:** "A conjugated word to parse" (`PromptCard`), "the word to parse" (`QuizWordPrompt`),
  "five words to parse" (`HomeModel`), "doesn't parse" (a URL). None is shown to a student.

## Screenshots

In `docs/max/cards/ut-rename-shots/`, each in light (`-light`) and dark (`-dark`) unless noted:
`practice-*` (the question-type card: "Break down the word  تَحْلِيل صَرْفِي" on one line), `quiz-heading-*`
("Break down this word" fits on one line), `history-rows-*` (gallery's real `SessionRow` list: "Today 21:30 · Break down
the word" fits at 360pt width), `home-drill-card-light`. Nothing truncated or wrapped badly. The History rows come from
the gallery bench, not seeded real history. The Stats switch could not be shot (see Needs the owner).

## Tests run

- `swift test --package-path ios/Packages/SarfQuiz --filter QuizTermsTests`: 20 tests passed.
- `ios/tools/agent-app-test.sh` with `SessionRowTests`, `StatsModelTests`, `PracticeQuizTypeSectionTests`,
  `ResultsWordingTests`, `HistoryWordingTests`, `HistoryListModelTests`, `PracticeCardAnswersTests`,
  `HistorySessionModelTests`, `PracticeQuizTypeRowTests`. First run: `SessionRowTests` failed (the wrap, fixed above) and
  the host crashed once inside `ResultsWordingTests` with no crash report. After the fix, `SessionRowTests` and
  `ResultsWordingTests` rerun together and passed. The other seven suites passed in the first run, except any that
  were in the crashed host's restart (it restarted and ran StatsModelTests; the others ran before the crash).

## Not checked

- A real seeded History or Results screen (the gallery row stands in), VoiceOver reading, and the Stats switch.
- `HistoryWordingTests`, `HistoryListModelTests`, `HistorySessionModelTests`, `PracticeCardAnswersTests` and
  `PracticeQuizTypeRowTests` were selected but I did not read their individual lines in the log.
- The full app and SarfQuiz suites.
