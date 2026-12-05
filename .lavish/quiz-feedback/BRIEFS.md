# Briefs to pick up later (2026-12-05)

Both pieces are **built, merged and passing**, uncommitted, in
`/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-qf-merge` (branch `u/qf-merge`, cut from `main` at `54a0efd2`).
Continue there, not in the agents' own worktrees (`u-qf-grid`, `u-qf-details`): those lack the merge and the settings
wiring. Decisions are ledger rows D94–D100 (`docs/max/LEDGER.md`). The reviewed designs and the after-screenshots are in
`.lavish/quiz-feedback/` (`quiz-feedback.html`, `signoff.html`, `after/`).

Tests on the merge: SarfQuiz 893 pass, app 1,271 pass. Your `main` folder is untouched. Nothing is committed.

---

## 1 · Full table row labels (grid)

**What it is.** The paradigm grid in the Full table (Quiz, Results and History) labels its rows. The person
(غَائِب / مُخَاطَب / مُتَكَلِّم over 3rd / 2nd / 1st) spans its rows on the right, the left or not at all. Each row's
gender shows as m / f, a tint, a stripe, or nothing. Three student settings in More → **Full table** choose between
them. Defaults: Right · Both · m / f (D98). Four new gender colour tokens (D99).

**Where it lives.**
- Grid: `ios/Awzan/DesignSystem/Components/ParadigmGrid*.swift`, now split into about 15 files. Read `ParadigmGrid.swift`,
  `ParadigmGridLabelling.swift`, `ParadigmGridRow.swift`, `ParadigmGridLayout.swift` and `ParadigmGridLabelColumns.swift`
  first.
- Wording: `QuizCopy.peekRowHeads` in `Features/Quiz/QuizWording.swift`.
- Tokens: `design/midad/tokens.json` and `tokens.css`, then regenerated `DesignSystem/Tokens/MidadColor.swift` and four
  colorsets (`node ios/tools/generate-tokens.mjs`).
- Settings: `Services/Settings/FullTableSettingValues.swift`, `Settings+FullTable.swift` (the mapping to
  `ParadigmGridLabelling`), `SettingsTable.swift`, `Setting.swift` (new `SettingSection`), and
  `Features/More/MoreFullTableSection.swift`.
- Wiring: `RootView` → `QuizCoverScreen` → `QuizScreen` / `ResultsScreen` (`fullTableLabelling:`), and History through
  `HistoryFullTables.labelling`.
- Gallery pages: `quiz-grid`, `quiz-grid-left`, `quiz-grid-off`, `quiz-grid-command`, `quiz-peek`.

**Open.**
1. **Night is not seen.** The agents' simulator draws the app light, whether through system dark mode or the app's
   Night setting. Check on your phone, or fix the screenshot tool (`FUTURE FIX, dark screenshots`).
2. **Sign-off pending**, from `signoff.html`:
   - V1: `audience` now repeats `section == developer`. Keep both, or drop `audience`?
   - V8: column widths are 56pt for the person and 24pt for m / f.
3. **Choices recorded in D100**, worth knowing:
   - SwiftUI's Grid can't span rows. Each row has an empty person cell, and the label is drawn over those cells after
     layout.
   - VoiceOver says "masculine" / "feminine" for m / f. Gender shown only by colour or stripe isn't announced.
4. More: Label language and Gender sit below the fold on the More tab.

---

## 2 · Structured answer-card facts (details card)

**What it is.** The answer sheet's one-sentence explanation is replaced by structured data, for all six question
types (D96):
- the word, large;
- "from <citation> · Form N";
- one right-to-left line of Arabic facts, each with its English under it (مُضَارِع present · مَعْرُوف maʿrūf ·
  مَرْفُوع marfūʿ · هِيَ she), wrapping and never shrinking;
- then notes: the bāb, several readings, the particle.

Answers saved before this change show as unreadable in History. You accepted that (D97).

**Where it lives.**
- Model: `ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/Feedback.swift` (`word`, `citation`, `facts`, `notes`),
  `FeedbackFact.swift` and `FeedbackFactKind.swift`.
- Builders: `Builders/FeedbackFact+Terms.swift` and the six builders (`ParseQuestion`, `FromMeaningQuestion`,
  `ProduceQuestion`, `DerivedPick/Kind/FormQuestion`).
- View: `DesignSystem/Components/AnswerSheetDetails.swift`, `AnswerSheetFacts.swift`, `AnswerSheetFact.swift`,
  `AnswerSheetFactCell.swift`, and `FlowLayout.swift` (new `isRightToLeft`).
- App glue: `Features/Quiz/QuizModel+SheetFacts.swift`; History in `HistoryQuestionModel` and `HistoryQuestionContent`.
- Tests: the parity tests rebuild the old sentence from the facts (`FeedbackSentence`), which proves nothing was lost.
- Gallery pages: `quiz-sheet`, `quiz-sheet-typed`, `quiz-sheet-right`.

**Open.**
1. **Night is not seen** (same cause as above).
2. **Sign-off pending**, from `signoff.html`:
   - V4: the fact line is packed from the right. Spread it across the width instead?
   - V6: tense reads مُضَارِع, not فِعْل مُضَارِع.
   - V7: Forms II–X keep the "takes no bāb" note.
3. **Choices recorded in D100**, worth knowing:
   - The `form` fact also carries Form I's Arabic full name. The headline shows only the English.
   - Write-the-verb's facts are only the form and the meaning, because its old sentence said no more.

---

## Also pending (not these two)
- The question page (heading, hint, Quit): V2 heading size 30pt vs 24pt, V3 add ", then tap Check." to the
  write-the-verb hint, V5 History shows no hint.
- Where the code goes next: into `main` uncommitted (recommended), committed on `main`, or left in the worktree.
