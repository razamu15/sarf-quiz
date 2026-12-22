# Wave two addendum: what wave one built, and what was decided since

Read after the common brief and your unit brief. Where this page and a brief differ, this page wins. The code in
your worktree is the truth for every signature; read the file before you call it.

## What to call

**SarfQuiz** (`ios/Packages/SarfQuiz/Sources/SarfQuiz/Coverage/`, terms in `Glossary/CoverageTerms.swift`)

```swift
enum StudentLevel { beginner, intermediate, advanced }           // .term
enum CoveredTable                                                // .term, .latinName: String?, .chartChoices
enum CoveredVerbs { case commonVerbs; case verbTypes(Set<VerbType>) }
enum VerbTypeFamily { sound, doubled, weak, hamzated }           // the first list's fold: .term, .groups
  static func offered(playableTypes: [VerbType]) -> [VerbTypeFamily]
VerbForm.offeredForms                                            // the nine forms Practice offers
// Coverage: tables, verbs, forms are read-only
static func startingPoint(for level: StudentLevel) -> Coverage
mutating func cover(_:) / uncover(_:)       // CoveredTable, VerbTypeGroup, VerbTypeFamily, VerbForm
func covers(_ group: VerbTypeGroup) -> Bool
func covers(_ family: VerbTypeFamily, playableTypes: [VerbType]) -> Bool
func coversEverything(playableTypes: [VerbType]) -> Bool
func asksNothing(playableTypes: [VerbType]) -> Bool
var tablesInOrder: [CoveredTable]; var tablesNotCovered: [CoveredTable]
func groupsNotCovered(playableTypes: [VerbType]) -> [VerbTypeGroup]
var formsNotCovered: [VerbForm]
var choices: CoveredChoices
func quickPracticePlan(playableTypes: [VerbType]) -> QuizPlan
// PlanDraft
func plan(playableTypes: [VerbType], covered: CoveredChoices?) -> QuizPlan
mutating func follow(_ coverage: Coverage?, after previous: Coverage?, playableTypes: [VerbType])
// CoverageExamples
let commonVerbs: [String]; func words(for table: CoveredTable) -> [String]
SessionKind.coveredMix
```

**The app**

```swift
// CoverageStore (Awzan/Services/Coverage/): app.coverage
coverage: Coverage?; startingLevel: StudentLevel?
func set(_ coverage: Coverage, startingLevel: StudentLevel); func set(_ coverage: Coverage)
func update(_ change: (inout Coverage) -> Void)    // stops the app if coverage is nil
func forget()
app.coverageExamples; app.coverageVisit: CoverageVisit?   // .firstLaunch, .fromApp
app.openCoverageList()
PracticeModel.coverage: @MainActor () -> Coverage?
PracticeScreen(…, coverageStore:, coverageExamples:, openCoverageList:)
NotCoveredYetSheet(topic:coverage:examples:playableTypes:seeWholeList:close:)   // NotCoveredYetTopic: .tables, .verbs
```

**Design-system parts** (`ios/Awzan/DesignSystem/Components/`, drawn in the gallery page `CoverageComponentsBench`)

```swift
ExampleWordsRow(_ words: [String], look: ExampleWordsLook)     // .boxes .boxesOnTint .plain
TopicCard(_ name: String, termLatin: String?, termArabic: String?, words: [String], accessory: TopicCardAccessory?)
  // .tick(isTicked:toggle:)  .add(label:action:)  nil
TickRow(_ name: String, detail: String?, trailing: TickRowTrailing?, isTicked: Bool, toggle: @escaping () -> Void)
TickRow(included name: String, detail: String?, trailing: TickRowTrailing?)
TickRow(_ name: String, value: String, open: @escaping () -> Void)       // TickRowTrailing: .arabic(String) .note(String)
TickSection(_ title: String, selectAll: TickSectionSelectAll?, opener: TickSectionOpener?, summary: String?,
            isExpanded: Bool, layout: TickSectionLayout, @ViewBuilder rows: () -> Rows)
TickSection(@ViewBuilder rows: () -> Rows)                               // no heading
TickSectionSelectAll(_ label: String, isTicked: Bool, toggle: @escaping () -> Void)
  // TickSectionOpener: .fold(words:toggle:) .link(label:action:)   TickSectionLayout: .list .twoColumns
LevelCard(_ name: String, arabic: String, sentence: String, isPicked: Bool, pick: @escaping () -> Void)
NotCoveredYetRow(_ title: String, detail: String, open: @escaping () -> Void)
```

`summary` shows only while the section is folded. `TickRow` and `NotCoveredYetRow` have no side padding; their card
supplies it. Add yourself to a component's `Used by:` line when you use it. A component only your unit uses is yours
to adjust. `ExampleWordsRow` and `TopicCard` are shared by all four units: if one needs a change, put it on your
card and work around it.

## Decided since the briefs were written

- **Screenshots on a level.** `AWZAN_COVERAGE=beginner|intermediate|advanced|none` (`App/LaunchCoverage.swift`)
  starts a debug launch on that starting point, in memory, touching nothing saved. Pass it with `AWZAN_TAB` as
  `SIMCTL_CHILD_AWZAN_COVERAGE=…`; read `agent-screen-shot.sh` for how switches are passed, and extend the script's
  pass-through in your own commit if it drops unknown switches (say so in your final message). Nobody adds another
  switch for this.
- **Dark screenshots.** The gallery script's `dark` argument gave light pictures in wave one. Look at every dark
  shot; if it is light, force the appearance the way `CoverageComponentsBench`'s `-night` pages do, and say so.
- **`practice` owns two extra things.** (1) `DisclosureCard` gains a footer slot for `NotCoveredYetRow`, since a
  closed card is one button, and whatever the beginner's shorter cards need; additive, today's callers unchanged.
  (2) `PlanDraft.follow` and its tests: with `after: nil` (never asked before, so nothing is newly covered) it must
  only drop what is not covered and fill an axis left empty. Today it ticks everything covered. The owner's rule:
  Practice opens on today's first-open choices narrowed to what is covered; only a topic added later is ticked.
  With coverage `nil` the draft is never touched.
- **`home`: only derived nouns covered.** The mix has no words; the card says it can't start, with a reason. It does
  not become a derived-noun quiz.
- **`onboarding`: the levels' Arabic names** in the glossary (مُبْتَدِئ …) are not shown. The cards show the example
  words in your brief. You own `AppRoot.swift` if the launch flow needs it.
- **`sheet`:** `CoverageStore.update` stops the app when coverage is `nil`; the sheet is only ever presented with a
  coverage, so make that a precondition of the sheet's model, not a silent return.
- **Commit trailer:** use the attribution your own session instructions give.
