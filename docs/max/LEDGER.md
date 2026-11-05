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

**On their cards, built on by nothing:** prep-engines 1 · prep-app 6 · prep-design 13.
