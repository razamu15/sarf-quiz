# skeleton-records · the saved records and the stats queries

*Branch `u/skeleton-records` · base `c812716` · kind: Skeleton · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

- **Decision 4 on the page: what *Same setup again* saves.** Built as the plan's default, five flat kinds, so a
  second round is `replay`. The spec names four kinds, and the JS saves the session's own kind again. The cost of the
  default: a replay can't say which drill its plan came from, so Results' setup label for a second Sound verbs round
  can't read "Sound verbs" from the kind. Alternatives (a)–(c) are on the page with examples.
- **`DrillPreset` is new**, in `SarfQuiz/Models/`, with only the three drill ids. `SessionKind.preset` has to name
  its drill, and nothing owned the ids. Home's drills unit adds each drill's plan and wording to it.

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
                                            derivedNounType? · quizType · category · isCorrect · answeredAt

 SessionKind (SarfQuiz)  preset(DrillPreset) · custom · endless · replay · drillTheMisses   saved as one string
 HistorySchemaV1         the three, version 1.0.0; each owner deletes what it holds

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
| `Awzan/Models/HistorySchemaV1.swift` | the three records as schema 1.0.0 | the model container, the tests |
| `SarfQuizTests/SessionKindTests.swift` | every kind's saved name, read back, none shared, unknown refused | |
| `AwzanTests/HistorySchemaTests.swift` | the version, entity names, every column's name and type, every link and delete rule | |
| `AwzanTests/SavedVerdictTests.swift` | each fact as its raw value; nil where it can't apply; the granular type | |
| `AwzanTests/SavedSessionTests.swift` | the kind as its raw value; the plan byte for byte and through `restore` | |
| `AwzanTests/HistoryStoreTests.swift` | in memory: one answer and five rows, raw-value predicates, the cascades | |
| `AwzanTests/HistoryContainer.swift` | the in-memory store and the sample words and plans | the four suites above |

## Read these first

1. **The page, section f, decisions 1 and 4.** One answer record and a row per verdict, instead of five full copies;
   and what *Same setup again* saves.
2. **`SavedVerdict`** — the index. Every column is a raw-value string named as the field it copies, and its init takes
   the `WordSpec` whole. The two-denominators trade-off is named here.
3. **`SessionKind`'s `RawRepresentable`** — the one hand-written saved form: a drill's id or the kind's name.
4. **`HistoryStoreTests`** — what the records do in a real store: the five rows share one answer, a raw value is
   what a predicate compares, and deleting a session takes everything under it.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A `SavedAnswer` per question holds the bytes; a `SavedVerdict` per verdict holds the index and points at it | one record per verdict with its own copy, as the JS and B.3 + D-78; one record per answer, as B.3 | yes — S7.1, S7.3, every stat | decision 1; `SavedVerdict.swift` |
| Index columns stored on each verdict as raw-value strings, named as the fields they copy; the init takes typed values and a whole `WordSpec` | the word's facts on the answer only; the enums as columns | yes — every predicate in S7.3 | decision 2; `SavedVerdict.swift` |
| No typed read accessors on the records: the query decides what an unknown id means | a typed `T?` beside each column | yes — S7.3 | decision 15 |
| `plan: Data`, `QuizPlan`'s own JSON, read only through `restore` | a column per axis; a `Codable` attribute | yes — S7.1, Home's hero, Same setup again | decision 3; `SavedSession.swift` |
| Five flat kinds; *Same setup again* saves `replay` | the session's own kind again, as the JS; `replay(of:)`; two columns, setup and start | yes — the quiz run, Results' label | decision 4; `SessionKind.swift` |
| `endless` is a kind as well as the plan's length | four kinds, endless read off the plan | yes — the quiz run | decision 4 |
| `DrillPreset` holds the three JS ids, `salim` · `mutall` · `mazeed` | a string id on `.preset`; ids named after the titles | yes — Home's drills | `DrillPreset.swift` |
| The kind is saved as one string, a drill's id or the kind's name | two columns; JSON like `OptionKey` | yes — S7.1, Home's hero | decision 5 |
| An unreadable answer still counts through its rows, and reads back as `.unreadable(answeredAt:)`, never skipped | skip it, as the JS; stop; delete it | yes — the history browser, Q20, Q21 | decision 6 |
| Days are the reader's local days, from `answeredAt` and an injected `Calendar`; nothing about the day stored | the UTC day, as the JS; the answerer's day stored per row | yes — S7.3 | decision 7 |
| Delete removes all three types, each by type; its count counts verdict rows | count answers, one per card | yes — S7.1, More | decision 8 |
| Names `SavedSession` · `SavedAnswer` · `SavedVerdict`; links named after their types | `QuizSessionRecord` · `AnswerRecord`; `answers`, `session` | yes — every unit that touches history | decisions 9, 10 |
| A session is saved with its first answer, not when it opens | saved at open, deleted at close if empty, as the JS | yes — S7.1, the quiz run | decision 11 |
| `endedAt` stays nil for a session the app was closed in | set on the next launch | no | decision 12 |
| The answer's bytes keep Foundation's default date form, exact | ISO 8601, which drops fractions of a second | yes — S7.1 | decision 13 |
| `answeredAt` on the answer and on each row | on the answer only | yes — S7.3 | decision 14 |
| A versioned schema from the first build | a plain schema, versioned later | yes — every migration | decision 16; `HistorySchemaV1.swift` |
| No `#Index` | an index on `answeredAt` and `category` | no | decision 17 |
| The weakest category compares accuracy exactly; ties go to the larger sample, then case order | whole percents, as the JS | yes — S7.3 | decision 18 |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **91 tests in 15 suites pass** (86 in 14 before; 5
  new in 1). The one known issue was there before.
- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **250 tests in 51 suites pass**. SarfCore is
  untouched: `git diff c812716..u/skeleton-records -- ios/Packages/SarfCore` is empty.
- `ios/tools/agent-app-test.sh <worktree>`: **127 tests in 13 suites pass** on the last code commit, `a563e45`. The
  four new suites hold 17 tests, so 110 in 9 before (counted, not run at the base).
- No JS touched, so the smoke suite, the corpus check and a parity snapshot don't apply.
- Deliberate breaks I made myself (the checker's gate 2 is separate). The six SarfQuiz ones were made one at a time.
  The five app ones were made in one run, each in a different file, and each failure is traced to its break by the
  expectation that failed. Every file was put back with `git checkout`, and the status was clean after.

  | break | caught by |
  |---|---|
  | `replay` saved as `"replays"` | `eachKindIsSavedLikeThis`, `eachKindReadsBackEqual` |
  | `"custom"` read back as `.endless` | `eachKindReadsBackEqual` |
  | two drills swapped in case order | `theThreeDrillsSavedIds` |
  | `custom` saved as `"salim"`, a drill's id | `eachKindIsSavedLikeThis`, `noTwoKindsShareASavedName` |
  | an unknown name read as `.custom` | `aNameThatIsNoKindReadsAsNil` |
  | the `mazeed` drill not read back | `eachKindReadsBackEqual` |
  | a verdict's `tense` copied from the voice | `aChartCellsRowKeepsEveryFactOfTheWord` (`:18`), `theVerbTypeSavedIsTheGranularOne`, `aColumnIsQueriedByItsRawValue` (`:75`) |
  | a verdict's `bab` dropped to `nil` | `aChartCellsRowKeepsEveryFactOfTheWord` (`:17`) |
  | an answer's rows nullified, not cascaded, on delete | `theLinksAndWhatDeletingDoes`, `deletingASessionDeletesItsAnswersAndEveryRow`, `deletingAnAnswerDeletesItsRowsOnly` |
  | the kind saved as Swift's description, `"preset(SarfQuiz.DrillPreset.salim)"` | `theKindIsSavedAsItsRawValue`, `aColumnIsQueriedByItsRawValue` (`:79`) |
  | the schema version 1.1.0 | `theVersionIsOnePointZero` |

**Not checked:** nothing writes or reads these records in the app yet, so no screen was driven. The model container
is not made in the app (wiring, with S7.1), so the records have only been used in the tests' in-memory store. No
on-disk store was opened, and no migration was tried.

## Checker found

*Written by the checker.*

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
