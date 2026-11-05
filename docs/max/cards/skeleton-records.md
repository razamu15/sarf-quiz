# skeleton-records · the saved records and the stats queries

*Branch `u/skeleton-records` · base `c812716` · kind: Skeleton · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

- **Decision 4 on the page: what *Same setup again* saves.** Built as the plan's default, five flat kinds, so a
  second round is `replay`. The spec names four kinds, and the JS saves the session's own kind again. The cost of the
  default: a replay can't say which drill its plan came from, so Results' setup label for a second Sound verbs round
  can't read "Sound verbs" from the kind. Alternatives (a)–(c) are on the page with examples.
- **`DrillPreset` is new**, in `SarfQuiz/Models/`, with only the three drill ids. `SessionKind.preset` has to name
  its drill, and nothing owned the ids. Home's drills unit adds each drill's plan and wording to it.
- **Decision 20: `endedAt` is kept though nothing reads it**, against the brief's "a field nobody asks for does not
  exist". The spec's record has it, and a column added later would leave every older session `nil`, the same as one
  the app was killed in.

## What it is

The shape of what history saves: three SwiftData records (a session, an answer, a row per verdict) and the session
kind, with doc comments, stored names pinned by tests, and no logic. The stats queries and the writer are signatures
on the page. **The page to read is
[`docs/max/skeletons/saved-records.md`](../skeletons/saved-records.md)**; section f holds the decisions, 1 and 4
most.

## Picture

```
 SavedSession ── sessionKind "salim" · plan (QuizPlan's JSON) · startedAt · endedAt?
   └ savedAnswers ── SavedAnswer ── answer (the whole Answer's bytes) · answeredAt
                       └ savedVerdicts ── SavedVerdict   one per verdict: five for a parse card
                                            rootKey · form · verbType · bab? · tense? · voice? · mood? · slot? ·
                                            derivedNounType? · quizType · judgementCategory · isCorrect · answeredAt

 SessionKind (SarfQuiz)  preset(DrillPreset) · custom · endless · replay · drillTheMisses   saved as one string
 HistorySchemaV1         version 1.0.0; the three are declared inside it; each owner deletes what it holds
 HistoryRecords          SavedSession = HistorySchemaV1.SavedSession, and the same for the other two

 next: quiz run ─▶ recorder ─▶ HistoryService ─▶ the records ◀─ StatsService ◀─ Home · Results · More
```

## Builds on

`WordSpec`, `QuizPlan` and `QuizPlan.restore(from:playableTypes:)`, `QuizType` (S2.1). `JudgementCategory`,
`ParseAxis` and, on the page, `Answer` and `Answer.verdicts` (skeleton-qa). From SarfCore: `VerbForm`, `VerbType`,
`Bab`, `Tense`, `Voice`, `Mood`, `PronounSlot`, `DerivedNounType`; `ChartShape` and `LexiconService` in the tests.

## Files

| file | owns | used by |
|---|---|---|
| `docs/max/skeletons/saved-records.md` | the reading page: questions, picture, fields, signatures, decisions | the owner, S7.1, S7.3 |
| `SarfQuiz/Models/DrillPreset.swift` | Home's three drills, by id | `SessionKind`, Home's drills, Results' label |
| `SarfQuiz/Models/SessionKind.swift` | the five kinds, and the one string each is saved as | the quiz run, `SavedSession`, Home's hero |
| `Awzan/Models/SavedSession.swift` | one session: kind, plan, times, answers | the writer, Home's hero, the session list |
| `Awzan/Models/SavedAnswer.swift` | one answer: its bytes, when, its session, its rows | the writer, the history browser |
| `Awzan/Models/SavedVerdict.swift` | one verdict as an index row; its init copies a `WordSpec` | the writer, every stat |
| `Awzan/Models/HistorySchemaV1.swift` | schema 1.0.0, with the three records declared inside it | the model container, the tests |
| `Awzan/Models/HistoryRecords.swift` | the plain names the app uses for the current version's three records | the writer, the stats, the tests |
| `SarfQuizTests/SessionKindTests.swift` | every kind's saved name; each read back as the same case; no drill's id a kind's name, over every drill; unknown refused | |
| `AwzanTests/HistorySchemaTests.swift` | the version, entity names, the records it lists and declares, every column's name and type, every link and delete rule | |
| `AwzanTests/SavedVerdictTests.swift` | each fact as its raw value; nil where it can't apply; the granular type | |
| `AwzanTests/SavedSessionTests.swift` | the kind as its raw value; the plan byte for byte and through `restore` | |
| `AwzanTests/HistoryStoreTests.swift` | in memory: one answer and five rows, raw-value predicates, the cascades | |
| `AwzanTests/HistoryContainer.swift` | the in-memory store and the sample words and plans | `HistoryStoreTests`, `SavedVerdictTests`, `SavedSessionTests` |

## Read these first

1. **The page, section f, decisions 1 and 4.** One answer record and a row per verdict, instead of five full copies;
   and what *Same setup again* saves.
2. **`SavedVerdict`** — the index. Every column is a raw-value string named as the field it copies, except
   `judgementCategory`, named after its type. Its init takes the `WordSpec` whole. The two-denominators trade-off is
   named here.
3. **`SessionKind`'s `RawRepresentable`** — the one hand-written saved form: a drill's id or the kind's name. `==`
   compares those strings, so `SessionKindTests` keeps every drill's id apart from the four names, and compares
   read-backs case by case.
4. **`HistorySchemaV1` and `HistoryRecords`** — the records are declared inside version 1, and the app names them
   through type aliases, so the first change to a record can leave version 1 as it shipped (decision 16).
5. **`HistoryStoreTests`** — what the records do in a real store: the five rows share one answer, a raw value is
   what a predicate compares, and deleting a session takes everything under it.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A `SavedAnswer` per question holds the bytes; a `SavedVerdict` per verdict holds the index and points at it | one record per verdict with its own copy, as the JS and B.3 + D-78; one record per answer, as B.3 | yes — S7.1, S7.3, every stat | decision 1; `SavedVerdict.swift` |
| Index columns stored on each verdict as raw-value strings, named as the fields they copy; the init takes typed values and a whole `WordSpec` | the word's facts on the answer only; the enums as columns | yes — every predicate in S7.3 | decision 2; `SavedVerdict.swift` |
| The verdict's category column is `judgementCategory`, after its type | `category`, as the JS, the spec, B.3 and `Answer.verdicts`' label, though a question's `category` is a `QuestionCategory` | yes — every stat by category | decisions 2, 9; `SavedVerdict.swift` |
| No typed read accessors on the records: the query decides what an unknown id means | a typed `T?` beside each column | yes — S7.3 | decision 15 |
| `plan: Data`, `QuizPlan`'s own JSON, read only through `restore` | a column per axis; a `Codable` attribute | yes — S7.1, Home's hero, Same setup again | decision 3; `SavedSession.swift` |
| Five flat kinds; *Same setup again* saves `replay` | the session's own kind again, as the JS; `replay(of:)`; two columns, setup and start | yes — the quiz run, Results' label | decision 4; `SessionKind.swift` |
| `endless` is a kind as well as the plan's length | four kinds, endless read off the plan | yes — the quiz run | decision 4 |
| `DrillPreset` holds the three JS ids, `salim` · `mutall` · `mazeed` | a string id on `.preset`; ids named after the titles | yes — Home's drills | `DrillPreset.swift` |
| The kind is saved as one string, a drill's id or the kind's name; `==` compares those strings, and the tests keep every drill's id apart from the four names | two columns; JSON like `OptionKey`; a hand-written `==` | yes — S7.1, Home's hero | decision 5; `SessionKind.swift` |
| An unreadable answer still counts through its rows, and reads back as `.unreadable(answeredAt:)`, never skipped | drop the whole history, as the JS; skip it; stop; delete it | yes — the history browser, Q20, Q21 | decision 6 |
| Days are the reader's local days, from `answeredAt` and an injected `Calendar`; nothing about the day stored | the UTC day, as the JS; the answerer's day stored per row | yes — S7.3 | decision 7 |
| Delete removes all three types, each by type; its count counts verdict rows | count answers, one per card | yes — S7.1, More | decision 8 |
| Names `SavedSession` · `SavedAnswer` · `SavedVerdict`; links named after their types | `QuizSessionRecord` · `AnswerRecord`; `answers`, `session` | yes — every unit that touches history | decisions 9, 10 |
| A session is saved with its first answer, not when it opens | saved at open, deleted at close if empty; kept in memory and saved at close, as the JS | yes — S7.1, the quiz run | decision 11 |
| `endedAt` stays nil for a session the app was closed in | set on the next launch | no | decision 12 |
| The answer's bytes keep Foundation's default date form, exact | ISO 8601, which drops fractions of a second | yes — S7.1 | decision 13 |
| `answeredAt` on the answer and on each row | on the answer only | yes — S7.3 | decision 14 |
| A versioned schema from the first build, the records declared inside it and named through `HistoryRecords`' aliases | a plain schema, versioned later; versioned, with the records outside it until the first change | yes — every migration | decision 16; `HistorySchemaV1.swift`, `HistoryRecords.swift` |
| No `#Index` | an index on `answeredAt` and `judgementCategory` | no | decision 17 |
| The weakest category compares accuracy exactly; ties go to the larger sample, then case order | whole percents, as the JS | yes — S7.3 | decision 18 |
| The hero reads the last drill and builds its plan again with today's playable types | start the last drill's saved plan again, as the spec words it | yes — Home's hero | decision 19 |
| `endedAt` is kept though nothing reads it yet | leave it out until a screen asks, as the brief's rule says | no | decision 20; `SavedSession.swift` |

## Proof

After the checker's first pass, on the last code commit `8d3487b`:

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **91 tests in 15 suites pass** (86 in 14 at the
  base). `SessionKindTests` still holds 5; `eachKindReadsBackEqual` is now `eachKindReadsBackAsTheSameCase`. The one
  known issue was there before.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**. SarfCore is
  untouched: `git diff c812716..u/skeleton-records -- ios/Packages/SarfCore` is empty.
- `ios/tools/agent-app-test.sh <worktree>`: **129 tests in 13 suites pass** (127 at the first pass). The two new ones
  are in `HistorySchemaTests`, so the four history suites hold 19.
- No JS touched, so the smoke suite, the corpus check and a parity snapshot don't apply.
- A scratch SwiftData package (`$TMPDIR/sprint-skeleton-records/writer-probe`, macOS) checked decision 16. A store
  written to disk by a version 1 with its records declared inside it opens under a version 2 that copies them with
  one column more, through a lightweight stage, and keeps its rows. The declared classes keep their plain entity
  names. The same probe shows an inverse SwiftData infers gives the same schema, the same back link before a save, and
  the same cascade as one written out.
- Deliberate breaks I made myself (the checker's gate 2 is separate), one at a time unless said. Every file was put
  back with `git checkout`, and the status was clean after.

  | break | caught by |
  |---|---|
  | *First pass* | |
  | `replay` saved as `"replays"` | `eachKindIsSavedLikeThis`, `eachKindReadsBackEqual` |
  | `"custom"` read back as `.endless` | `eachKindReadsBackEqual` |
  | two drills swapped in case order | `theThreeDrillsSavedIds` |
  | `custom` saved as `"salim"`, a drill's id | `eachKindIsSavedLikeThis`, `noTwoKindsShareASavedName` |
  | an unknown name read as `.custom` | `aNameThatIsNoKindReadsAsNil` |
  | the `mazeed` drill not read back | `eachKindReadsBackEqual` |
  | a verdict's `tense` copied from the voice | `aChartCellsRowKeepsEveryFactOfTheWord`, `theVerbTypeSavedIsTheGranularOne`, `aColumnIsQueriedByItsRawValue` |
  | a verdict's `bab` dropped to `nil` | `aChartCellsRowKeepsEveryFactOfTheWord` |
  | an answer's rows nullified, not cascaded, on delete | `theLinksAndWhatDeletingDoes`, `deletingASessionDeletesItsAnswersAndEveryRow`, `deletingAnAnswerDeletesItsRowsOnly` |
  | the kind saved as Swift's description, `"preset(SarfQuiz.DrillPreset.salim)"` | `theKindIsSavedAsItsRawValue`, `aColumnIsQueriedByItsRawValue` |
  | the schema version 1.1.0 | `theVersionIsOnePointZero` |
  | *After the check* | |
  | a fourth drill `endless`, its id added to `theThreeDrillsSavedIds` too (the checker's probe) | `eachKindIsSavedLikeThis`, `noTwoKindsShareASavedName`, `eachKindReadsBackAsTheSameCase(.endless)` |
  | a fourth drill `replay` (the checker's break 6) | `theThreeDrillsSavedIds`, `eachKindIsSavedLikeThis`, `noTwoKindsShareASavedName`, `eachKindReadsBackAsTheSameCase(.replay)` |
  | `"drillTheMisses"` dropped from `init?(rawValue:)` | `eachKindReadsBackAsTheSameCase(.drillTheMisses)` |
  | `"custom"` read back as `.endless` | `eachKindReadsBackAsTheSameCase(.custom)` |
  | the case `mazeed` dropped: `SessionKindTests` still compiles now | `theThreeDrillsSavedIds`, `eachKindIsSavedLikeThis` |
  | `SavedAnswer` dropped from `HistorySchemaV1.models` (the checker's break 15; made in one run with the next) | `theVersionListsItsThreeRecords` |
  | the stored column `judgementCategory` renamed `category`, the Swift name kept by a computed property | `aVerdictsColumns` |

**Not checked:** nothing writes or reads these records in the app yet, so no screen was driven. The model container
is not made in the app (wiring, with S7.1), so the records have only been used in the tests' in-memory store. The
on-disk store and the migration were tried only in the scratch package, on macOS, with stand-in records, not with
these three on iOS.

## Checker found

*Written by the checker.* First pass, on `1e600da`.

**Verdict.** The gates pass. 14 of the 16 breaks were caught, and the 2 that weren't change nothing that is stored.
There are two medium findings, both cheap to fix while nothing is saved: a drill/kind name clash no test sees, and a
versioned schema that can't take its first migration the way its comment says. Fix those two, then the owner reads
it.

**Status.** `git status --short` was empty before the first break and is empty after the last. Every break was put
back with `git checkout -- <file>`, and none was committed.

**Gates, re-run.**

- `swift test` SarfQuiz: **91 tests in 15 suites pass**, with 1 known issue that was already there.
- `swift test` SarfCore: **250 tests in 51 suites pass**. `git diff c812716..u/skeleton-records -- ios/Packages/SarfCore
  web-prototype ios/Awzan.xcodeproj` is empty.
- `agent-app-test.sh`: **127 tests in 13 suites pass** on the agents' simulator. The four new suites hold 17 of them.
- No JS was touched, so the smoke suite, the corpus check and the parity snapshot don't apply.
- Gate 6: `unit-files.sh` lists 14 files, all new and all in the folders the brief names. There is no wiring commit
  and no shared file. `DrillPreset.swift` is the one file the brief didn't name, and it is under *Needs the owner*.

**Gate 2: the breaks.** I made them one at a time. The SarfQuiz breaks ran the whole package. Each app break ran the
four history suites (`-only-testing:`).

| # | break | caught by |
|---|---|---|
| 1 | `mutall` saved as `"mutal"` | `theThreeDrillsSavedIds`, `eachKindIsSavedLikeThis` |
| 2 | `endless` saved and read as `"infinite"`: the saved name changes and the round trip still works | `eachKindIsSavedLikeThis` |
| 3 | `"drillTheMisses"` dropped from `init?(rawValue:)` | `eachKindReadsBackEqual` |
| 4 | the read-back made case- and space-blind, a silent correction | `aNameThatIsNoKindReadsAsNil` (`"Custom"`, `"endless "`) |
| 5 | the case `mazeed` dropped | `SessionKindTests` doesn't compile (its hand-written list names it) |
| 6 | a fourth drill, `replay`: a drill's id that is a kind's name | `theThreeDrillsSavedIds` only. `eachKindReadsBackEqual(.replay)` **passes**: finding 1 |
| 7 | the stored column `slot` renamed `pronounSlot`, with the Swift name kept by a computed `slot` | `aVerdictsColumns` |
| 8 | class `SavedSession` renamed `QuizSessionRecord` with a `typealias`: a new entity name, and it still compiles | `theThreeEntitiesSavedNames`, `aSessionsColumns`, `theLinksAndWhatDeletingDoes` |
| 9 | `rootKey` made `String?` | `aVerdictsColumns` |
| 10 | `verbType` saved as the Swift case name, `"ajwafWaw"` | `theVerbTypeSavedIsTheGranularOne` |
| 11 | the session's answers set to `.nullify` on delete | `theLinksAndWhatDeletingDoes`, `deletingASessionDeletesItsAnswersAndEveryRow` |
| 12 | the stored column `sessionKind` renamed `mode`, with the Swift name kept | `aSessionsColumns`. The `HistoryStoreTests` predicate also crashes the runner |
| 13 | `form` saved in lower case, `"i"` | `aChartCellsRowKeepsEveryFactOfTheWord`, `aDerivedNounsRowLeavesOutWhatDoesNotApply` |
| 14 | `SavedAnswer.answeredAt` read off the clock | `aParseCardIsOneAnswerAndFiveRows` |
| 15 | `SavedAnswer` dropped from `HistorySchemaV1.models` | **nothing**. Nothing is stored differently: SwiftData finds the class through its links, and the schema's entities don't change |
| 16 | the explicit inverse on `savedVerdicts` dropped | **nothing**. Nothing is stored differently: SwiftData infers the inverse, and the schema reports the same one |

Probe, not a break: a fourth drill, `endless`, added along with its id in `theThreeDrillsSavedIds`, which is what the
unit that adds a drill would do. **All 91 tests pass.** See finding 1.

Writer: break 15 is now caught by `theVersionListsItsThreeRecords`. Break 16 has no test: a scratch probe shows SwiftData
infers the same inverse, sets the back link before a save and cascades the same, so only its private macro metadata
differs; the written-out inverse stays so the pairing holds if a second link between the same two records is added.

**Findings**, most severe first.

1. **Medium: two kinds that share a saved name are equal, and no test catches the clash.** Equality and hashing on
   `SessionKind` compare raw values. Swift's built-in `==` for `RawRepresentable` types is used in place of the
   synthesized one. I checked this with a scratch program: `.preset(.replay) == .replay` is `true` once both are
   saved as `"replay"`. So `eachKindReadsBackEqual` and the app's `theKindIsSavedAsItsRawValue` can't see a read-back
   that lands on a different case under the same name. `noTwoKindsShareASavedName` checks only its hand-written list,
   so it can't see a new drill either. The probe shows the result: give a future drill the id `endless` and every
   endless Practice session reads back as that drill, which Home's hero then picks up. The fix is in the tests:
   - build the clash test from `DrillPreset.allCases` and the four other names;
   - compare read-backs by case, with a pattern match or `String(describing:)`.

   Declaring `==` on `SessionKind` would also do it.
2. **Medium: the first migration can't be written beside `HistorySchemaV1`.** `HistorySchemaV1` lists the live,
   top-level classes. Its `CHOICE` says the first change to a record will be "a migration step written beside this
   one". That doesn't hold, and I checked it in a scratch package. I made a V1 store on disk, added a column to the
   class, and opened the store with a V2 that lists the same class. With a lightweight stage it crashes: *"Duplicate
   version checksums detected."* With a custom stage it crashes: *"The current model reference and the next model
   reference cannot be equal."* So the first change must also move the three classes into `HistorySchemaV1` as frozen
   copies. Nesting them keeps their entity names: the probe's nested `Row` is still entity `"Row"`. Nothing is saved
   yet, so nest them now, or reword the `CHOICE` and decision 16.
3. **Low: `category` could be confused with `Question.category`.** It is a stored name, so it lasts. The column holds
   a `JudgementCategory`, while `Question.category` is a `QuestionCategory`. On a parse card the question's category
   is `parse` and each row's is an axis (`doer`). Checklist 16 says a field follows its type's name, and the page's
   decision 15 calls the typed form `judgementCategory`. `plan`, which holds a `QuizPlan`, raises the same question on
   a smaller scale. The owner decides. The name copies skeleton-qa's `verdicts` label, `category`.

   Writer: `category` is now `judgementCategory` (2629b59); `plan` stays, as `RestoredPlan.plan` and the spec's record
   name it, since no other kind of plan exists for it to be confused with.
4. **Low: nothing reads `endedAt`.** It is traced only to question 4, the writer closing the session. No reader in
   section a, and none of the 24 queries, uses it. Name a reader (an "unfinished" mark in the session list, or a
   duration), or say it is kept because the spec's record lists it (`history-and-stats.md:21`). The brief says a
   field nobody asks for does not exist.
5. **Low: the hero leaves the spec, and section f doesn't say so.** The spec says the hero is "the plan of the last
   session" and reads the "last session's plan + mode" (`01-home.md:90`, `:107`; `history-and-stats.md:64`). What's
   built: `lastDrillPreset()` returns only the drill, and Home rebuilds its plan with today's playable types. Section
   d's trace for `plan` leaves out question 13. This fits Q-05's default, but it belongs in section f with an example.
   A Sound verbs plan saved while mahmūz was held back is one: the saved plan and the rebuilt plan then differ.
6. **Low: two lines describe the JS wrongly.**
   - Decision 6(a), and the card's choice row, say "skip it, as the JS". Decision 6 itself says the JS drops the whole
     history (`store.js:74–80`), which is right.
   - Decision 11's alternative says the JS saves a session "when it opens and deleted at close if empty". The JS keeps
     the session in memory and saves it at close, and only if it has answers (`store.js:94–124`).
7. **Low: two inits aren't memberwise.** The brief asks for memberwise inits only. `SavedVerdict.init(wordSpec:…)`
   copies a `WordSpec` into columns, and `SessionKind`'s saved form is written out by hand. Both are `CHOICE`s and on
   the card, and both keep a misspelt id out, so I'd keep them. But section e says `record` "is the one place that
   knows the columns", and that place is the init.

   Writer: both inits kept, against the brief's "memberwise only", for the reason given; section e now names
   `SavedVerdict.init` as the one place that knows the columns and says neither init is memberwise.
8. **Nits.**
   - Section b says "no weakest row (5 is under 20)". The floor counts each category on its own, and each has 1 answer.
   - The card says `HistoryContainer` is used by "the four suites above". It is used by three: `HistorySchemaTests`
     doesn't use it.
   - The plan JSON in section b and decision 3 has sorted keys. Section e says a plain `JSONEncoder`, which doesn't
     sort them.
   - In decision 8, "and keep Home from 'No drills yet'" doesn't finish its sentence.
   - Decisions 9–18 have no JS or spec example. The brief asks for one with every decision; skeleton-qa's page was
     the same.

**Checklist items checked:** 1, 2, 4, 5, 6, 10, 11, 12, 16, 17, 18, 19, 20, 21, 22, 23, 24, 26, 27, 28, 29, 30, 31.
Items 3, 7, 8, 9, 13, 14 and 15 don't apply: there is no logic and no JS twin. Item 25 is the table above.

**Against the spec, the JS and the brief.**

- Every `file:line` on the page points where it says. I checked them in `store.js`, `queries.js`, `home.js`,
  `practice.js`, `results.js`, `more.js` and `drills.js`, and in `history-and-stats.md`, Home, Results, More and
  `TECHNICAL_PLAN` B.3.
- The brief is covered:
  - the page has sections a–f;
  - the records are in `Awzan/Models/`;
  - `SessionKind` has the five default cases, in `SarfQuiz/Models/`;
  - the stats signatures cover the local day, this week, accuracy that is absent with no answers, a floor with no
    default, and the delete count;
  - the six decisions the brief asks for are there: 1, 2, 3 and 5, 6, 7, 8.
- The card matches the diff: its files, its test counts, the page's line counts, and no wiring.

## Wiring

None. Every file is new, in the folders the brief names. The page is in `docs/max/skeletons/`, which the brief names
for it, as skeleton-qa's page was.

## Leaves for later

- **S7.1**: `HistoryService` (open, record, close, delete) and `SavedAnswer.read()`, as the page's section e says.
  Then the app's model container, local only (D-52), in `AwzanApp` or `AppModel`: shared files, a wiring commit.
- **S7.3**: `StatsService`, its six queries, `Accuracy` and `CategoryAccuracy`, with Q-08's `ACCEPTED TRADE-OFF`.
- **The quiz run's skeleton**: the recorder it is given, and which kind each start passes.
- **Results**: the setup label for `replay` and `drillTheMisses`; Q-07(c) covers only custom and endless.
- **Open**: a cap on stored answers per endless session (`TECHNICAL_PLAN` open decision 4).
- **`FUTURE FIX, CloudKit`** in `HistorySchemaV1.swift`: mirroring needs every attribute optional or given a
  default.
- **The first change to a record**: copy the three into `HistorySchemaV2`, change them there, point `HistoryRecords`
  at them, and add a stage from 1 to 2 (decision 16). `theRecordsTheAppUsesAreVersionOnes` then names version 2.
