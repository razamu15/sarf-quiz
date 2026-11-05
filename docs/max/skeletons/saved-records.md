# Skeleton · Saved records and the stats queries

*What history saves, and what Home and More ask of it. A stored name can't change later without a migration, so
this shape is the one to get right first.*
*The records are in `ios/Awzan/Models/`; `SessionKind` and `DrillPreset` are in
`ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/`. They hold no logic. S7.1 fills the writer, S7.3 the queries.*

**How to read it.** Section f, the decisions, is what needs you: decisions 1 and 4 most. Sections a and d are the
proof that every field is needed. Paths are short: `store.js` is `web-prototype/js/history/store.js`,
`history-and-stats.md` is `product-spec/reference/history-and-stats.md`, `01-home.md` is
`product-spec/screens/01-home.md`, and so on. *Q4*, *Q22* and the like are the stats catalogue's numbers
(`history-and-stats.md:89–122`).

---

## a · What asks these types

Every question a consumer asks of saved history. **have**: the JS answers it today. **new**: the spec asks and the
JS does not. Section d traces each field back to these numbers.

### The quiz run and the history writer

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 1 | Start a session: what started it, its plan, when. | have | `store.js:94–104`, `home.js:87`, `practice.js:40` | `SavedSession` |
| 2 | Save each answer the moment it is given. | have, in memory until the end | `store.js:111–114` | `SavedAnswer`, one at a time |
| | | new, at once | `history-and-stats.md:47` | |
| 3 | One stats row per verdict: five for a parse card, one for anything else. | have | `store.js:56–72`; `history-and-stats.md:33` (D-78) | `SavedVerdict` |
| 4 | Close the session at Results or on quitting. Keep none with no answers. | have | `store.js:117–124`, `results.js:35`, `quiz.js:164`; `history-and-stats.md:49` | `endedAt`, `savedAnswers` |
| 5 | What started it: which drill, or Practice? | have, as `mode` | `home.js:87`, `practice.js:35`; `05-results.md:81` | `SessionKind`, saved as `sessionKind` |
| 6 | *Same setup again*: a new session from this one's plan. | have, in memory | `results.js:100–104`; `05-results.md:71` | `plan`, `SessionKind.replay` |
| 7 | *Drill these again*: the misses, as asked, keeping the original plan. | new | `05-results.md:72` (D-50), `:108` | `SessionKind.drillTheMisses`, `plan` |

### Home

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 8 | Is there any history at all? ("No drills yet") | have | `home.js:58–60`, `queries.js:52`; `01-home.md:71` | any `SavedVerdict` row |
| 9 | The day streak. | have, by the UTC day | `queries.js:14–19`, `:38–42` | `SavedVerdict.answeredAt` |
| | | new, by the local day | `01-home.md:64`, `history-and-stats.md:68` | |
| 10 | This week: answers today and on the six days before. | have | `queries.js:44`, `:50`; `01-home.md:65` | `SavedVerdict.answeredAt` |
| 11 | All-time accuracy. | have, `0` with no answers | `queries.js:21`, `:45–48` | `SavedVerdict.isCorrect` |
| | | new, absent with no answers | `history-and-stats.md:70` | |
| 12 | The weakest category, among those with about 20 answers or more. | new | `01-home.md:67`, `:69`; `history-and-stats.md:63`, `:71` | `SavedVerdict.judgementCategory`, `isCorrect` |
| 13 | The hero: the last drill started from Home. | new | `01-home.md:90–92` (Q-05) | `SavedSession.sessionKind`, `startedAt`; not its plan (decision 19) |

### Results

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 14 | The setup label: `Sound verbs · Parse the word`. | new | `05-results.md:14`, `:81`, `:84` | `SessionKind`, and the plan's quiz type |
| 15 | The streak line, read after the session is closed. | have | `results.js:35`, `:95`; `05-results.md:65`, `:79` | 9, after 4 |

Results' other numbers count the finished run's own answers, not the store (`history-and-stats.md:66`).

### More

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 16 | How many answers are stored? | have, counting rows | `more.js:34–36`; `06-more.md:28`, `:44` | the number of `SavedVerdict` rows |
| 17 | Delete everything. | have | `store.js:136–139`, `more.js:41`; `06-more.md:45`, `:49` | every record, and the cascades |

### The stats screens, later

Their screens wait behind `detailedStats`; the records keep what they need from the first build (`TECHNICAL_PLAN`
B.3, *Tiering*).

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 18 | Q4 how many quizzes; Q5 how many answers. | have | `queries.js:47`; `history-and-stats.md:96–97` | `SavedSession` rows, `SavedVerdict` rows |
| 19 | Q7–Q15 accuracy by category, form, verb type, tense, voice, mood, slot, bāb, root, quiz type; each one scoped to one quiz type. | have | `queries.js:57–77`; `history-and-stats.md:100–109` | the nine word columns, `quizType`, `judgementCategory` |
| 20 | Q16 accuracy per day, absent on a day with no answers. | have | `queries.js:80–96`; `history-and-stats.md:111` | `answeredAt`, `isCorrect` |
| 21 | Q17 sessions per week; Q22 the session list: date, kind, score. | have, the score counting rows | `queries.js:146–155`; `history-and-stats.md:112`, `:120` | `startedAt`, `sessionKind`, each answer's verdicts |
| | | new, the score counting words (D-77) | `history-and-stats.md:38` | |
| 22 | Q18 weak spots: category × form, above a floor. | have | `queries.js:98–123`; `history-and-stats.md:114` | `judgementCategory`, `form` |
| 23 | Q20 confusion pairs: wanted → picked. | have, not for parse | `queries.js:132–143`; `history-and-stats.md:117` | the wrong rows, then their saved answer |
| 24 | Q21 the distractor profile: which of the options offered was picked. | new | `history-and-stats.md:118` | the saved answer |
| 25 | Q23 a session as it was asked, in order. | new | `history-and-stats.md:121`, `:140` | `savedAnswers` by `answeredAt`; each answer |
| 26 | Q24 run this setup again, the plan checked. | new | `history-and-stats.md:122` | `plan`, through `QuizPlan.restore` |

### Reading back

| # | The question | | Where | Answered by |
|---|---|---|---|---|
| 27 | A saved answer this version can't decode. | have, all history dropped | `store.js:74–80` | its rows still count; `SavedAnswer.answeredAt` keeps its place |
| 28 | A saved plan that names something gone. | have | `history-and-stats.md:43`; `QuizPlan.restore` (S2.1) | `plan` |
| 29 | A saved kind this version doesn't know. | new | `CHECKLIST.md` 1–2 | `SessionKind(rawValue:)` is `nil` |

---

## b · The records, and how they nest

```
 SavedSession                      one per session
 ├ sessionKind    String           SessionKind's raw value                 "salim" · "custom" · "endless" · "replay" · "drillTheMisses"
 ├ plan           Data             the QuizPlan's own JSON ──▶ read back only through QuizPlan.restore
 ├ startedAt      Date
 ├ endedAt        Date?            nil while it runs, and for one the app was closed in
 └ savedAnswers   [SavedAnswer]    deleted with the session
    │
    └ SavedAnswer                  one per question answered
      ├ answer          Data       the whole Answer, which holds its Question
      ├ answeredAt      Date
      ├ savedSession    SavedSession?
      └ savedVerdicts   [SavedVerdict]     deleted with the answer
         │
         └ SavedVerdict            one per verdict: the stats index
           ├ rootKey · form · verbType · bab? · tense? · voice? · mood? · slot? · derivedNounType?    copied from the question's WordSpec
           ├ quizType                                                                                 copied from Question.quizType
           ├ judgementCategory · isCorrect                                                            the verdict, from Answer.verdicts
           ├ answeredAt                                                                               copied from Answer.answeredAt
           └ savedAnswer     SavedAnswer?

 In SarfQuiz:   SessionKind   preset(DrillPreset) · custom · endless · replay · drillTheMisses
                DrillPreset   salim · mutall · mazeed
 In the app:    HistorySchemaV1   version 1.0.0; the three records are declared inside it
                HistoryRecords    SavedSession = HistorySchemaV1.SavedSession, and the same for the other two

 Who touches them (next units):
   the quiz run ──▶ its recorder ──▶ HistoryService ──writes──▶ all three
   HomeModel · ResultsModel · MoreModel ──▶ StatsService ──counts──▶ SavedVerdict rows, and SavedSession for the hero
   the history browser, later ──▶ SavedAnswer.read() ──▶ Answer, or "can't be read"
```

**One card, as saved.** The first card of a Practice session, Parse the word over Forms I and X, ten questions:
تَنْصُرُ, with the doer row wrong.

```
 SavedSession   sessionKind "custom" · startedAt 21:30 · endedAt 21:42
                plan {"forms":["I","X"],"length":10,"moods":["raf"],"quizType":"identify",
                      "tenses":["madi","mudari"],"verbTypes":["salim"],"voices":["malum","majhul"]}
 └ SavedAnswer  answeredAt 21:31:07 · answer: the parse card for تَنْصُرُ, its options in order, and what was picked
   ├ SavedVerdict   نصر · I · salim · au · mudari · malum · raf · 3fs · nil   identify · form    ✓
   ├ SavedVerdict   (the same nine facts)                                      identify · tense   ✓
   ├ SavedVerdict                                                              identify · mood    ✓
   ├ SavedVerdict                                                              identify · voice   ✓
   └ SavedVerdict                                                              identify · doer    ✕
```

The plan's keys are sorted here for reading. A plain `JSONEncoder` writes them in its own order, and nothing compares
the bytes but a test that encodes the same plan the same way.

A derived-noun question is one answer and one row: `خرج · X · salim · nil · nil · nil · nil · nil · ismMaful ·
derived · derivedKind ✓`. Nil means the fact does not apply: Form X has no bāb, a noun has no tense.

After that one card, Home reads: streak 1 · this week 5 · accuracy 4 of 5 · no weakest row (each category has 1
answer, under the floor of 20). More reads "5 answers stored on this device". Results reads `0 / 1`: the card was
wrong.

---

## c · The files

Lines are the file's whole length.

| file | owns | lines |
|---|---|---|
| `Awzan/Models/SavedSession.swift` | one session: its kind, plan, times and answers | 55 |
| `Awzan/Models/SavedAnswer.swift` | one answer: its bytes, when, its session and its rows | 45 |
| `Awzan/Models/SavedVerdict.swift` | one verdict as an index row, and the init that copies a `WordSpec` | 83 |
| `Awzan/Models/HistorySchemaV1.swift` | schema version 1.0.0; the three records above are declared inside it | 27 |
| `Awzan/Models/HistoryRecords.swift` | the plain names the app uses for the current version's records | 18 |
| `SarfQuiz/Models/SessionKind.swift` | the five kinds, and the one string each is saved as | 62 |
| `SarfQuiz/Models/DrillPreset.swift` | Home's three drills, by id | 17 |

Tests. In `ios/AwzanTests/`: `HistorySchemaTests` (the version, the three entity names, the three records it lists
and declares inside it, every column with its type and optionality, every link with its delete rule),
`SavedVerdictTests` (each fact saved as its raw value, nil where it can't apply, the granular verb type),
`SavedSessionTests` (the kind as its raw value, the plan byte for byte and back through `restore`),
`HistoryStoreTests` (in an in-memory store: a parse card is one answer and five rows, a column is queried by its raw
value, deleting cascades), and `HistoryContainer` (the in-memory store and the sample words they share). In
`SarfQuizTests/`: `SessionKindTests` (every kind's saved name, each read back as the same case, no name shared by a
drill and a kind, an unknown name refused).

---

## d · Every field, and the questions it answers

| type | field | answers |
|---|---|---|
| `SavedSession` | `sessionKind` | 5, 13, 14, 21 |
| | `plan` | 1, 6, 7, 26, 28. Not 13: the hero builds its drill's plan again (decision 19) |
| | `startedAt` | 1, 13, 21, 25 |
| | `endedAt` | 4, and no reader yet: kept because the spec's record has it (decision 20) |
| | `savedAnswers` | 2, 4, 17, 21, 25 |
| `SavedAnswer` | `answer` | 23, 24, 25, 27 |
| | `answeredAt` | 25, 27 |
| | `savedSession` | 2, 21, 25 |
| | `savedVerdicts` | 3, 17, 21 |
| `SavedVerdict` | each row | 3, 8, 10, 16, 18 |
| | `rootKey` | 19 (Q13) |
| | `form` | 19 (Q8), 22 |
| | `verbType` | 19 (Q9) |
| | `bab` | 19 (Q12) |
| | `tense` · `voice` · `mood` | 19 (Q10) |
| | `slot` | 19 (Q11) |
| | `derivedNounType` | 19 (`queries.js:59`, `history-and-stats.md:32`) |
| | `quizType` | 19 (Q14, Q15) |
| | `judgementCategory` | 3, 12, 19 (Q7), 22 |
| | `isCorrect` | 3, 11, 12, 19, 20, 21, 22, 23 |
| | `answeredAt` | 9, 10, 15, 20 |
| | `savedAnswer` | 3, 17, 23 |
| `SessionKind` | `.preset(DrillPreset)` | 5, 13, 14 |
| | `.custom` · `.endless` | 5, 14 |
| | `.replay` | 6, 26 |
| | `.drillTheMisses` | 7 |
| | its raw value | 5, 29 |
| `DrillPreset` | the type | 5, 13, 14 |
| `HistorySchemaV1` | the type | every one: the store is made from it |

**What the JS has that is not here**, because no question above needs it saved:

| JS field | why it went | the question it served now reads |
|---|---|---|
| session `id`, `s` + the time (`store.js:96`) | each record has SwiftData's own id | 25: the record |
| a session's `rows` array | rows belong to their answer | 3: `savedVerdicts` |
| `mode: 'unknown'`, for an answer with no open session (`store.js:112`) | no answer is saved without its session | 2: the writer saves the session with its first answer |
| the whole answer copied onto each row (`store.js:66`) | stored once | 23: `SavedVerdict.savedAnswer` |
| `formId`, `derivedKind`, `correct` | named as their Swift fields: `form` (ledger 3), `derivedNounType` (ledger 2), `isCorrect` | 19 |
| `week`, seven counts per day (`queries.js:44`) | Home shows one number now: no sparkline (`01-home.md:60`) | 10 |
| `hasHistory`, `total`, as fields of one summary | each is its own query | 8, 16 |
| the streak's 400-day limit (`queries.js:39`) | a streak has no upper limit | 9 |

---

## e · What the next units fill

Signatures only. S7.1 writes the first two blocks, S7.3 the third.

```swift
// HistoryService.swift
/// The one writer of saved history. It reads no setting, so no flag can stop history being kept.
/// Used by: the quiz run (through the recorder it is given), More's Delete my history.
@MainActor final class HistoryService {
    init(context: ModelContext)

    /// A session about to begin. It is saved with its first answer, so one with none is never saved.
    func openSession(_ sessionKind: SessionKind, plan: QuizPlan, startedAt: Date) throws -> SavedSession

    /// Saves one answer and a row for each of its verdicts, at once.
    func record(_ answer: Answer, in session: SavedSession) throws

    /// Sets `endedAt` when Results appears or the student quits.
    func closeSession(_ session: SavedSession, endedAt: Date) throws

    /// Deletes every saved session, answer and verdict. Settings are not touched.
    func deleteAllHistory() throws
}
```

- `openSession` encodes the plan with `JSONEncoder` as `QuizPlan` encodes itself.
- `record` saves the session too, if this is its first answer. It encodes the answer once, into
  `SavedAnswer.answer`, with a plain `JSONEncoder`: dates in Foundation's own form (decision 13). Then, for each of
  `answer.verdicts` (the Question and Answer skeleton's), one `SavedVerdict(wordSpec: answer.question.wordSpec,
  quizType: answer.question.quizType, judgementCategory: verdict.category, isCorrect: verdict.isCorrect, answeredAt:
  answer.answeredAt)`. It saves the context before it returns, so a killed run keeps every answer given
  (`history-and-stats.md:47`, `:136`).
- `SavedVerdict.init` is the one place that knows which field goes in which column, and `record` is its one caller.
  Neither init is memberwise: `SavedVerdict`'s takes a whole `WordSpec`, and `SavedSession`'s a `SessionKind`, so a
  column can't be given a misspelt id.
- `closeSession` on a session with no answers does nothing: it was never saved (decision 11).
- `deleteAllHistory` deletes each of the three types by type (decision 8).

```swift
/// A saved answer read back, or the fact that this version can't read it.
enum SavedAnswerReading {
    case readable(Answer)
    case unreadable(answeredAt: Date)
}

extension SavedAnswer {
    /// Used by: the session detail, confusion pairs, the distractor profile.
    func read() -> SavedAnswerReading
}
```

Nothing in v1 calls `read()`: Results and *Drill these again* read the run's own answers.

```swift
// StatsService.swift
/// Every number Home, Results and More show from history, counted from the saved rows each time it is asked.
/// Used by: HomeModel, ResultsModel (the streak line), MoreModel.
@MainActor struct StatsService {
    init(context: ModelContext, calendar: Calendar)

    func dayStreak(asOf now: Date) throws -> Int
    func answersThisWeek(asOf now: Date) throws -> Int
    func overallAccuracy() throws -> Accuracy?
    func weakestCategory(minimumAnswers: Int) throws -> CategoryAccuracy?
    func lastDrillPreset() throws -> DrillPreset?
    func storedAnswerCount() throws -> Int
}

/// Right out of answered, over some verdicts: 23 of 40. `answered` is at least 1.
struct Accuracy: Hashable, Sendable { let correct: Int; let answered: Int }

/// One category's accuracy: Iʿrāb, 23 of 40.
struct CategoryAccuracy: Hashable, Sendable { let judgementCategory: JudgementCategory; let accuracy: Accuracy }
```

- **`dayStreak`.** Local days in a row with at least one row, counting back from today's local day. A today with
  none yet doesn't break it: the count starts from yesterday. No upper limit. `0` when neither today nor yesterday
  has an answer.
- **`answersThisWeek`.** Rows answered on today's local day or the six before. The bound is
  `calendar.date(byAdding: .day, value: -6, to: startOfToday)`, so a clock change still gives seven whole days.
- **`overallAccuracy`.** Right rows out of all rows. `nil` with none, never 0: Home then shows "No drills yet" (8).
  It mixes reading and writing (Q-08); that is an `ACCEPTED TRADE-OFF` comment in it.
- **`weakestCategory`.** Of the categories with at least `minimumAnswers` rows, the one with the lowest accuracy,
  compared exactly. A tie goes to the larger sample (`01-home.md:67`), then to the category first in
  `JudgementCategory`'s order. No default floor: Home passes 20. A category id this version doesn't know is left
  out, since it has no label. `nil` when none qualifies: Home draws no row.
- **`lastDrillPreset`.** The drill of the latest session, by `startedAt`, whose kind is a drill. `nil` before the
  first: Home shows Sound verbs with "Start here" (Q-05's default). A kind this version can't read is not a drill.
- **`storedAnswerCount`.** The number of `SavedVerdict` rows (decision 8). `0`: More says "Nothing stored yet".
- **The calendar.** The app passes `Calendar.autoupdatingCurrent`. Tests pass a fixed time zone, and cross a UTC
  midnight (`history-and-stats.md:142`).

**With the quiz run's skeleton, not these units:** the recorder the run is given. It opens, records and closes;
tests give the run one that does nothing (`history-and-stats.md:50`).

---

## f · Decisions in this skeleton

Each has the JS way, the spec's way, an example of each, and the default built. Nothing is saved yet, so any of
these is free to change now. After S7.1 ships, each is a migration.

### 1 · One index row per answer, or one per verdict

- **JS.** One row per verdict, each a full copy. `rowsFor` spreads the word's fields onto each row and embeds the
  whole answer on every one (`store.js:56–72`). A parse card is five rows and five copies of its answer. The JS's
  own note says the fix, if that proves heavy, is "a shared question record the rows point at, NOT collapsing the
  fan-out" (`store.js:49–54`).
- **Spec.** D-78: "A parse answer writes one row per axis… all pointing at the same embedded Answer"
  (`history-and-stats.md:33–36`). `TECHNICAL_PLAN` B.3 has one `AnswerRecord` holding the columns and the payload
  together (`TECHNICAL_PLAN.md:187–209`). It has one `category` per record, so it predates the fan-out.
- **Built.** Two records. `SavedAnswer`, one per question answered, holds the bytes. `SavedVerdict`, one per
  verdict, holds the index and points at its answer.
  - The parse card for تَنْصُرُ: one `SavedAnswer`, five `SavedVerdict`s: form ✓ · tense ✓ · mood ✓ · voice ✓ ·
    doer ✕.
  - نَاصِر, which derivative is it: one `SavedAnswer`, one `SavedVerdict`, `derivedKind`.
- **Alternatives.**
  - (a) One record per verdict, each with its own copy of the answer: B.3 with D-78, as the JS. One entity. But a
    parse card saves its answer five times, and showing a session again (25) has to fold five rows back into one
    card by matching their bytes.
  - (b) One record per answer, as B.3 has it. A parse card then has one `category`, so Home's weakest row could only
    ever say "parse". It undoes D-78.
  - (c) An answer record, and a row per verdict pointing at it. **Built.**
- **What follows.** Every Home number and More's count count verdicts; Results' score counts cards. The named
  comment for the two denominators is on `SavedVerdict`.

### 2 · Which columns are stored, and which are read off the saved answer

- **JS.** Every field of the word, the quiz type, the category, the verdict and the time are copied onto each row
  (`store.js:57–61`). Confusion pairs read `expected` and `given` off the embedded answer (`queries.js:136`).
- **Spec.** The flat index, "rootKey · formId · verbType (granular) · bab · tense · voice · mood · slot ·
  derivedKind · quizType · category · correct · answeredAt", because "the on-device store cannot index into an
  embedded value" (`history-and-stats.md:32`).
- **Built.** A column is stored where a query filters, groups, sorts or counts by it. Everything else is read off the
  saved answer.
  - On each verdict: the nine facts of the word, `quizType`, `judgementCategory`, `isCorrect`, `answeredAt`. Each
    is named as the field it copies: `WordSpec.form` is `form`, `Question.quizType` is `quizType`. The category is
    named after its type instead, since `Question.category` is a `QuestionCategory`: a parse card's is `parse`, and
    its doer row's `judgementCategory` is `doer`.
  - On the answer: `answeredAt`, so a session's answers sort in the order given, and one that can't be decoded keeps
    its place.
  - Read off the saved answer: what was offered, picked and wanted; the readings; the question itself (23, 24, 25).
  - Stored nowhere: a card's own verdict (every row right) and a session's score (21). Both are counted from the
    rows.
- **As plain strings.** Each column is its type's raw value: `"ajwaf_waw"`, `"3fs"`, `"doer"`. A predicate compares
  it: `#Predicate { $0.judgementCategory == doer }`, with `let doer = JudgementCategory.doer.rawValue`. The init takes each
  value as its type, and the word as one `WordSpec`, so a row can't hold a misspelt id or mix two words.
- **Reading a column back as its type is the query's.** An id this version doesn't know is a call only the query has
  the context for. So the records have no typed accessors.
- **Alternatives.**
  - (a) The word's facts on the answer, and only the category, the verdict and the time on each row. Nothing copied
    five times. But every stat by form or tense then joins through the link, and the spec's flat index is gone.
  - (b) Also the picked and wanted keys on each row, so confusion pairs need no decoding. A list column, for a screen
    not yet built; it can be filled from the saved answers when it is.
  - (c) The enums themselves as columns. SwiftData can save a `Codable` enum, but a predicate can't reliably compare
    one.
  - (d) Flat on the verdict, as raw strings. **Built.**

### 3 · How the plan is stored

- **JS.** As JSON, verbatim: `JSON.parse(JSON.stringify(plan))` (`store.js:100`).
- **Spec.** "The plan is stored verbatim with each session… validated on the way back in (`planFrom`), dropping —
  and reporting — anything that no longer exists" (`history-and-stats.md:43`). B.3: `var plan: Data // the encoded
  QuizPlan` (`TECHNICAL_PLAN.md:183`).
- **Built.** `plan: Data`, as `QuizPlan` encodes itself: each axis a list in its type's case order, the length a
  number or `"endless"`. It comes back only through `QuizPlan.restore(from:playableTypes:)`.
  - A Sound verbs drill saves `{"forms":["I"],"length":5,"moods":["raf"],"quizType":"identify","tenses":["madi",
    "mudari"],"verbTypes":["salim","mudaaf"],"voices":["malum"]}`.
  - A plan saved with mahmūz, read back while mahmūz is held back, comes back without it, and `dropped` says so.
  - *Drill these again* saves the plan of the session whose misses it drills (D-50).
- **Alternatives.**
  - (a) A column per axis. Queryable, but nothing queries by plan, and every new plan field is a migration.
  - (b) A `Codable` attribute. SwiftData would decode it itself, past `restore`'s checks. `QuizPlan` is not
    `Decodable` for exactly this reason.
  - (c) Bytes, read through `restore`. **Built.**

### 4 · The kinds of session

- **JS.** A string, `mode`: the drill's id (`"salim"`), `"custom"` or `"endless"` (`home.js:87`, `practice.js:35`).
  *Same setup again* re-runs the same build, so it saves the same mode again (`results.js:100–104`).
- **Spec.** "`mode` (preset id · `custom` · `endless` · the replay mode)" (`05-results.md:81`). *Drill these again*
  "obliges… a new session mode (store the original plan)" (`:72`). So the spec names four. Nothing owns the list
  today; the plan's default is five (`MAX_UTILISATION_PLAN.md`, Appendix B).
- **Built.** `SessionKind`, in SarfQuiz so the quiz run can be given it.
  - A Sound verbs drill: `.preset(.salim)`.
  - Practice, 10 questions: `.custom`. Practice, endless: `.endless`.
  - *Same setup again*, after any of them: `.replay`, with the plan read back.
  - *Drill these again*: `.drillTheMisses`, with the original plan.
  - `DrillPreset` holds only the three ids, the JS's own (`drills.js:33–49`). Each drill's plan, title and
    description are Home's drills'.
- **Where it departs from the JS.** *Same setup again* saves `replay`, not the session's own kind again, so a repeat
  is told apart from a first start. **The cost:** a replay doesn't say which drill its plan came from. Results' setup
  label for a second round of Sound verbs can't say "Sound verbs" from the kind alone.
- **Alternatives.**
  - (a) *Same setup again* saves the session's own kind, as the JS. A second Sound verbs round is `.preset(.salim)`
    again; the label and the hero work as they did. A repeat looks like a first start, and `replay` is left for the
    history browser's *run this setup again*.
  - (b) A replay says what it repeats: `.replay(of: .preset(.salim))`, saved `"replay:salim"`. Nothing is lost. The
    kind nests, and a replay of a replay has to be flattened.
  - (c) Two facts: the setup (`salim` · `custom` · `endless`) and how it began (`fresh` · `replay` ·
    `drillTheMisses`). Each means one thing. The five kinds become up to nine pairs.
  - (d) Five flat kinds. **Built**, as the plan's default.
- **Also.** `endless` repeats a fact the plan holds: its `length` is `.endless`. A replay of an endless session is
  `replay`, and its plan still says endless. Alternative: four kinds, endless read off the plan alone.

### 5 · How the kind is stored

- **JS.** `mode: 'salim'`, one string.
- **Spec.** B.3: `var mode: String // preset id | "custom" | "endless"` (`TECHNICAL_PLAN.md:182`).
- **Built.** One string column, `sessionKind`: the drill's id, else the kind's name. `"salim"`, `"mutall"`,
  `"mazeed"`, `"custom"`, `"endless"`, `"replay"`, `"drillTheMisses"`. `SessionKind.rawValue` writes it;
  `SessionKind(rawValue:)` reads it, `nil` for a name it doesn't know. Home's hero finds every drill with one
  comparison, `drillIDs.contains($0.sessionKind)`.
- **No drill's id may be a kind's name.** `==` on a `RawRepresentable` type compares the saved names, so a drill with
  the id `endless` would be equal to `.endless`, and every endless session would read back as that drill. The tests
  walk every drill in `DrillPreset.allCases`, so a drill added later is checked against the four names too, and
  they compare each read-back case by case, not with `==`.
- **The name.** `sessionKind`, after its type. The JS and the spec say `mode`, which here already names a response
  mode.
- **Alternatives.**
  - (a) Two columns, `sessionKind: "preset"` and `drillPreset: "salim"`. Each means one thing, but the two can
    disagree.
  - (b) JSON, `{"preset":"salim"}`, as `OptionKey` saves. No predicate can then find the drills.
  - (c) One string. **Built.**

### 6 · A saved answer that no longer decodes

- **JS.** `load()` catches a broken store and returns an empty history: everything is gone, silently
  (`store.js:74–80`).
- **Spec.** Nothing. The checklist: absence is a value, and nothing is silently corrected.
- **When it happens.** A later version changes `Answer`'s shape, or a raw value inside it stops being a case: a verb
  type removed.
- **Built.**
  - No stat decodes an answer, so an unreadable one still counts in every number through its rows.
  - A screen that shows answers again reads each through one function, `read()`. It returns `.readable(Answer)` or
    `.unreadable(answeredAt:)`: never a `nil` to filter out, never a throw to `try?` away. The session detail then
    shows its place: "This answer can't be shown in this version", at its time.
  - Nothing deletes it but *Delete my history*.
  - The plan has the same rule already: `restore` throws `PlanRestoreError.unreadable`, and a replay from history
    then says it can't. A kind this version can't read is not a drill to Home's hero.
- **In v1** nothing decodes a saved answer. This decision binds the stats screens.
- **Alternatives.**
  - (a) Drop the whole history, as the JS does. One old record empties Home.
  - (b) Skip it. A session shows four of its five questions, with no word why.
  - (c) Stop the app. One old record locks the student out.
  - (d) Delete it on read. Gone for good.
  - (e) A result the reader must handle. **Built.**

### 7 · The streak's day boundary

- **JS.** The UTC day: `toISOString().slice(0, 10)` (`queries.js:14–19`). An answer at 21:30 in New York is filed
  under the next day, so every evening west of UTC miscounts.
- **Spec.** "Consecutive local calendar days"; "a session at 23:30 local counts for that local day"
  (`01-home.md:64`, `:114`; `history-and-stats.md:60`, `:68`, `:142`).
- **Built.** A day is worked out from `answeredAt` with an injected `Calendar`, in its time zone, when the stat is
  read. Nothing about the day is stored.
  - 23:30 on 3 Nov in New York is 04:30 on 4 Nov in UTC. Read in New York, it counts for 3 Nov.
- **What follows.** A day is the reader's local day, not the answerer's. Answer at 23:30 in New York, fly to London,
  and that answer moves to 4 Nov.
- **Alternatives.**
  - (a) The UTC day, as the JS. The spec forbids it (Q-16).
  - (b) The local day when answered, stored on every row: `answeredDay: "2026-11-03"`. A day never moves. One more
    column, and every stat by day must use it rather than `answeredAt`.
  - (c) The local day when read. **Built.**
- **This week** uses the same days: today and the six before, not the last 168 hours.

### 8 · What *Delete my history* removes, and what its count counts

- **JS.** `deleteAll()` removes the one storage key and drops the session in progress (`store.js:136–139`). The count
  is every row (`more.js:34–36`): a parse card counts as five.
- **Spec.** "Delete all 2,341 stored answers? This cannot be undone." "All sessions and answers are removed."
  Settings are not cleared (`06-more.md:44–49`). D-78: "an 'answer' in history is therefore an axis judgement, not a
  card" (`history-and-stats.md:37`).
- **Built.**
  - It deletes every `SavedSession`, `SavedAnswer` and `SavedVerdict`, each by its type. The cascades would do it from
    the sessions alone. Deleting each type too means a row whose link broke can't outlive the delete and keep Home
    from saying "No drills yet".
  - The count is the number of `SavedVerdict` rows, as the JS: the same unit as *this week*. Ten Sound verbs drills,
    about four rows a card: "Delete all 200 stored answers?"
  - Settings stay. Nothing else is stored, so Home is back to "No drills yet" and its hero to Sound verbs.
  - No session is open during a delete: the quiz is a cover over the tabs, so More can't be reached while one runs.
- **Alternatives.**
  - (a) Count answers, one per card: "Delete all 50 stored answers?" for the same ten drills. Truer to what the
    student did, but *this week* would say 200 where More says 50.
  - (b) Count rows. **Built.**

### 9 · The records' names

- **JS.** Plain objects in one stored list, `{ sessions: [{ …, rows: [...] }] }`, under the key `sarf.history.v2`
  (`store.js:22`, `:94–104`). No type name is stored.
- **Spec.** B.3 has `QuizSessionRecord` and `AnswerRecord` (`TECHNICAL_PLAN.md:179`, `:187`). B.2's module list has
  `PersistedSession · PersistedAnswer` (`TECHNICAL_PLAN.md:153`).
- **Built.** `SavedSession`, `SavedAnswer`, `SavedVerdict`. "Saved" says what each is with no suffix to know, and
  the docs already say "the saved answers". A class name is the stored entity name: the store holds `SavedVerdict`
  rows where B.3's would hold `AnswerRecord`s.
- **The category column** is `judgementCategory`, after its type. The JS and the spec say `category` (`store.js:70`,
  `history-and-stats.md:32`), and B.3 reads it as "the id of the rule that built it" (`TECHNICAL_PLAN.md:202`), which
  is a `QuestionCategory`. On the parse card for تَنْصُرُ the question's `category` is `parse`, and its doer row's
  `judgementCategory` is `doer`.
- **Instead.** B.3's names. Or `category`, as the JS and the spec, with two meanings on a parse card.

### 10 · The links' names

- **JS.** A session's `rows` (`store.js:101`), and each row's embedded `answer` (`store.js:66`).
- **Spec.** B.3: `answers` on the session (`TECHNICAL_PLAN.md:184`), and no link back.
- **Built.** Each named after its type: `savedAnswers`, `savedSession`, `savedVerdicts`, `savedAnswer`.
  `SavedAnswer.answer` is already the answer's bytes, so a verdict's link called `answer` would read
  `verdict.answer.answer`.
- **Instead.** `answers`, `session`, `answer`.

### 11 · When a session is first saved

- **JS.** The open session is held in memory with its rows, and saved at close only if it has any
  (`store.js:94–124`). A run killed after two answers keeps nothing.
- **Spec.** Each answer is saved the moment it is given (D-51), and a session with no answers is discarded
  (`history-and-stats.md:47`, `:49`).
- **Built.** A session is saved with its first answer. Killed after two answers: the session and both answers are
  kept. Closed before any: nothing was saved.
- **Instead.** Save it when it opens, and delete it at close if it has no answers. A run killed before its first
  answer would then leave an empty session for good, counted in Q4.

### 12 · A session the app was closed in

- **JS.** Can't happen: a killed run saves nothing (`store.js:117–124`).
- **Spec.** A session is closed when Results appears or the student quits, and a killed run keeps its answers
  (`history-and-stats.md:47`, `:49`). Nothing says when such a session ended.
- **Built.** `endedAt` stays `nil`. Answered at 21:31 and 21:32, killed at 21:33: `endedAt` is `nil`.
- **Instead.** Set it on the next launch, to the last answer's time, 21:32: a time the session didn't end at.

### 13 · How dates are written in the answer's bytes

- **JS.** ISO strings with milliseconds, `new Date().toISOString()`: `"2026-11-04T21:31:07.412Z"` (`store.js:24`).
- **Spec.** Nothing.
- **Built.** `Answer`'s own JSON from a plain `JSONEncoder`: dates in Foundation's default form, seconds since 2001,
  exact. 21:31:07.412 UTC on 4 Nov 2026 is `815520667.412`.
- **Instead.** ISO 8601, as the tests' `SavedJSON` writes: `"2026-11-04T21:31:07Z"`. It drops the fraction, so the
  bytes' time and the `answeredAt` column would differ by 0.412 s.

### 14 · Where `answeredAt` is kept

- **JS.** On every row (`store.js:61`), and inside the answer embedded on it.
- **Spec.** In the flat index (`history-and-stats.md:32`).
- **Built.** On the answer and on each verdict. On 4 Nov, *this week* is one predicate on the rows: `answeredAt` on
  or after 29 Oct 00:00.
- **Instead.** On the answer only. Every Home number would then join through the link to filter by time.

### 15 · No typed read accessors on the records

- **JS.** A query reads the strings as they are, and groups an id it doesn't know like any other: `r[field] ?? '—'`
  (`queries.js:68`).
- **Spec.** Nothing.
- **Built.** The records hold the strings only. The query reads each back as its type and decides what an unknown id
  means. `bab` `"au"` reads as `Bab.au`; a `bab` this version doesn't know is left out of a stat by bāb, not counted
  as "no bāb".
- **Instead.** A typed read beside each column: `bab` also read as `Bab?`. Its `nil` would then mean both "no bāb"
  (Form X) and "an id this version doesn't know".

### 16 · A versioned schema, with the records inside it

- **JS.** The version is in the storage key, `sarf.history.v2` (`store.js:22`). A new shape gets a new key and leaves
  the old history behind, which D-57 accepts for the prototype's own test data.
- **Spec.** Nothing on versions. History is kept on the device only (D-52).
- **Built.** `HistorySchemaV1`, version 1.0.0, from the first build, with the three records declared inside it.
  `HistoryRecords` names them for the app: `SavedSession` is `HistorySchemaV1.SavedSession`. SwiftData can't migrate
  between two versions that list the same class, so version 1's records must be its own. To add a column later: copy
  the three into `HistorySchemaV2`, add it there, point the aliases at them, and add a lightweight stage from 1 to 2.
  A class declared inside the schema keeps its plain entity name, `SavedSession`.
- **Instead.**
  - (a) A plain schema, versioned at the first change. SwiftData can adopt an unversioned store later.
  - (b) Versioned, with the records outside it. The first change must then move them in before it can migrate, or
    SwiftData stops with "Duplicate version checksums detected".

### 17 · No database index

- **JS.** None: every query walks every row in memory (`queries.js:66`).
- **Spec.** Nothing.
- **Built.** No `#Index`. The heaviest v1 query, the weakest category, reads every row once.
- **Instead.** `#Index` on `answeredAt` and `judgementCategory`, before anything has measured a need.

### 18 · How the weakest category compares

- **JS.** Each accuracy is rounded to a whole percent and sorted by that (`queries.js:21`, `:75`).
- **Spec.** The lowest accuracy, and a tie goes to the larger sample (`01-home.md:67`).
- **Built.** Exact. Mood at 143 of 250 (57.2%) is weaker than doer at 287 of 500 (57.4%). Only a true tie goes to the
  larger sample, then to the category first in `JudgementCategory`'s order.
- **Instead.** Whole percents, as the JS. Both are then 57%, a tie, and doer is the weakest row for its larger sample.

### 19 · The hero: the last drill, not the last plan

- **JS.** No hero. Each drill is a card, and each start builds its plan from the drill and today's playable types
  (`home.js:81–87`, `drills.js:63–73`).
- **Spec.** "The plan of the last session", read from the "last session's plan + mode" (`01-home.md:90`, `:107`;
  `history-and-stats.md:64`). Q-05 assumes the last preset drill.
- **Built.** `lastDrillPreset()` returns the drill of the latest session a drill started, and Home builds that drill's
  plan again with today's playable types. The saved plan is not read. A Sound verbs plan saved while mahmūz was held
  back has `"verbTypes":["salim","mudaaf"]`. Once mahmūz plays, the hero's plan is sālim, muḍāʿaf and mahmūz.
- **Instead.** Start the saved plan again, through `restore`. The hero would then never pick mahmūz up: each start
  saves the same plan again, and the list under the hero shows only the other two drills (`01-home.md:90`).

### 20 · `endedAt`, which nothing reads yet

- **JS.** Written at close (`store.js:119`), and read by nothing.
- **Spec.** The session record has `startedAt / endedAt` (`history-and-stats.md:21`), and so does B.3
  (`TECHNICAL_PLAN.md:181`). None of the 24 queries reads it.
- **Built.** Kept from the first build. It is the one fact that tells a session closed at Results or by quitting
  (`endedAt` 21:42) from one the app was killed in (`nil`, decision 12), and a session's length needs it. No v1 screen
  shows either.
- **Instead.** Leave it out until a screen asks. Adding an optional column later is a lightweight migration, but
  every session saved before it would read `nil`, the same as one the app was killed in.

---

## Not in this skeleton, and whose it is

- **The app's model container**, local only (D-52), is wiring in `AwzanApp` and `AppModel`, with S7.1.
- **The recorder the quiz run is given** is the quiz run's skeleton.
- **The setup label's wording** for each kind, `replay` and `drillTheMisses` included, is Results'. Q-07(c) covers
  only custom and endless.
- **Starting the hero's drill** is Home's: from the `DrillPreset`, with today's playable types (decision 19).
- ***Drill it*** on the weakest row is deferred (Q-04).
- **A cap on stored answers per endless session** is open (`TECHNICAL_PLAN` open decision 4). It costs nothing until
  the history browser.
- **CloudKit mirroring**, later, needs every attribute optional or given a default. A `FUTURE FIX` in
  `HistorySchemaV1.swift` says so.
