# ut4-doer · how a parse card asks the doer

*Branch `u/ut4-doer` · kind: Logic + Setting + two small screen fixes · merged at `<commit>` (I fill this in at merge)*

## What was built

1. **`DoerQuestionChoice`** (SarfQuiz `Models/`): `decidedBySetup`, `pronoun`, `genderPersonNumber`. The last two keep the raw
   values `DoerQuestionStyle` wrote, so saved settings still read. `resolved(for: pool)` turns a choice into a
   `DoerQuestionStyle`. `fewestRowsForTheFullPronoun = 3` is the one constant. Auto counts the live rows of the pronoun
   card, the pronoun row included: three or more is `.pronoun`, fewer is `.genderPersonNumber`. A quiz type that is not a
   parse card has no doer row, said in its own switch case. `DoerQuestionStyle` stays the resolved two-case value.
2. **Counts.** `SetupCounter.count/recount` take the choice and resolve it from the pool they walked. `CountedSetup` keeps
   the choice (`doerQuestionChoice`) and the resolved `doerQuestionStyle`. `PracticeModel` holds `doerQuestionChoice`, and
   `isCurrent` compares the choice, so a count made for Auto is not current once the student picks Pronoun.
3. **The one reader.** `AppModel+Quiz.swift`: `doerQuestionChoice(settings:)` reads the setting;
   `doerQuestionStyle(settings:drilling:pool:)` decides a session's style. A Gender, Person or Number spot forces the
   split, a Pronoun spot forces the pronoun, every other spot and Home's drills follow the choice resolved from the pool.
   Debug seeding still passes fixed styles. `JudgementCategoryInForm.drill` is untouched.
4. **The setting.** Same id `doerQuestionStyle`, now `Setting<DoerQuestionChoice>`, initial Auto, three options, a note.
5. **Two Practice leftovers.** The ? pop-up no longer adds the bottom inset to its detent (the `.height` detent already
   leaves it out; the room under the rows is down by about 34pt). `SetupAsksBlock` puts "ASKED" and "NOT ASKED" on their own
   line above the chips at accessibility text sizes. The FUTURE FIX for it is removed.

## Every sentence worded

| where | words |
|---|---|
| More, row label (kept) | Ask the doer by |
| More, options | Auto · Pronoun · Split |
| More, the row's note | Auto asks the full pronoun when a card asks three or more things, and gender, person and number when it asks fewer. |

## Choices made

| choice | what I did | where |
|---|---|---|
| third option label | "Split" instead of "Gender, person, number": at normal text size the long label wrapped to three lines in the control | `DoerQuestionChoice` in `SettingValues` |
| non-parse card | resolves to `.pronoun` with a comment: the style plays no part | `DoerQuestionChoice.resolved` |
| a fixed choice | ignores the pool, same as before | `DoerQuestionChoice.resolved` |
| Practice's Start | plays `counted.pool`; `AppModel` resolves the same choice from the same pool, and a stale count is recounted first | `PracticeModel.currentCount`, `AppModel+Quiz` |
| debug seed | maps its fixed style to the same-named choice for the count only | `MoreDebugSeedHistory` |

## Needs the owner

- A student who had picked "Pronoun" explicitly was never saved (it was the old initial, and an initial is not stored),
  so they now read Auto. They get the pronoun for three or more rows, as before. A student who saved the split keeps it.
- "Split" is a draft; so is the note. At the largest text size the existing segmented control already breaks "System" and
  "Paper" into pieces (see `more-largest-text.png`); I did not touch the control.
- At the largest text size the not-asked pills in the pop-up touch their rounded edge on two lines; not changed.

## Tests run

- SarfQuiz: `swift test --filter "SetupCounterDoerStyleTests|CountedSetupTests|NotAskedKindTests|SetupCounterCountTests|SetupCounterSmokeTests"`:
  45 tests in 5 suites passed. New: Auto on 3, 2 and 4 rows, fixed choices, non-parse card, the constant 3, the saved raw
  values, count and run agreeing.
- App: 12 suites, 137 tests, 0 failures (`PracticeModelDoerStyleTests`, `AppModelPracticeTests`,
  `AppModelWeakSpotDrillTests`, `DoerQuestionStyleSettingTests`, `SettingsTests`, `MoreModelTests`, `MoreWordingTests`,
  `PracticeSetupAsksSheetTests`, `SetupAsksBlockTests`, `PracticeStartRowSectionTests`, `PracticeModelRecountTests`,
  `FullTableSettingsTests`). New: `isCurrent` after the setting changes, Auto resolved per count, weak-spot overrides under
  every choice, a quiz opened from a pool, saved raw values kept, a count and a run agreeing.
- Screenshots in `ut4-doer-shots/`: `more.png`, `more-largest-text.png`, `popup-three-asked.png`, `popup-two-asked.png`
  (māḍī unticked: Form, Gender, Person, Number), `popup-largest-text.png`. Paper only.

## Not checked

- Not the whole app or package suites. Not dark mode for these shots. Not VoiceOver.
- Home's drills: covered by the shared `openQuiz` test, not driven by hand.
