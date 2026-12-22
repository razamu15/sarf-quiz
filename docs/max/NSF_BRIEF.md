# New student flow: common brief

Every agent on this build gets this page plus its own unit brief in `docs/max/nsf/<unit>.md`. The unit brief says
what to build and wins where the two differ. iOS only, except the `lexicon` unit.

## What is being built

A teacher said the app is built for someone who already knows ṣarf. The owner's answer: the app asks a new student
where they are, starts them with only what they have covered, and lets them add each topic when it has been taught.
Nothing is locked. There are no numbered levels. An advanced student gets today's app.

The screens, in the order a student meets them:

| | Screen | Beginner | Intermediate | Advanced |
|---|---|---|---|---|
| 1 | Welcome | same for all: the example is كَتَبُوا, asked as tense, gender, person, number | | |
| 2 | Where are you in ṣarf? | same for all: three cards, one sentence each, Continue | | |
| 3 | What have you covered? | two big tick cards (past ticked, present), "Common verbs" | Charts rows, Kinds of verb rows, a Forms row | every section, all ticked, sections fold, select-all |
| 4 | Home | one table by name and first words, Start | names of the tables covered, Start gives a mix | today's Sound · Weak · Mazīd card |
| 5 | Practice | only covered choices on each card, then one closed line "Not covered yet · … ›" | same | today's cards, no line |
| 6 | A question | unchanged code: a short card already asks the doer as gender, person, number | | |
| 7 | Adding a topic | a sheet behind the closed line: the next table with its first three words and Add | same | nothing to add |

**The mock-ups.** `docs/max/nsf/mocks/y*.png` are the owner-approved page, top to bottom (y1 the idea and Welcome,
y1100 the level question, y2200 the three lists, y3300 Home, y4400 Practice and a question, y5500 adding a topic).
Its source, with the exact words, is `/Users/saad/Desktop/sarf-quiz-app/.lavish/new-student-flow/index.html`, and
the longer design history is `/Users/saad/Desktop/sarf-quiz-app/.lavish/beginner-ramp/index.html` (neither is in
your worktree; read them by that path). A mock-up gives the layout and the words. The app's design system
(`ios/Awzan/DesignSystem`, `design/midad/`) decides sizes, colours and spacing; where they differ, use the design
system and say so on your card.

## The one new idea: coverage

What the student has covered is one value, `Coverage`, saved on the device. Every screen reads it; nothing stores
"beginner". `nil` means the student was never asked, and then every screen behaves exactly as it does today (this is
what every existing test and screenshot launch sees).

The `foundation` unit builds these. Other units call them and do not redefine them. Names are final unless your
brief says otherwise; signatures may gain a parameter, so read the code once it is in your worktree.

**SarfCore**
- `RootForm.isCommon: Bool`, from `"common": true` on a form's record. Written only when true.

**SarfQuiz** (`Sources/SarfQuiz/Coverage/`)
- `StudentLevel`: `beginner`, `intermediate`, `advanced`. Only picks a starting point.
- `CoveredTable` (CaseIterable, in teaching order): `past`, `present`, `mansubAndMajzum`, `command`, `passivePast`,
  `passivePresent`, `derivedNouns`. Seven. Each has a glossary term (English name, Arabic).
- `CoveredVerbs`: `.commonVerbs` (the short set of common sound verbs) or `.verbTypes(Set<VerbType>)` (engine types).
- `Coverage` (Hashable, Sendable, Codable): `tables: Set<CoveredTable>`, `verbs: CoveredVerbs`, `forms: Set<VerbForm>`.
  - `Coverage.startingPoint(for: StudentLevel)`: beginner = past · common verbs · Form I; intermediate = past,
    present, manṣūb and majzūm · sālim and muḍāʿaf · Form I; advanced = every table, every verb type, every
    offered form.
  - mutators the sheet and the lists use: cover or uncover a table, a verb-type group (expanded to engine types),
    a form. Adding a kind of verb or a form while on `.commonVerbs` leaves the common set for all sound verbs.
  - `coversEverything(playableTypes:)`, and what is not covered yet, per axis.
  - `choices: CoveredChoices`: the tenses, voices, moods, forms, verb types and `VerbRange` the coverage offers, and
    whether the derived-noun quiz is offered.
  - `quickPracticePlan(playableTypes:)`: Home's mix, five parse cards on what is covered.
- `VerbRange`: `everyVerb`, `commonVerbs`. A new field of `QuizPlan`; the word pool honours it.
- `PlanDraft.plan(playableTypes:covered:)`: the draft's choices, narrowed to what is covered (`nil` narrows nothing).
  `PlanDraft.follow(_:after:)`: after coverage changes, ticks what was just covered, drops what no longer is, and
  fills an axis left with nothing.
- `SessionKind.coveredMix`: a Home quick practice on what is covered. Saved as `"coveredMix"`.
- `CoverageExamples`: the first three words of each table for كتب (كَتَبَ كَتَبَا كَتَبُوا), and three common verbs.

**The app**
- `CoverageStore` (`Awzan/Services/Coverage/`, `@Observable`): `coverage: Coverage?`, `startingLevel: StudentLevel?`,
  set, update, forget. `AppModel.coverage` holds the one. `AppModel.load` takes an in-memory store by default, so
  tests see `nil`; only `AwzanApp` hands in the device's.
- `AppModel.coverageExamples`, `AppModel.coverageVisit: CoverageVisit?`, `AppModel.openCoverageList()`.
- `NotCoveredYetSheet` (`Awzan/Features/Coverage/`): the sheet behind the closed line. `foundation` leaves a stub
  with its final initialiser; `sheet` fills it; `home` and `practice` present it.
- `PracticeModel` and `PracticeScreen` are handed the coverage, the examples and `openCoverageList` by `foundation`.

**Design-system parts** (`parts` unit, plain values in, no SarfQuiz types): `ExampleWordsRow`, `TopicCard`,
`TickRow`, `TickSection`, `LevelCard`, `NotCoveredYetRow`.

## Who owns which files

A unit changes only its own area. Needing a file outside it is a line on your card, not an edit.

| Unit | Wave | Owns |
|---|---|---|
| `foundation` | 1 | `Packages/SarfCore` (RootForm only), `Packages/SarfQuiz` except `Glossary/IntroductionExample.swift`, `Awzan/Services/Coverage/`, `Awzan/App/AppModel.swift`, `Awzan/App/AwzanApp.swift`, the stubs below, and one-line fixes wherever its signature changes break the build |
| `welcome` | 1 | `Awzan/Features/Welcome/` except `AppModel+Welcome.swift`'s `leaveWelcome`, `SarfQuiz/Glossary/IntroductionExample.swift`, their tests |
| `lexicon` | 1 | `web-prototype/js/lexicon/`, `web-prototype/tools/`, the generated `roots.json` and `lexicon.json`. No Swift. |
| `parts` | 1 | new files in `Awzan/DesignSystem/Components/` and their gallery pages |
| `onboarding` | 2 | `Awzan/Features/StartingPoint/` (new), `Awzan/App/RootView.swift`, `Awzan/App/CoverageVisit.swift`, `AppModel+Welcome.swift`'s `leaveWelcome`, More's row and debug row |
| `home` | 2 | `Awzan/Features/Home/` |
| `practice` | 2 | `Awzan/Features/Practice/` |
| `sheet` | 2 | `Awzan/Features/Coverage/` |

## How to work

`docs/max/UT_BRIEF.md` sections **Where you work**, **The house rules**, **Testing** and **What you hand back** apply
unchanged, with these differences: your scratch folder is `$TMPDIR/nsf-<unit>/`, your card is
`docs/max/cards/nsf-<unit>.md`, and your screenshots go in `docs/max/cards/nsf-<unit>-shots/`. `CLAUDE.md` and
`docs/max/CHECKLIST.md` apply in full.

The rules that will bite on this build:

- **Absence is a value.** `Coverage?` is `nil` when the student was never asked. Never replace it with a "full"
  coverage; branch on it and say what the `nil` branch does.
- **Two layers of verb type.** `Coverage` stores engine types (`ajwafWaw`). A row or chip is a group (`ajwaf`), or
  on the first list a fold of groups ("Weak"). Expand at the screen, as `PlanDraft.toggle(_:playableTypes:)` does.
- **Practice never builds a plan.** Only `draft.plan(playableTypes:covered:)` makes one.
- **Mirror the data.** A table from `CoveredTable` to its tense, voice and moods, every case written out. No walker.
- **Stored names never change.** `CoveredTable`, `StudentLevel`, `VerbRange` raw values and the store's keys are
  saved; pin them in a test.
- **Wording in wording files**, every sentence a draft for the owner, listed on your card. The mock-up's words are
  the starting point.
- Test only what you changed. One run at the end tests the whole app.
