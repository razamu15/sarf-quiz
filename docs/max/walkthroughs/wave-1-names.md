# Wave 1 · the names, side by side

*Unit `names-1` · read at `7266046` · Wave 1 is `c812716..7266046` · kind: Read, no code changed*

I read every name Wave 1 declared in the 112 Swift source files it changed: 687 names, counted by script. Tests
and private names were left out. I compared them with each other, with SarfQuiz's glossary, with
`product-spec/reference/domain-glossary.md` and the screen specs, with the design's previews and class names, with
sālim's grammar, and with how Tables names its files.

**33 names have a finding, 4 are the ones you already have open, and 650 read fine.** Five are worth settling before
the walkthrough, because later units will call them:

1. `isRight` in the design system against `isCorrect` everywhere else. S4.10 will call `AnswerState.graded`.
2. `AnswerState.word`, which is the verdict word, where every other `word` is an Arabic word.
3. `RetiredQuestionKind`, which mostly holds parse rows, not question kinds. Practice is built on it.
4. Verdict against judgement. The saved row `SavedVerdict` has a column called `judgementCategory`.
5. `MidadButtonStyle.Kind` → `Look`, which you already have open.

The suggestion column says when each rename is cheap. **Now**: only the gallery and tests use the name so far.
**Skeleton**: the name is in a skeleton that D6 says stands as written, so it is your call. **Engine**: checklist 14
allows no tidy-up commit during the sprint, so it waits until after. Paths are under `ios/Awzan/` or
`ios/Packages/<package>/Sources/<package>/`.

## Already open with you

| Name | Where | My view |
|---|---|---|
| `AnswerOptionButton`, beside SarfQuiz's `AnswerOption` | `DesignSystem/Components/AnswerOptionButton.swift` | **Keep it.** It is plain, and it can't be mixed up with the model in a file that imports both. One flaw: once graded, an option is drawn without a button (`isButton(in:)` is false), so "Button" is only true until Check. If you want the design's name `AnswerOption` for the view, rename the model rather than writing `SarfQuiz.` before it everywhere. SarfQuiz's `AnswerOption` is also every parse chip (`AxisRow.options`), so a name like `OfferedAnswer` fits it better. That rename touches the Q&A skeleton, but no saved key. |
| `AxisGroup`, beside SarfQuiz's `AxisRow` | `DesignSystem/Components/AxisGroup.swift` | **Keep it.** It is the design's own word ("three axis groups"). It also draws Practice's chart-scope groups, so it is not just the parse row's view. One chain is worth knowing: `AxisRow` (the row as offered, in SarfQuiz) → `ParseRow` (the row as the card draws it) → `AxisGroup` (the drawing). SarfQuiz names the row after its axis, the design system after its screen, and only the quiz model maps one onto the next. |
| `MidadButtonStyle.Kind` | `DesignSystem/Components/MidadButton.swift`: `Kind`, the stored `kind`, `MidadButtonStyle(kind:)` | **Rename it to `Look`.** Its own doc says "The five looks", `TypedAnswerLook` already uses the word, and checklist 16 rules out `kind`. Nothing is saved under it, and screens use `.midadPrimary` and the rest, so the commit touches only `MidadButton.swift` and `MidadButtonStyleTests`: `MidadButtonStyle(look: .small)`, `Look.small.labelInk(isEnabled:)`. |

## Two names for one thing

| Names | Where | The problem | Suggested |
|---|---|---|---|
| `isCorrect` · `isRight` | SarfQuiz `Answer`, `AnswerOption`, `AxisJudgement`; the app's `SavedVerdict` · `AnswerState.graded(isPicked:isRight:)`, `TypedAnswerField(isRight:)`, `TypedAnswerLook.current(isFocused:isRight:)`, `TypedAnswerSample.isRight` | One fact has a different name on each side of the seam, so the quiz model will write `graded(isPicked: p, isRight: option.isCorrect)`. | `isCorrect` in the design system too, which matches the `correct` state it gives. Now. |
| verdict · judgement | `SavedVerdict` and its column `judgementCategory`; `VerdictMark`, `verdictText(followsLabel:)`, `AnswerSheet(verdict:)` · SarfQuiz `AxisJudgement`, `JudgementCategory` (both older than Wave 1) | One right-or-wrong is a verdict in the design, the spec, SarfQuiz's own doc comments and the saved row, but a judgement in SarfQuiz's type names. The saved row uses both words. | Verdict everywhere: `AxisVerdict`, `VerdictCategory`, column `verdictCategory`. Raw values stay the same. Skeleton: cheapest before S2.2–2.3 and S7.1 fill them in, and nothing has shipped. |
| `isGraded` · `isChecked` | `AnswerState.isGraded` · `TypedAnswerLook.isChecked` | The same moment, after Check, has two names in one folder. | `isGraded` on both. Now. |
| `ParseRow` · `ChartScopeAxis` | `DesignSystem/Components/ParseRow.swift` · `ChartScopeAxis.swift` | Both hold the plain values one `AxisGroup` is drawn from. The parse card calls it a row, Practice calls it an axis, and the design calls Practice's ones groups. | `ChartScopeGroup`. It pairs with `ChartScopeChip` the way `ParseRow` pairs with `ParseChip`. Now. |
| `ListGroup` · `MoreGroup` | `DesignSystem/Components/ListGroup.swift` · `Features/More/MoreGroup.swift` | Both are the bordered, raised box of rows. They were built at the same time. MoreGroup's `FUTURE FIX, list rows` says the design system has no list group, which is no longer true. | `ListGroup` and `ListRow`. Delete `MoreGroup` when S8b builds More's screen. |
| `signClusters` · `markedClusters` | `SignText(_:marking:…)`, `AnswerOptionButton.signClusters(…)` · `AnswerDiff.markedClusters(divergeAt:)` | The set of clusters SignText colours is called sign clusters in two places and marked clusters in the third. | `AnswerDiff.signClusters(divergeAt:)`. Now. |
| `selectedOption`, `title` · `currentOption`, `label` | `Features/More/MoreModel+Types.swift`: `SettingRow` · `SettingEntry.currentOption(in:)`, `SettingEntry.label` | The row gives new names to the two facts it copies from the entry. | `SettingRow.currentOption`, `SettingRow.label`. Now. |
| `SalimGrammar.NounStems` · `MudaafGrammar.NounStems` | `Grammar/MudaafGrammar.swift`, a typealias | The alias gives sālim's type a muḍāʿaf name. Beside it, `AjwafGrammar.NounStems` is a different type with the same name, and `MahmuzGrammar` writes out `SalimGrammar.NounStems`. D5 asks an engine to name sālim's tables. | Drop the alias and write `SalimGrammar.NounStems`. Engine. |
| `FUTURE FIX, shared stem types` · `FUTURE FIX, shared noun stems` | `MahmuzGrammar` · `MudaafGrammar.NounStems` | Two names for one deferred move: `SalimGrammar.FormStems` and `NounStems` going into `GrammarTypes.swift`. | Use `shared stem types` in both. |
| `Hint` · `SegmentHint` | `DesignSystem/Components/Hint.swift`, a typealias | Already known. The alias stays for Tables' two callers, under its own `FUTURE FIX, SegmentHint callers`. | Listed for completeness. |

**Pairs that are two names on purpose, and should stay:** `SelectionRule` → `AnswerPicking` and `AxisRow.selectionRule`
→ `ParseRow.picking` (ledger 28: the design system knows no domain type). `SelectionRule.instruction` → a label's `note:`.
`Prompt` → `PromptCardContent`, which keeps the same five case names. `Feedback` → `AnswerSheet`. A choosing chip is
`isSelected` and an answering one `isPicked`: choosing selects, answering picks.

## Drifted from the glossary or the spec

| Names | Where | The problem | Suggested |
|---|---|---|---|
| `RetiredQuestionKind`, `SetupBarAsks.liveKinds` | `DesignSystem/Components/RetiredQuestionKind.swift`, `SetupBarAsks.swift` | In the glossary, live and retired apply to a parse card's axes or to another quiz's question kinds. Practice's default is a parse card, so most of these lines are rows: the type's own example, `Voice`, is one. Its model is SarfQuiz's `RetiredRule`. | `SetupBarRetiredLine` (beside `SetupBarAsks`) and `.live(_:)`. Now. |
| `verbMeaning(_:slot:preferring:)`, `derivedNounMeaning(_:form:type:)` | `Meaning/MeaningService.swift` | The glossary calls one word's English its reading; a gloss is the dictionary meaning. The code around these already says reading: `Prompt.meaning(reading:)`, `Feedback.readings`, `GoverningParticle.reading(…)`. | `verbReading`, `derivedNounReading`. Keep `MeaningService`, after *Match the meaning*. These are the JS's names, ported as they are, so the rename is its own commit. |
| `mazid` · `mazeed` | Wave 1: `AjwafGrammar.ContractingMazidStems`, `FormStemShape.contractingMazid`, `MahmuzEngineTests.mazidWords` · `DrillPreset.mazeed`, `MudaafEngineTests.theMazeedForms`. Older: `LexiconService.babOnMazeedForm`, the JS | mazīd is spelled two ways. Every other name drops the long-vowel mark (`majhul`, `mithal`, `sakin`), which gives `mazid`. `mazeed` is the JS's id. | `mazid` in Swift names, with `case mazid = "mazeed"` so the saved id stays, as `ajwafWaw = "ajwaf_waw"` does. Your call, because a drill's id is saved. |
| `Term.english`, beside `translation` | `Glossary/Term.swift` (older) · Wave 1's `Tense.translation`, `DerivedNounType.translation` | `Tense.madi.term.english` is "māḍī" while `Tense.madi.translation` is "past", so the property called `english` holds the Latin-letter spelling. Term's own doc says "in Latin letters". | `Term.latin`. It is older than Wave 1 and every Tables wording reads it, so it is your call. |
| "Who the doer is" | Sample text in `DesignSystem/Gallery/PracticeHomeBench.swift`, `SetupBarTests`, `SetupBarAsksTests`, and the doc of `WeakestQuestion.question` | The glossary and `JudgementCategory.doer.label` say "Who the doer can be". The benches copied the design's SetupBar and PracticeScreen previews, which say "is", so the gallery shows a label the app will never print. | "Who the doer can be". `screens/01-home.md` has both wordings; that fix is yours. |

## Vague, or needs context the reader lacks

| Names | Where | The problem | Suggested |
|---|---|---|---|
| `AnswerState.word` | `DesignSystem/Components/AnswerState.swift` | Everywhere else, a `word` is an Arabic word (`DrawnWord.word`, `ParadigmGridCell.word`, `PromptCardContent.word`). This one is the verdict word `missed`. | `verdictWord`, the name `AnswerSheet` already uses for its own. Now. |
| `ParseAxes` | `DesignSystem/Components/ParseAxes.swift` | It is one letter from SarfQuiz's `ParseAxis`, and the quiz model will use both: `ParseAxes(rows)` draws a card, and `ParseAxis.mood` is a row's id. | `ParseRows`, since it takes a list of `ParseRow`, each holding `ParseChip`s. The design's preview is `ParseAxes.html`, and the doc can say so. Now. |
| `AnswerSheet.drawnTips(_:)` | `DesignSystem/Components/AnswerSheet.swift` | Everywhere in the pool, "drawn" means picked at random (`DrawnWord`, `DrawRequirement`, the draw), and the caller is the one that picks the tips. Here it means "as shown". | `shownTips(_:)`. Now. |
| `DrawnWord` | `Pool/DrawnWord.swift` | It is always a chart cell, which the glossary calls a cell. A drawn derived noun is a `DerivedNoun`, and the pool's other names say cell: `PoolContents.chartCells`, `ChartCellSummary`. | `DrawnCell`. Skeleton, best settled before S3.1 fills it in. |
| `governingParticle: String?` | SarfQuiz `AnswerOption` (older), `AnswerOptionButton.init` · `MeaningService.governingParticle(for:preferring:)` | The same name is a `String` on the option and a `GoverningParticle` in the service. Checklist 16 says a field follows its type. | `particleText` on the option and the button. Skeleton, for the option. |
| `reason` | `RetiredRule.reason: RetirementReason` · `LiveRule(…, reason: String)`, `RetiredQuestionKind.reason: String` | The word is the enum on the rule but the printed sentence everywhere else, and the enum's first case holds that sentence. | `RetiredRule.cause: RetirementCause`, and `reason` stays the sentence. Skeleton. |
| `questionCount` · `QuestionCount` | `Services/Settings/SettingValues.swift`: `QuizLengthChoice.questionCount` (older, with no caller) · SarfQuiz `Rules/QuestionCount.swift` | One means how many questions a session plays; the other means how many different questions a pool can give. | Keep `QuestionCount`. Rename the setting's to `length`, or remove it until Practice reads it. |
| `WordPool.candidates` | `Pool/WordPool.swift` | Candidates for what? It is every verb in a form the plan names, typed `[RootInForm]`. The name is the JS's. | `rootsInForm`, after its type. Skeleton. |
| `amrDropsFaa` · `strikingTheSakinFaa(from:)` | `Grammar/MahmuzGrammar.swift` · `MahmuzConjugator` (private) | A set of root keys is named like a yes-or-no, and one action has two verbs: it drops, then it strikes. | `rootsWhoseAmrDropsFaa`; `droppingTheSakinFaa(from:)`. Engine. |

## Breaks the codebase's own pattern

| Names | Where | The problem | Suggested |
|---|---|---|---|
| `MadiStems`, `MudariStems` · `MadiStem`, `MudariStem` | `AjwafGrammar` · `MudaafGrammar` | One chart's two templates, split by the slot, are the same thing in both, but ajwaf names them in the plural and muḍāʿaf in the singular. Sālim's type for one chart is the singular `Stem`. | The singular in ajwaf. Engine. |
| `FormStemShape` | `AjwafGrammar.stems(for:)` | Every other grammar's `stems(for:)` returns `FormStems` (mahmūz returns `SalimGrammar.FormStems`). In SarfCore, "shape" is `ChartShape`'s word. | `AjwafGrammar.FormStems`, an enum with `.sound`, `.formI` and `.contractingMazid`. Engine. |
| `start:` | `DrillCard.init`, `SetupBar.init` | Elsewhere, a closure for one control in a bigger view is named `on…`: the older `WordBar(onCancelSearch:)`, and `QuizBar(onQuit:)`, `FullTablePeek(onBack:)`, `.endless(onEnd:)`, `TypedAnswerField(onSubmit:)`. A view that is itself a single tap takes `action:` (`Chip`, `ListRow`). Only these two use `start:`. | `onStart:`. Now. |

## Checked and fine

Names are the types, cases, properties, functions and inits declared on lines Wave 1 added. Private names and tests
are not counted.

| Area | Files | Names | Fine | In a finding | Open |
|---|---|---|---|---|---|
| SarfCore: the three engines, their grammars, hamza seating, `GoverningParticle` | 11 | 81 | 74 | 7 | |
| SarfQuiz Glossary | 2 | 15 | 15 | | |
| SarfQuiz Meaning | 4 | 22 | 20 | 2 | |
| SarfQuiz Models: `DrillPreset`, `SessionKind` | 2 | 12 | 11 | 1 | |
| SarfQuiz Pool | 7 | 33 | 31 | 2 | |
| SarfQuiz Rules | 9 | 43 | 42 | 1 | |
| Awzan DesignSystem components | 50 | 322 | 303 | 15 | 4 |
| Awzan gallery | 7 | 49 | 48 | 1 | |
| Awzan Features/More | 9 | 54 | 51 | 3 | |
| Awzan Models: the saved records | 5 | 35 | 34 | 1 | |
| Awzan settings and `AppRoot` | 6 | 21 | 21 | | |
| **All** | **112** | **687** | **650** | **33** | **4** |

Among the names that read fine:

- The engine tables' fields (`sakin`, `mutaharrik`, `madiMalum`, `ismFail`, `perBab`) follow sālim's.
- The pool's facts and the rules' facts pair one to one: `ChartCellSummary` ↔ `ChartCellFact` ↔ `whileChartCellsVary`.
- `PromptCardContent` keeps `Prompt`'s five case names.
- More follows Tables: `MoreCopy` sits in `MoreWording.swift` as `TablesCopy` sits in `TablesWording.swift`. Every
  More section starts with the screen's name (checklist 11), which Tables' older sections such as `ChartLineSection` do
  not.

**Seen on the way, not a name:** `MudaafGrammar.stems(for:)` still writes out sālim's rows, and its `CHOICE` comment
says so. D5 says they switch to naming sālim's.

**Not checked:** tests' own names, private names (except `strikingTheSakinFaa`, which shares a finding), the JS's
names, and pre-Wave 1 names, except where a Wave 1 name pairs with one. The counts come from a script reading
declarations line by line, so they may be a few off where one line declares several cases.
