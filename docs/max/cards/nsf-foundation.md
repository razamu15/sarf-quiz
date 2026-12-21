# `nsf-foundation`: the coverage model, its store and the wiring

Branch `u/nsf-foundation`. No screen looks different: with no coverage, every screen behaves as before.

## What was built

| File | What |
|---|---|
| `SarfCore/Models/RootForm.swift` | `isCommon`, read from `common`; `common: false` is refused |
| `SarfQuiz/Coverage/StudentLevel.swift` | beginner, intermediate, advanced |
| `SarfQuiz/Coverage/CoveredTable.swift` | the seven tables, and the tense, voice and moods each adds |
| `SarfQuiz/Coverage/CoveredVerbs.swift` | the common verbs, or a set of verb types |
| `SarfQuiz/Coverage/Coverage.swift` | the coverage: starting points, changes, what is and is not covered, how it is saved |
| `SarfQuiz/Coverage/CoveredChoices.swift` | the choices a coverage offers, and Home's quick practice plan |
| `SarfQuiz/Coverage/VerbRange.swift` | every verb, or the common ones |
| `SarfQuiz/Coverage/VerbTypeFamily.swift` | Sound, Doubled, Weak, Hamzated: the first list's rows |
| `SarfQuiz/Coverage/VerbForm+Offered.swift` | the one list of forms a quiz offers, moved from `PracticeFormSection` |
| `SarfQuiz/Coverage/CoverageExamples.swift` | three words of each table, three common verbs |
| `SarfQuiz/Glossary/CoverageTerms.swift` | the names of the tables, families and levels |
| `SarfQuiz` `QuizPlan`, `PlanDraft`, `SessionKind`, `WordPool+Walk` | the verb range; `plan(playableTypes:covered:)`; `follow(_:after:playableTypes:)`; `coveredMix` |
| `Awzan/Services/Coverage/` | `CoverageStore`, `CoverageStorage`, `CoverageStorageInMemory` |
| `Awzan/App/`, `Awzan/Features/StartingPoint/` | `coverage`, `coverageExamples`, `coverageVisit`, `openCoverageList()`, `CoverageVisit` |
| `Awzan/Features/Coverage/` | `NotCoveredYetTopic`, and `NotCoveredYetSheet` as a stub |
| `Awzan/Features/Practice/` | the model narrows its plan to the coverage; the screen is handed the store, examples and `openCoverageList`, unused so far |

## Every sentence worded

| Where | Words |
|---|---|
| Results and History, a Home mix | What you’ve covered |
| Table names | The past · The present · Manṣūb and majzūm · The command · The past passive · The present passive · Derived nouns |
| Table names in Latin letters | māḍī · muḍāriʿ · (none for manṣūb and majzūm) · amr · māḍī majhūl · muḍāriʿ majhūl · mushtaqqāt |
| Table names in Arabic | مَاضٍ · مُضَارِع · مَنْصُوب وَمَجْزُوم · أَمْر · مَاضٍ مَجْهُول · مُضَارِع مَجْهُول · المُشْتَقَّات |
| Families | Sound سَالِم · Doubled مُضَاعَف · Weak مُعْتَلّ · Hamzated مَهْمُوز |
| Levels | Beginner مُبْتَدِئ · Intermediate مُتَوَسِّط · Advanced مُتَقَدِّم |
| The stub sheet | Not covered yet |

## Choices made

| Choice | Passed over | Where |
|---|---|---|
| The first coverage Practice follows ticks everything covered, as the intermediate mock-up shows. One that covers everything leaves today's first-open ticks, as the advanced mock-up shows. | Ticking only what first open ticks. It would leave manṣūb and Doubled off for an intermediate student. | `PlanDraft.follow` |
| `follow` gained `playableTypes:`, which it needs to know what "everything" is. | | `PlanDraft.follow` |
| Dropping a topic refills an axis it emptied; an axis the student emptied stays empty. | Refilling both | `PlanDraft.follow` |
| The verb range is written in a saved plan only when it is the common verbs, so other plans save the same bytes as before. A range this version doesn't know makes the plan unreadable. | Always writing it | `QuizPlan`, `QuizPlan+Restore` |
| `QuizPlan.init` defaults `verbRange` to every verb. Every plan made in the app's own code passes it. | Changing about 100 test call sites | `QuizPlan` |
| Adding a group while on the common verbs keeps all sound verbs too. | | `Coverage.cover` |
| manṣūb and majzūm show يَكْتُبَ يَكْتُبْ يَكْتُبُوا; the derived nouns show كَاتِب مَكْتُوب كِتَابَة. | | `CoverageExamples` |
| The common verbs show as the past alone (كَتَبَ), as in the mock-up, not past and present. | The two-word citation form | `CoverageExamples` |
| Accepted trade-off: a plan's choices are a cross product. With the present and the past passive covered, the present passive can be asked. | | `CoveredChoices` |
| The debug quiz launch ignores the coverage, so a screenshot is always the same quiz. | | `AppRoot` |
| `CoverageStore.update` stops the app when there is no coverage. | Doing nothing in silence | `CoverageStore` |

## Needs the owner

1. An advanced student who unticks a single form gets everything else ticked in Practice, not today's Forms I, II, X. Is that right?
2. A student who covers the derived nouns and no other table has no words in Home's quick practice, which is always Break down the word. Should it become a derived-noun quiz then?
3. The Arabic names of the three levels are mine. The mock-up shows an example word there instead.

## Leaves for later

- `FUTURE FIX, weak spots and coverage`: Stats' Drill these now takes every tense, voice and mood, so it can ask a table the student has not covered.
- `FUTURE FIX, empty sheet`: `NotCoveredYetSheet` is a stub for the `sheet` unit.
- Nothing calls `PlanDraft.follow` yet. The `practice` unit calls it at launch and on each change.
- Until the `lexicon` unit is merged, no verb is marked common: a beginner's quiz has no words and `commonVerbs` is empty.

## Tests run

| Command | Result |
|---|---|
| `swift test` SarfQuiz, `--filter "Coverage\|VerbTypeFamily\|PlanDraft\|PlanRestore\|QuizPlan\|PlanCharts\|SessionKind\|QuizRunStop\|WordPoolWalk\|DrillPresetPlanTests"` | 151 tests in 18 suites passed |
| `swift test` SarfCore, `--filter "RootFormCommon\|Lexicon"` | 35 tests in 9 suites passed |
| `agent-app-test.sh`: CoverageStore, PracticeScreenCards, PracticeFormSection, PracticeEmptyRow, PracticeModel, PracticeModelRecount, SavedSession, HistoryWording | 59 tests in 8 suites passed |
| `swift build` SarfQuiz, SarfTips | built |

## Not checked

- The whole SarfQuiz, SarfCore and app suites.
- The common verbs on the real lexicon, which has no marks on this branch.
- No screenshots: this unit draws nothing a student sees.
