# ut4-practice · derived-noun kinds, Iʿrāb in place, the setup pop-up

*Branch `u/ut4-practice` · kind: Logic + Screen · merged at `<commit>` (I fill this in at merge)*

## What was built

1. **Which derived nouns.** `QuizPlan.derivedNounTypes` (ism fāʿil, ism mafʿūl, maṣdar; saved with the plan, and a
   plan saved before this restores with all three). `PlanDraft` holds it (all three on first open) and
   `toggle(_:)`. The pool counts only the ticked kinds; the kind, form and pick builders ask only a ticked kind, and
   the wrong options stay any kind. `derivedPick` is now always live (one kind ticked still leaves "which of four
   words is the ism fāʿil"). On Practice the third card is no longer greyed out for Derived nouns: it holds one chip
   group of the three kinds, and the closed card's pills name the ticked ones. Chart choices and kind choices are both
   kept when the quiz type changes. Dead code removed: `DisclosureAvailability`, the card's dashed unavailable look,
   `PracticeCard.availability` and `shownOpen`, `Pill.isEnabled`, "Charts do not apply to derived nouns."
2. **Iʿrāb stays put.** `ChartScope.mood` is not optional. The Iʿrāb row is always drawn; with no muḍāriʿ its chips
   are off in place and keep their choice, and "Tick muḍāriʿ to choose iʿrāb." is the row's sentence in the same
   slot. Voice does the same. `ChipGroup` reserves the taller of the two sentences.
3. **The setup pop-up.** "This setup asks" is a bottom sheet from a ? button at the end of Practice's title row
   (44pt, VoiceOver "What this setup asks", off until the first count lands). The inline block and the word count
   (figure, unit, spoken summary, count wording helpers) are gone. A setup that gives no question says "Nothing —
   widen the selection" with no rows. The setting `showWhatASetupAsks` now starts on.

Height of the charts section, measured by a test at the ordinary text size and at the largest: the same with muḍāriʿ
on, off, and the amr alone (`PracticeChartScopeSectionTests.theSectionIsAsTallWithTheMudariOffAsOn`). In the
screenshots the Voice row sits at the same y with muḍāriʿ on and off.

## Every sentence worded

| where | sentence |
|---|---|
| third card title (Derived nouns) | Which derived nouns |
| its closed line | Choose which derived nouns to include. |
| its group label | Derived noun |
| its sentence | Select which derived nouns you want to include. |
| its answer with none ticked | No derived noun ticked |
| ? button, VoiceOver | What this setup asks |
| pop-up close button | Done |
| setting note (More) | A ? button on Practice that lists what the quiz will ask. |
| existing, kept | This setup asks; Nothing — widen the selection; Tick muḍāriʿ to choose iʿrāb.; Tick māḍī or muḍāriʿ to choose a voice. |

## Choices made

| choice | what I did | where |
|---|---|---|
| name of the third card's case | kept `PracticeCard.charts`; its title and body change with the quiz type | `PracticeCard` |
| derived-kind pills | Latin names only, like the charts card; no "All three" shorthand | `PracticeCardAnswers.derivedNounTypes` |
| reason text style | the sentence's own `body` style, replacing the sentence, with a hidden copy of the other sentence for height | `ChipGroup(keepingRoomFor:)` |
| title row | outer row centred, the 44pt button makes the title row about 10pt taller when it shows | `ScreenTitle` |
| pop-up size | one detent, measured content height plus the home-indicator inset; scrolls and goes near full height at large text | `PracticeSetupAsksSheet` |
| pop-up close | a visible drag indicator and a Done button | `PracticeSetupAsksSheet` |
| `derivedPick` live rule | `.always`; the parity test now expects this one difference from the JS dump | `QuestionRule`, `RelevanceParityTests` |
| old plan with no kinds | restores as all three, written out in `PlanRestore` | `QuizPlan+Restore` |
| restore report | `PlanAxis.derivedNounType` so a kind that no longer exists is left out and reported | `QuizPlan+Restore`, `HistoryWording` |

## Needs the owner

- The Iʿrāb chips that are off keep their choice in the data, but a dashed off chip does not show a tick, so a student
  cannot see which endings they had. Same as Voice already did. Say if you want the choice to show faintly.
- The sentences in the table above are drafts.

## Tests run

- SarfQuiz, filtered: `DerivedNounTypesTests` 11 passed; plan, restore, draft, rule, relevance, count, walk and chart
  suites 103 passed in 9 suites; a broad filter of 296 tests in 65 suites found 3 failures from `derivedPick` going
  `.always`, fixed; `NotAskedKindTests`, "Relevance matches" (11) and `RelevanceParityTests` (5) passed after. The
  broad filter was not re-run whole.
- App: 20 suites, 182 tests, 0 failures (`PracticeScreenCardsTests`, `PracticeCardTests`,
  `PracticeChartScopeSectionTests`, `PracticeCardAnswersTests`, `PracticeWordingTests`, `PracticeSetupAsksSheetTests`,
  `PracticeDerivedNounTypeSectionTests`, `SetupAsksBlockTests`, `ChartScopeTests`, `DisclosureCardTests`,
  `ScreenTitleTests`, `ChipGroupTests`, `PillTests`, `MoreModelTests`, `MoreStudySectionTests`, `MoreWordingTests`,
  `SettingsTests`, `PracticeHomeBenchTests`, `PracticeModelRecountTests`, `HistoryWordingTests`).
- Screenshots in `ut4-practice-shots/`: derived card open, charts open with muḍāriʿ on and off, the pop-up (light, night,
  largest text), the first open Practice screen.

## Not checked

- Not the whole app suite or whole package suites (light testing by brief).
- Not VoiceOver by ear, only the label in code.
- The pop-up leaves about 30pt of empty room under its rows; I did not find why the measured height runs over.
- FUTURE FIX, setup rows at the largest text size: "ASKED" and "NOT ASKED" are cut to "AS..." and "NO..." by the fixed
  label column (`SetupAsksBlock`).
- FUTURE FIX, `ChipGroup hint`: no Practice group passes a hint now; removing the parameter touches Tables' Compare
  editor, which this unit stays out of.
- FUTURE FIX, kinds in the history setup line: a derived-noun session's line does not say which kinds it asked.
- `DoerQuestionStyle` and the recount's doer argument are untouched.
