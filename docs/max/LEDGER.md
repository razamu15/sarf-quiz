# Ledger

Every choice an agent made that the docs had not settled, and every decision you made. I copy choices in from the
cards when I merge.

- **Read the rows where "Built on?" is yes before the next wave starts.** After that, a veto means redoing the units
  built on it.
- **Skim the rest.**
- **To veto,** tell me the row numbers in chat. I undo them in the next merge.

## Decided

Your decisions. Every agent brief carries these.

| # | Decision | When |
|---|---|---|
| D1 | Work lands in `max`, in its own folder. I merge into it twice a day, at noon and 6 pm (the plan's example times; tell me if you want others). `main` moves forward after each walkthrough, when you say go. | 2026-11-04 |
| D2 | A skeleton makes agents wait, but only for the seven new shapes. | 2026-11-04 |
| D3 | One workflow per wave. Any unit you want to steer can run as its own session instead. | 2026-11-04 |

## Choices

| # | Unit | The choice | Instead it could | Built on? | Where | Veto |
|---|---|---|---|---|---|---|
| 1 | S2.1 | A word's place is one enum, `WordPosition`: `.chartCell(shape, slot)` or `.derivedNoun(type)`. The flat facts are computed. | nine optional fields, as the JS has them | yes — S2.2, S7.1 | `WordSpec.position` | |
| 2 | S2.1 | The field is `derivedNounType`, after its type | `derivedKind`, as the spec and `ARCHITECTURE` say | yes — S7.1 | `WordSpec.derivedNounType` | |
| 3 | S2.1 | `form`, not `formId` | `formId`, as the JS has it | yes | `WordSpec.form`, `QuizPlan.forms` | |
| 4 | S2.1 | A plan's axes are `Set`s, saved as lists in case order | arrays in the order the student ticked | yes — S3.1, S5.1 | `QuizPlan` | |
| 5 | S2.1 | The parse quiz's saved id is `identify`; "Parse the word" is only its label | rename the id to `parse`, which is also a rule's name | yes — every saved answer | `QuizType.identify` | |
| 6 | S2.1 | A slot is not checked against its tense; the engine answers `nil` for a cell that doesn't exist | a failable init on `WordSpec` | no | `WordPosition.chartCell` | |
| 7 | Wave 0 | S2.1 was committed on its own branch, not on `main`, and `max` was cut from it. `main` stays at S0.8 until you say go. | commit S2.1 on `main` first, as the plan said | yes — everything | branch `worktree-s2-1-wordspec-quizplan` | |
