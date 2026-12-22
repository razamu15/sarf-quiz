# Unit `foundation`: the coverage model, its store, and the wiring

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-foundation`, branch `u/nsf-foundation`.
Read `docs/max/NSF_BRIEF.md` first; its section "The one new idea: coverage" is your specification. Four units wait
for this one, so **build the public shapes first, commit them, then fill in and test**. Behaviour with `nil`
coverage must be exactly today's: every existing test passes unchanged except where a signature gained a parameter.

## Build, in this order

**1. SarfCore.** `RootForm.isCommon`, decoded from `common`. Absent means not marked. `common: false` written out is
an error, as an empty `ismAla` is. The in-code initialiser gains `isCommon: Bool = false`.

**2. SarfQuiz, folder `Sources/SarfQuiz/Coverage/`**, one type per file.
- `StudentLevel`, `CoveredTable`, `CoveredVerbs`, `Coverage`, `CoveredChoices`, `VerbRange`, `CoverageExamples`, as
  the common brief lists them.
- A written-out table from each `CoveredTable` to what it adds to a plan:
  `past` māḍī maʿrūf · `present` muḍāriʿ maʿrūf marfūʿ · `mansubAndMajzum` muḍāriʿ manṣūb and majzūm ·
  `command` amr · `passivePast` māḍī majhūl · `passivePresent` muḍāriʿ majhūl · `derivedNouns` no chart, it offers
  the derived-noun quiz.
- `Coverage.choices` unions those. Record this as a named `ACCEPTED TRADE-OFF` where it is computed: the plan's axes
  are a cross product, so a student who covered the passive of one tense only, with both tenses ticked, can be asked
  the other tense's passive.
- The first list folds groups. Put the fold in data, in SarfQuiz, so the list and Home agree: Sound = sālim;
  Doubled = muḍāʿaf; Weak = mithāl, ajwaf, nāqiṣ, lafīf (as `DrillPreset.mutall` has them); Hamzated = mahmūz, a row
  of its own. A fold with no playable type is not offered, the rule Practice's chips already follow.
- `Coverage.startingPoint(for:)`. Advanced holds every `CoveredTable`, every `VerbType`, and the forms Practice
  offers (move `PracticeFormSection.offeredForms` to SarfQuiz as the one list, and have Practice read it).
- Mutators, `coversEverything(playableTypes:)`, and the not-covered-yet reads (tables in order; groups; forms).
  Adding a group or a form while on `.commonVerbs` moves to `.verbTypes` holding sālim plus what was added.
- `VerbRange` on `QuizPlan` (stored; a saved plan without it restores as `everyVerb`, which is what those sessions
  drew from). The pool's walk, under `commonVerbs`, keeps a verb only when its own form's record is marked common.
- `PlanDraft`: holds a `verbRange`; `plan(playableTypes:covered:)`; `follow(_:after:)`. Update every caller.
- `SessionKind.coveredMix` (`"coveredMix"`), every switch answered: a run treats it as it treats `.preset`; its
  setup name is a wording draft ("What you’ve covered").
- `Coverage.quickPracticePlan(playableTypes:)`: `identify`, `DrillPreset.wordsPerDrill` words, from `choices`.
- `CoverageExamples.make(lexicon:conjugation:)`: for each table the first three words of كتب's chart (the two
  mood tables and the derived nouns: choose three, say which on your card), and the citation forms of the first
  three common verbs in the lexicon's order. A word that can't be made is left out, never stood in for.
- Glossary terms for `CoveredTable` and `StudentLevel` beside the other terms in `Glossary/`.

**3. The app.**
- `Awzan/Services/Coverage/`: `CoverageStore` and its storage protocol, modelled on `GuidesSeen` and
  `GuidesSeenStore`. JSON under the key `coverage`, the level's raw value under `coverage.startingLevel`. A stored
  value that can't be read is `nil`, so the student is asked again; say so in a `CHOICE` comment.
- `AppModel`: `coverage`, `coverageExamples`, `coverageVisit` (always `nil` for now) and, in
  `Awzan/Features/StartingPoint/AppModel+StartingPoint.swift`, `openCoverageList()` setting `.fromApp`.
  `Awzan/App/CoverageVisit.swift`: `firstLaunch`, `fromApp`. `AppModel.load` gains `coverageStore:` defaulting to
  an in-memory store; `AwzanApp` passes `UserDefaults.standard`.
- `PracticeModel` gains `coverage: @MainActor () -> Coverage?` and passes `coverage()?.choices` wherever it makes a
  plan. `PracticeScreen` gains `coverageStore`, `coverageExamples`, `openCoverageList`, wired in `RootView`; it
  does not use them yet. `PracticeSetupAsksSheet` and any other `plan(playableTypes:)` caller follow.
- `Awzan/Features/Coverage/NotCoveredYetSheet.swift`: a stub view with its final initialiser
  `(topic: NotCoveredYetTopic, coverage: CoverageStore, examples: CoverageExamples, playableTypes: [VerbType],
  seeWholeList: () -> Void, close: () -> Void)` and `NotCoveredYetTopic` (`tables`, `verbs`). Its body is one line
  of text; the `sheet` unit replaces it.

## Tests

SarfQuiz: each starting point; the table of tables; `choices`; the mutators, including leaving the common set;
`plan(covered:)` narrowing and `nil` narrowing nothing; `follow`; the pool under `commonVerbs` with roots built in
code; a plan saved without `verbRange` restoring as `everyVerb`; the saved names pinned. App: `CoverageStore` with
an in-memory store (set, update, forget, unreadable data), and that `AppModel.load()` has no coverage.
Run your own suites, `swift build` of both packages, and one app build (an app test of your store's suite does it).
No screenshots: this unit draws nothing.

## Done when

The branch builds, your suites pass, and your final message lists every public name and signature the other units
will call, exactly as it is in the code.
