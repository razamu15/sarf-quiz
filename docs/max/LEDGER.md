# Ledger

The choices agents made that the docs had not settled, and every decision you made. I copy choices in from the cards
when I merge. A choice nothing builds on stays on its card; each unit's line at the bottom says how many.

- **Read the rows where "Built on?" is yes before the next wave starts.** After that, a veto means redoing the units
  built on it.
- **Skim the rest.**
- **To veto,** tell me the row numbers in chat. I undo them in the next merge.

## Decided

Your decisions. Every agent brief carries these.

| # | Decision | When |
|---|---|---|
| D1 | Work lands in `max`, in its own folder, merged twice a day. `main` moves forward after each walkthrough, when you say go. | 2026-11-04 |
| D2 | A skeleton makes agents wait, but only for the seven new shapes. | 2026-11-04 |
| D3 | One workflow per wave. Any unit you want to steer can run as its own session instead. | 2026-11-04 |
| D4 | A unit gets at most three fix rounds. A break still uncaught after the third is named under *Not checked* on its card, with the reason, and the unit merges. | 2026-11-05 |
| D5 | An engine names sālim's tables for what it shares with sālim: `SalimGrammar.stems(for:)` and `SalimGrammar.ending(_:_:)`. It never copies them. Muḍāʿaf's copied stems switch to naming sālim's. | 2026-11-07 |
| D6 | The Question and Answer, pool and saved-records skeletons stand as written, every default included. That settles: the Home drills port the JS as it is; the Form row shows every form in the pool, as the JS does; the iʿrāb row counts moods, not mabnī (pool 15); chips in case order (pool 18); a verb's derived nouns sit on `ConjugationService` from SarfQuiz (pool 1c); *Same setup again* saves `replay` (records 4); `endedAt` is kept (records 20). | 2026-11-07 |
| D7 | No veto on ledger rows 1–46. | 2026-11-07 |

## Choices

| # | Unit | The choice | Instead it could | Built on? | Where | Veto |
|---|---|---|---|---|---|---|
| 1 | S2.1 | A word's place is one enum, `WordPosition`: `.chartCell(shape, slot)` or `.derivedNoun(type)`. Tense, voice, mood, slot and noun type are read off it. | nine optional fields, as the JS has them | yes — S2.2, S7.1 | `WordSpec.position` | |
| 2 | S2.1 | The field is `derivedNounType`, after its type | `derivedKind`, as the spec and `ARCHITECTURE` say | yes — S7.1 | `WordSpec.derivedNounType` | |
| 3 | S2.1 | `form`, not `formId` | `formId`, as the JS has it | yes | `WordSpec.form`, `QuizPlan.forms` | |
| 4 | S2.1 | A plan's axes are `Set`s, saved as lists in the order the types declare their cases | arrays in the order the student ticked | yes — S3.1, S5.1 | `QuizPlan` | |
| 5 | S2.1 | The parse quiz's saved id is `identify`; "Parse the word" is only its label | rename the id to `parse`, which is also a rule's name | yes — every saved answer | `QuizType.identify` | |
| 6 | S2.1 | A slot is not checked against its tense; the engine answers `nil` for a cell that doesn't exist | a failable init on `WordSpec` | no | `WordPosition.chartCell` | |
| 7 | Wave 0 | S2.1 was committed on its own branch, not on `main`, and `max` was cut from it. `main` stays at S0.8 until you say go. | commit S2.1 on `main` first, as the plan said | yes — everything | branch `worktree-s2-1-wordspec-quizplan` | |
| 8 | Wave 0 | Prep ran as four agent units (engines, app, design, the skeleton), each with its own card and checker | one prep card written by me, as the plan said | no | `docs/max/cards/prep-*.md` | |
| 9 | prep-engines | The verb-ending classes are two enums read off the slot: `slot.madiEndingClass` (`.sakin`, `.mutaharrik`) and `slot.mudariEndingClass` (`.murab`, `.mabni`). The command has none; an engine reads the muḍāriʿ one for it. | one four-case `SeegahType`, read as `slot.seegahType(in: tense)` | yes — R2, R5, S3.2 | `SharedGrammar.swift` | |
| 10 | prep-engines | The mood-bearing slots are `PronounSlot.marksMoodOnLastRadical`, named for why they differ | `hasDistinctMoods`, named for what a student sees | yes — R6 | `SharedGrammar.swift` | |
| 11 | prep-engines | The muḍāriʿ class and the mood-bearing slots stay two facts, as in the JS | one three-case "how this slot marks its mood" | yes — R2, R6 | `SharedGrammar.swift` | |
| 12 | prep-engines | All three are internal to `SarfCore`, with a `FUTURE FIX` for the parse card | public now | yes — S3.2 | `SharedGrammar.swift` | |
| 13 | prep-engines | An engine's parity test builds the service with `withEngine`: the new engine for its group, every other group as `engineBacking` says, still working after the switch. The comparison walks a whole `VerbTypeGroup`. | the corpus stand-in for every other group; refuse a group already switched on | yes — every engine's parity test | `ConjugationService+WithEngine.swift`, `CorpusComparison.swift` | |
| 14 | prep-app | A fixture is read by its whole file name as raw `Data`, from a folder copied as it is | a bare name with `.json` assumed; a typed decode | yes — every fixture test | `Fixture.data(named:)` | |
| 15 | prep-design | Shadows are generated into `MidadShadow.swift` and cast with `.midadShadow(.raised, in: shape)`, from the shape, as a CSS box-shadow does | SwiftUI's `.shadow(color:radius:x:y:)`, which can't draw the focus ring | yes — D3-0 and every component with a shadow | `MidadShadow.swift` | |
| 16 | prep-design | A CSS blur of B becomes a SwiftUI radius of B / 2. Reasoned, not measured. | radius B, as `WordBar`'s hand-drawn shadow uses | yes — D3-0, which measures it | `MidadShadow.swift` | |
| 17 | skeleton-qa | Twenty choices, from the typed option key to Results' vocabulary. They are the skeleton page's *Decisions* section: read them there. | — | yes — the whole quiz | `docs/max/skeletons/question-and-answer.md` | |
| 18 | r3a | `seatHamzas` takes and returns `String`. An engine with no word doesn't call it. | `String?` in and out, as the JS has it | yes — R3, R4, R6 | `HamzaSeating.seatHamzas(_:)` | |
| 19 | r3a | The JS name `seatHamzas` is kept, under a `HamzaSeating` enum | `HamzaSeating.seat(_:)` | yes — R3, R4, R6 | `HamzaSeating.swift` | |
| 20 | d3-0 | An answer's look depends on the surface it sits on: its fill, ink and shadow, as the CSS draws them | one look per state, as the spec's table has it | yes — D3a | `AnswerState.fill(on:)` | |
| 21 | d3-0 | The untouched state is `untouched` | `none`, as the spec writes it, which reads as `Optional.none` | yes — D3a | `AnswerState.untouched` | |
| 22 | d3-0 | `AnswerState` turns right-and-picked into a state: `graded(isPicked:isRight:)`, `ungraded(isPicked:)` | the quiz model works out the four cases itself | yes — S4.10 | `AnswerState` | |
| 23 | d3-0 | One `VerdictMark` for every ✓ and ✕, with its colour | a symbol and a colour at each use | yes — D3a, D3b | `VerdictMark.swift` | |
| 24 | d3-0 | `SignText` marks a `Set<Int>` of letter positions. A position past the end marks nothing. The tint is `SignStyle.lettersOnTint`. | a list of ranges; the diff draws its own tint | yes — D3b | `SignText`, `SignStyle` | |
| 25 | d3-0 | A regular segment has the design's 8pt side padding, and the whole segment takes the tap | Tables' segments as they were, where only the text took the tap | yes — Tables | `SegmentedRow` | |
| 26 | d3a | The views are `AnswerOptionButton` and `AxisGroup`, because SarfQuiz already has `AnswerOption` and `AxisRow` | the brief's names, with `SarfQuiz.` written before the models | yes — the quiz screen | those files | |
| 27 | d3a | One `Chip` with two roles, `.choosing` and `.answering` | a separate `AnswerChip` view | yes — the parse card | `ChipRole` | |
| 28 | d3a | The design system has its own `AnswerPicking` (`one`, `many`). The screen maps SarfQuiz's `SelectionRule` onto it. | `showsTickBox: Bool` | yes — the parse card, the options | `AnswerPicking.swift` | |
| 29 | d3a | A chosen chip that is disabled is faint and dashed, not filled, and keeps its select border | keep the select fill, which hides its faint label | yes — Practice's iʿrāb row | `ChipRole.fill` | |
| 30 | d3a | `AxisLevel` (`.top`, `.under`) and `AxisStack` are shared by the parse card and ChartScope. `AxisGroup` takes an optional hint. | `isUnder: Bool`; each screen writes its own stack | yes — the parse card, ChartScope | `AxisLevel.swift`, `AxisStack.swift` | |
| 31 | d3a | `ParseAxes` takes plain rows. Each chip carries `isPicked` and its own tap. The screen passes a row's note. | generic ids with a picked set per row | yes — the parse card | `ParseRow`, `ParseChip` | |
| 32 | d3a | The screen owns the typed field's focus and its `…` placeholder. `TypedAnswerField.canCheck(_:)` is the one blank-word rule, and Check uses it too. | the field focuses itself; the quiz model ignores a blank Return | yes — the quiz screen | `TypedAnswerField` | |
| 33 | s4-1 | The particle table lives in SarfCore. Its English, and all of `MeaningService`, live in SarfQuiz, because SarfCore has no display text. | both in `SarfCore/Meaning`, as `TECHNICAL_PLAN` places them | yes — S4's meaning builder | `GoverningParticle.swift`, `Meaning/` | |
| 34 | s4-1 | "Form II" is `VerbForm.name`, typed out for each form | built from the saved id as `"Form \(rawValue)"` | yes — the builders and pills | `VerbForm.name` | |
| 35 | s8a | `AWZAN_TAB` opens a tab by name: `home`, `practice`, `tables` or `more`. Any other name stops the app. | raw values on `AppTab` | yes — the screenshot script | `AppRoot.launchName(of:)` | |
| 36 | skeleton-records | Twenty choices, from one index row per answer to keeping `endedAt`. They are the skeleton page's section f: read them there. | — | yes — S7.1 + 7.3 | `docs/max/skeletons/saved-records.md` | |
| 37 | skeleton-pool | Twenty choices, from who owns derived nouns to the internal memberwise init. They are the skeleton page's section f: read them there. | — | yes — S3.1–3.3 | `docs/max/skeletons/pool-axes-and-rules.md` | |
| 38 | d3b | A prompt card's content is a design-system enum of its five layouts, and the quiz maps `Prompt` onto it. Its two sizes are `PromptCardSize`. | take `SarfQuiz.Prompt` directly; a `Bool` `isGraded` | yes — S4.11 | `PromptCardContent`, `PromptCardSize` | |
| 39 | d3b | Text arrives as it is shown: a gloss comes with its quotation marks, and the quiz bar's count comes written out (`2 of 5`) | the component adds the marks and formats the count | yes — S4.11, S4.12, the quiz screen | `PromptCardContent`, `AnswerSheet`, `QuizBarProgress` | |
| 40 | d3b | The endless bar carries its *End quiz* label and action. The sheet's two buttons are one optional `AnswerSheetButton` each. Its verdict is a `VerdictMark`. | an optional `onEnd`; a label and an action passed apart; a `Bool` and a colour | yes — the quiz screen | `QuizBarProgress.endless`, `AnswerSheet` | |
| 41 | d3b | A third tip stops the app. Choosing which two is the caller's job. | drop the rest silently | yes — S4.8 | `AnswerSheet.drawnTips` | |
| 42 | d3b | The diff is a typed `AnswerDiff?` slot | a slot for any view | yes — S4.12 | `AnswerSheet.init` | |
| 43 | d3b | `RunningText` is one shared view for English with Arabic in it. `SheetSurface` is one panel for both the sheet and the peek. | each component draws its own | yes — the sheet, the diff, the peek | `RunningText.swift`, `SheetSurface.swift` | |
| 44 | d3b | The caller names the grid's layout, and the cells are checked against it. Cells come in chart order; the column heads come in as text. | read the layout off the cell count; the caller builds the rows | yes — the quiz screen | `ParadigmGridLayout`, `ParadigmGrid.init` | |
| 45 | d3b | The peek's motion and the sheet's haptic belong to the quiz screen | built into the components | yes — the quiz screen | `FullTablePeek`, `AnswerSheet` | |
| 46 | d3c | A list group is the design system's own bordered box, not SwiftUI's `List`, as the plan's Appendix B default says | `List` with `.insetGrouped` | yes — the More screen (S8b) | `ListGroup` | |

**On their cards, built on by nothing:** prep-engines 1 · prep-app 6 · prep-design 13 · r3a 4 · r3 6 · r2 10 · r5 12 ·
s4-1 17 · s8a 17 · d3-0 16 · d3a 16 · d3b 25 · d3c 28.
