# Model note 02 — Quiz vocabulary (`SarfQuiz`)

*One section per chunk of [IOS_PORT_PLAN](../IOS_PORT_PLAN.md) S2, appended as each lands. Read in order; the code is
there for when a section raises a question.*

---

## 2.1 · `WordSpec` and `QuizPlan`

**What it is.** The two nouns the quiz is built on that have no behaviour of their own: a word's identity (what a saved
answer says it asked about, forever) and a plan (which words a session draws from, and for how long). Nothing draws a
question yet; 2.2 adds the question types and 3.1 the pool that reads a plan.

```
 QuizPlan ────────────────────────────────▶ (pool, 3.1)           WordSpec   (inside every Question and Answer)
  quizType   QuizType                                              rootKey   "كتب"         a key, never a Root
  tenses     Set<Tense>      ┐                                      form      I … X
  voices     Set<Voice>      ├─ .charts ──▶ [ChartShape]            verbType  .ajwafWaw     granular, copied from the root
  moods      Set<Mood>       ┘                                      bab       .au / nil     copied from the root's form
  forms      Set<VerbForm>                                          position  WordPosition
  verbTypes  Set<VerbType>                                            ├─ .chartCell(shape: ChartShape, slot: PronounSlot)
  length     .fixed(Int) | .endless                                   └─ .derivedNoun(type: DerivedNounType)
     │ encode                       ▲ restore(from:playableTypes:)    flat facts for the saved index, computed:
     ▼                              │  (the only way back)            tense · voice · mood · slot · derivedNounType
  saved JSON  ───────────────────────┘
```

| file (`SarfQuiz/Models/`) | owns |
|---|---|
| `QuizType.swift` | the four quiz types, `identify` · `produce` · `derived` · `fromMeaning` |
| `WordSpec.swift` | `WordPosition`, `WordSpec` and its one-fact-at-a-time accessors |
| `QuizPlan.swift` | `QuizPlan`, `QuizPlan.Length`, `charts`, how a plan is saved |
| `QuizPlan+Restore.swift` | `restore(from:playableTypes:)`, `RestoredPlan`, `DroppedChoice`, `PlanAxis`, `PlanRestoreError` |

**Read in this order:** `QuizPlan.swift` against `quiz-plan.js`, `QuizPlan+Restore.swift` against `planFrom` in the same file,
then `WordSpec.swift` against `word-spec.js`, then the tests.

**What to look for in the diff.**

- **A word's place is one of two things, so it is an enum.** The JS spec has nine fields and two real shapes: a chart cell
  (tense, voice, mood?, slot) and a derived noun (`derivedKind`), with everything else null. Nothing said which was which; the
  quiz screen asks "is `tense` and `slot` set?" to find out. Here `position` says it, and the nine columns the saved index
  wants (`tense`, `voice`, `mood`, `slot`, `derivedNounType`) are computed from it, nil where they don't apply. `mood` is nil
  for a past or a command, which is "does not apply", and the compiler can no longer be handed a past with a mood: the
  chart half is a `ChartShape`, which rejects those, so the same rule judges it when a saved word is read back.
- **The verb type and the bāb are copied when the spec is made.** There is one way to make a `WordSpec`: from a `Root`, a form
  and a position. No memberwise init, so a spec cannot be made whose verb type disagrees with its root. Reading one back
  needs no lexicon (a test reads a spec whose root `ززز` doesn't exist).
- **Axes are sets.** A student ticks tenses; the order they ticked them in means nothing, and two plans that tick the same
  things are `==`. The JS kept arrays in tick order and nothing read the order. A set has no order of its own, so a plan is
  saved as lists in the order of the cases (past, present, command; I … X), and the same plan is always the same bytes.
  `charts` comes out in the Tables order, which is also the order the JS gave for every combination.
- **Every plan field is stated.** The JS `quizPlan()` filled in `identify`, past and present, active, rafʿ, Form I and 10
  for whatever was left out. A plan here has no defaults: the Practice draft (5.1) owns the starting choices.
- **An empty axis admits nothing, all of them.** The JS pool read an empty `forms` or `verbTypes` as "all" and an empty
  tense row as "none", and said so in a FUTURE FIX. The spec's Q-13(a) settles it the second way for every axis, and the type
  now says it. **3.1's pool must read it so**: its `types?.length ? … : playableTypes` fallback is not ported.
- **`planCharts` is a property, and the filter went.** `plan.charts` is `ChartShape.all` filtered by the three axes. The JS
  built shapes in nested loops and then filtered them through `isValidShape`; here every chart is already one of the nine, so
  there is nothing to filter. The command is one chart whatever the voices and moods say. The two voice and iʿrāb builders
  that called it with narrowed axes were retired, so the pool is its only caller.
- **A plan comes back only through `restore`.** `QuizPlan` is `Encodable` and not `Decodable`, like `VerbTypeGroup` is not
  `Codable`: the compiler keeps anyone from reading a saved plan without checking it. `restore` drops what no longer
  exists or is no longer playable and lists each drop (`DroppedChoice(axis: .verbType, value: "naqis_mixed")`), so a
  smaller quiz is never run quietly. The JS formatted the list as strings; the screen words the typed value.
- **`restore` refuses where the JS guessed.** An unknown quiz type was `identify` and a missing `count` was 10; both are now
  an error (`unknownQuizType`, `unreadable`) and the screen says the session can't be replayed. A length below 1 or
  anything that is not a number or `"endless"` is unreadable too.
- **`Length` is saved as `10` or `"endless"`.** The same shape the JS stored, instead of the `{"fixed":{"_0":10}}` Swift would
  have written, because a saved plan is a format. A `fixed` below 1 can't be read; nothing stops one being built in code, and
  the Practice picker offers 5, 10, 20 and endless.
- **The saved shape is pinned.** `WordSpecStorageTests` and `PlanStorageTests` type out the JSON and every key, as the raw
  values of the vocabulary enums are typed out: renaming `chartCell`, `slot` or `verbTypes` is a migration.
- **Mutation-checked:** 23 deliberate breaks (a chart filter wrong in each of the three tenses, a list saved in set order, a
  length of 0 accepted, `endless` spelt another way, an unknown quiz type turned into `identify`, a dropped choice not
  reported or reported on the wrong axis, a tense added from nowhere, the bāb, verb type or root key not copied, a mood or
  voice read wrong, two saved keys renamed, a quiz type's id changed) each fail at least one test. Two were missed the first
  time (a spec that always wrote the root كتب, and a command read as having no voice); the tests check both now. A saved
  key renamed on its own is a compile error, so those two were redone with the rename applied to the tests as well, which
  only the pinned JSON can notice.
- **The exit, stated.** `charts` equals the JS `planCharts` on **all 256 combinations** of the three axes, in the same order
  (a one-off check, not kept: the JS dump is not part of the tests). The kept test compares the same 256 against the rule
  written out by hand. The three chart assertions from `smoke.mjs` are ported; "the same draft gives the same plan" is
  `Set` equality.
- **Counts:** SarfQuiz 45 tests (8 before). SarfCore is untouched.

**Decisions to veto:**

- **`position` against nine flat fields.** Alternatives: (a) nine optional fields as the JS has them, which is what
  `PORT_INVENTORY` and `TECHNICAL_PLAN` sketched, simplest and matches the saved index one for one, but a past with a mood, or
  a noun with a slot, can be built and nothing says which kind a spec is; (b) `shape: ChartShape?` + `slot?` +
  `derivedNounType?`, which fixes the first but still lets a noun carry a slot. Chosen: the enum, with the flat facts
  computed, so the index is still flat columns. Cost: the saved JSON nests (`position.chartCell.shape.tense`). Cheap to undo
  now, a migration after 7.1.
- **The field is `derivedNounType`, not `derivedKind`** (the plan asked 2.1 to settle it). It follows the type. `TECHNICAL_PLAN`
  has the new name. **`product-spec/reference/history-and-stats.md` and `ARCHITECTURE.md` still say `derivedKind`** (they
  describe the prototype and the spec); not edited here.
- **`form`, not `formId`.** A `VerbForm` is the form, not an id, and `Root`, `RootForm` and `ConjugationSpec` already say
  `form`.
- **Sets, not arrays.** Alternative: arrays in tick order as the JS has, so the saved plan shows the order the student
  chose. Sets make plans comparable and the pool's order deterministic, at the cost of one small helper
  (`inCaseOrder`, private to `QuizPlan.swift`). 5.4's chips will want the same order: lift it then.
- **`QuizType.identify`, not `.parse`.** The id is saved in every answer, the label "Parse the word" is the glossary's, and
  the rule that builds the question is also called `parse`, which would read as the same thing. A case is cheap to rename
  (the raw value stays), so this is not a one-way door.
- **A slot is not checked against its tense.** `chartCell(shape: command, slot: 3ms)` can be built; `Tense.slots` is what
  says the command has six rows, and the engine answers nil for the cell. A spec is a coordinate, not a promise that the
  word exists. If something starts to build specs from outside the pool, a failable init is the fix.

**Left for later, named:**

- **`DEFAULT_BAB`'s cousin.** `WordSpec.bab` is `root.bab(for: form)`, so a Form I verb with no bāb recorded would be saved
  with `bab: nil`, like a mazīd form. The lexicon's loader is where "Form I has a bāb" belongs; it is not checked there today.
- **`QuizPlan.Length.fixed(0)` can be built.** See above; if Practice ever builds lengths from anything but its picker, the
  fix is a failable constructor.
