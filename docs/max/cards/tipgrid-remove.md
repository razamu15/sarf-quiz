# tipgrid-remove · the old tip table removed

*Branch `u/tipgrid-remove` · base `53defa46` (`u/tipgrid-merge`) · kind: Logic (SarfQuiz only), docs*

## What was removed

Each was proved unreachable by grep over `ios/` (the `.build` folders aside) before it went. Nothing in the app,
its tests or `Tips/Tables/` called any of it.

| Removed | What it was |
|---|---|
| `Tips/TriggeredTip.swift` | The old table's row, and `Tip.all`, `Tip.fitting(_:in:)`, `Tip.shown(for:)`, `Tip.first(answering:in:)`. |
| `Tips/TriggeredTip+All.swift`, `+QuestionKinds.swift` | The old tables. |
| `Tips/TipTrigger.swift` | The trigger values and `fires(on:in:)`. |
| `Tips/PastVoiceSigns.swift` | The past-voice classes. No `Tables/` file read them; the Voice grids write the same cases out. |
| `TipMistake.otherLetters` | Read only by the `.otherLetters` trigger. No row table asks it. |
| `Tests/…/Fixtures/tips.json` | The JS dump `TipParityTests` read. `Package.swift` copies the folder whole and the fixtures README names no file, so nothing else changed. |

Test files deleted, with what covers their subject now:

| Deleted | Its subject | Covered now by |
|---|---|---|
| `TipParityTests` (6) | The old table and its picks against the JS dump. | Nothing: the new tables have no JS twin. Each row's `*TipsTests` and `*TipGridTests`. |
| `TipTests` (23) | The old table's shape, the two-tip cap, each row's old tips. | `TipLookupTests` (order, no cap, a hole shows none, a right answer gets none), each row's `*TipsTests`. |
| `TipTriggerTests` (27) | Each trigger. | The trigger-only cases go with the triggers. The cases that test `TipMistake` moved (below). `TipMistakeTests` already had mixed up, said for, left out, several right. |
| `TipSweepTests` (9) | Every wrong answer on a real stream gets a tip. | No longer true by design: a cell may be none. The rest moved to `TipLookupSweepTests` (below). |
| `TipPrefixVowelTests` (3) | The old present Voice tips. | `VoiceTipsTests` (يُكْتِبُ, يَكْتُبُ), `TipGridTests` and `docs/tips/voice.md`. |
| `TipPastOpeningVowelTests` (6) | The old past Voice tips. | `VoiceTipsTests` (قِيلَ, قُلْتُ, مُدَّ, مُدِدْتُ, اُشْتُقَّ, دُعُوا), `TipGridTests`. |
| `TipTwoTenseRowTests` (5) | The old two-tense tips. | `VoiceTipsTests.ukhtiba…`, `IrabTipsTests.ukhtiba…`, `DoerTipsTests.takatabu…`, `TipMistakeTests.spellsAnotherTenseToo…`. |
| `PastVoiceSignsTests` (2) | `PastVoiceSigns`. | The Voice grids and their report, `docs/tips/voice.md`, which `TipGridTests` checks against every past word. |

`Used by:` lines naming a removed caller were corrected in `Tip.swift`, `Confusion.swift`, `TipMistake.swift`,
`QuestionSamples.swift`, `ParseRows.swift`, `PronounCardCalls+Internal.swift`, `QuizRunSamples.swift`, `RunPools.swift`
and `Run/QuestionStream+Next.swift` (its own `wiring:` commit).

## What was kept or moved and why

Nothing in a deleted file was called by a `Tables/` file, so nothing had to move to a new home in the sources.
`Tip` keeps its id, sentence and Arabic example. `Confusion`, `TipMistake` (less `otherLetters`), `TipCell`,
`TipsByPronoun`, `MissedRowTip` and `Tip+Lookup.swift` are unchanged in code.

Tests kept, pointed at the new API:

| Kept as | From | Why |
|---|---|---|
| `TipLookupSweepTests.theSweepDrivesARealStream` | `TipSweepTests` | The sweep's own check that every builder asks. |
| `TipLookupSweepTests.everyWrongAnswersTipsAreTheSameAskedTwice` | `TipSweepTests.theTipsAreTheSameAskedTwice` | Every wrong and part-right answer on a real stream is graded wrong, and `Tip.forEachMissedRow(of:)` gives the same twice. It also runs every row's table on real misses, so a table asking the wrong test stops it. |
| `TipLookupSweepTests.noTipFollowsARightAnswer` | `TipSweepTests` | Every right answer on a real stream grades right and gets no tip. |
| `TipMistakeTests.spellsAnotherTenseTooReadsTheTenseRow` (two cases added) | `TipTriggerTests.readingsSpanTwoTenses…` | A one-key row on أُكْتِبَ's card, and a card with no Tense row, spell no other tense. |
| `TipMistakeTests.theTypedWordTests` (cases added) | `TipTriggerTests.sameLetters…`, `divergesAtLastLetter…` | Every mark off is the same letters; no divergence and one past the last letter are not a last-letter miss. |
| `TipMistakeTests.pickedWordsCompareTheirLetters` (cases added) | `TipTriggerTests.sameLettersOtherVowels…` | Nothing picked, the right word picked first, and marks alone are no near miss. |
| `TipMistakeTests.everyTashkeelMarkIsTakenOff` | `TipTriggerTests` | The tanwīns, shadda, sukūn and superscript alif are all marks. |
| `TipMistakeTests`: four exit tests (macOS only) | `TipTriggerTests` | A keys test on a typed word, a typed-word test on keys, letters of chips, and the Tense row of a choice question each stop. |
| `SplitDoerRunTests.aMissOnGenderCountsAsGenderAndShowsNoTip` | itself | Now reads `Tip.forEachMissedRow(of:)`. The card is فَتَحْتُ, masculine picked alone; أَنَا's Gender cell is none, so the test now says which word and why. |

Dropped from `TipSweepTests` without a successor: *every wrong answer gets a tip* (false by design), *every category
fires a tip* (old table), *the part-right sweeps reach the iʿrāb rows* (it checked the sweep reached the old
part-right tips; `IrabTipsTests.severalRightWithOneLeftOut…` covers the new one), and *either participle of مُشْتَقّ
gets no tip* (`DerivedKindQuestionTests.mushtaqqIsBothParticiples` grades both right; a right answer gets no tip is
the sweep's test).

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| The sweep is renamed `TipLookupSweepTests`, for the lookup it now sweeps. | `TipLookupSweepTests.swift` | Keep the name `TipSweepTests`. |
| No test of tip-id uniqueness across the new tables. The old one tested the old table's rows. | — | A test over every `*TipReport.tips` list plus `FromMeaningTips`; it would add a `Used by` to ten report files. |

## Tests run

| Command | Result |
|---|---|
| `swift build --package-path …/SarfQuiz` | Build complete. |
| `swift test --package-path …/SarfQuiz --filter Tip`, before | 226 tests in 34 suites, all pass. |
| the same, after | 155 tests in 28 suites, all pass. |
| `agent-app-test.sh … -only-testing:AwzanTests/QuizModelSheetTests` | The app built; 13 tests, all pass. |

The difference, 71: deleted `TipParityTests` 6, `TipTests` 23, `TipTriggerTests` 27, `TipSweepTests` 9,
`TipPrefixVowelTests` 3, `TipPastOpeningVowelTests` 6, `TipTwoTenseRowTests` 5 (79); added `TipLookupSweepTests` 3 and
five `TipMistakeTests` (8). `PastVoiceSignsTests` (2) is outside the filter. Over the whole package `swift test list`
goes from 1,040 tests to 967: the same 79 and those 2 deleted, 8 added.

After the change, `grep -rnE "TriggeredTip|TipTrigger|PastVoiceSigns|Tip\.all\b|Tip\.shown|Tip\.first\(answering|tips\.json" ios/`
finds nothing.

## Not checked

- Not the whole SarfQuiz, SarfCore or app suite; another agent runs those.
- `docs/max/MAP.md`'s Tips folders were regenerated by hand from the files' opening comments; the rest of the map,
  and its file total, wait for the rebuild at merge.
- `docs/ARCHITECTURE.md` and `docs/TECHNICAL_PLAN.md` say nothing about the trigger table, so they were not changed.
- `wasRight` and `pickedWrongly` on `TipMistake` have no direct test of their own, only through `DoerTipsTests` and
  the Gender, Person and Number tests.
