# why-readings · every reading of a word is right, whichever chart it was drawn from

*Branch `u/why-readings` · kind: Logic + one tip · merged at `<commit>` (filled in at merge)*

## What was built

| file (SarfQuiz) | what |
|---|---|
| `Pool/ChartCell.swift` | New, public: a cell as a place, its chart and its pronoun. `irabState` says the mood, or mabnī. |
| `Pool/ConjugationService+CellsSpelling.swift` | New, public, needs no pool: `cells(spelling: String, of: Root, in: VerbForm, charts: [ChartShape]) -> [ChartCell]`, in the order of the charts given, then pronoun order. |
| `Pool/WordPool+CellsSpelling.swift` | New, internal: the same for a drawn word, with the pool's charts. Stops if the pool does not hold the drawn cell. |
| `Rules/ParseAxisRule+Row.swift` | The Tense, Iʿrāb, Voice, doer, Gender, Person and Number rows all read that one list. Their own searches, `cellsOfAnotherTense` and the FUTURE FIX are gone. The Form row is as it was. |
| `Tips/Tables/IrabTips.swift`, `TipMistake.swift` | The new tip, and the test that finds its words: marfūʿ right beside manṣūb or majzūm, on a word ending in a bare yāʾ. |
| `Tips/Tables/IrabTips+NunAlNiswaAnsweredAsAState.swift` | Three empty cells filled with the nūn al-niswa tip. Only a quiz without rafʿ reaches them. |
| `Tips/Tables/DoerTips+WrittenTheSame.swift`, `GenderTips.swift` | The doer and Gender rows had no tip for هِيَ, أَنْتَ and أَنْتِ together. They show the new one. |
| `docs/tips/*.md` | Rewritten by their tests: doer, gender, irab, number, person. |

Checked and left alone: `ParseReadings.swift` (a doc example added) and `DoerSlotsMarkedRight.swift`. Both already give every
reading once the right chips are right. Over the 256,139 different present words of the imported lexicon, the sheet's
readings are now the same whichever cell was drawn, and the same for both ways of asking the doer.

## The counts

Every cell of the imported lexicon, its rows and readings dumped before and after, same seed:

| quiz | cells | changed | nāqiṣ wāwī | nāqiṣ yāʾī |
|---|---|---|---|---|
| present, both voices, three moods | 459,900 | **3,712** | 2,124 | 1,588 |
| every tense, both voices, three moods | 654,684 | **3,712** | 2,124 | 1,588 |
| present, rafʿ and naṣb | 306,600 | 2,239 | 1,255 | 984 |

Nothing else changed: no cross-voice collision at another pronoun turned up. No answer that was right before is wrong now,
and no row's option order moved. Of the 3,712, all change on Iʿrāb and Pronoun, 1,792 on Number, 1,154 on Gender, 766 on
Person, none on Tense or Voice. 2,180 are the تُحَلَّيْنَ kind and 1,532 the تُسَامِي kind.

## Every sentence worded

| where | words |
|---|---|
| Iʿrāb, Pronoun and Gender rows, تَرْمِي and تُسَامِي | Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn drops, so every one of them is right. · *تَرْمِي · لَنْ تَرْمِي* |

## Choices made

| choice | passed over | where |
|---|---|---|
| One tip for three rows, so it names the pronouns and the iʿrābs together | a tip per row | `Tip.irabMarfuAndDroppedNunAlike` |
| On Gender, a word drawn as هِيَ or أَنْتَ keeps its present tip (still true); only one drawn as أَنْتِ gets the new one | the new tip on all three | `GenderTips.bothInMudari` |
| A word asked about in a pool without its own chart stops the app, as a mistake in the code | quietly adding the drawn cell | `WordPool.cells(spelling:)` |
| The property test reads the Iʿrāb, Voice and doer rows and one cell per chart (48 s; every cell and row took 212 s) | all of it | `ParseRowsForEqualSpellingsTests` |

**Known difference from the web prototype:** the prototype keeps the old rule for nāqiṣ verbs. Its dump asks only sound verbs,
so no card of it differs. `ParseQuestionParityTests` says so in an `ACCEPTED TRADE-OFF` and fails if a plan with a nāqiṣ verb
is ever added to the dump.

## Needs the owner

- The new tip's wording.
- Nothing else. A seeded quiz that draws one of the 3,712 words has fewer wrong pronouns to shuffle, so what it draws after
  that card differs from before. Only tests use a seed.

## Tests run

- 371 tests in 49 suites passed (`Parse…`, `SplitDoer…`, all tip suites, grading, the imported-lexicon sweep, the pool and the
  stream), then the touched suites and `QuizRun…`, `DrillPreset…`, `WeakSpot…` again at the end.
- New: `ConjugationServiceCellsSpellingTests`, `ParseAxisRuleOtherMoodRowTests` (both kinds from each mood, pools short of a
  mood, the split doer rows, the readings), `ParseRowsForEqualSpellingsTests` (every verb of the bundled list). With the old
  rule put back, all but the first fail.

## Not checked

- The whole package suite, and the app: no app code changed.
