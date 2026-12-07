# ut-sheet · Why? on a missed parse row, and the short sheet's line that opens it

*Branch `u/ut-sheet` · base `62def46f` · kind: Logic, new shape + Component + Screen*

## What was built

**The word a pick would have made (SarfQuiz)**

| file | one line |
|---|---|
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/PickedWordPair.swift` | The picked word beside the card's word, and the letters where they differ (longest common run of letters, ḥarakāt kept on each letter). Nil when both are spelt the same. |
| `ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/Answer+PickedWordPair.swift` | `Answer.pickedWordPair(in:root:conjugation:)`: one plain branch per row type that moves the card's cell by the one wrong pick, then asks the real `ConjugationService` for that cell. |
| `ios/Packages/SarfQuiz/Tests/SarfQuizTests/AnswerPickedWordPairTests.swift`, `PickedWordPairTests.swift` | The rule on real words, and the differing-letters rule. |

**The setting**

| file | one line |
|---|---|
| `Services/Settings/Setting.swift`, `Settings.swift`, `SettingsTable.swift` | `whyButtons`, a student Study setting, on by default, stored as `whyButtons`. |
| `Features/More/MoreWording.swift`, `MoreSettingRow.swift` | A setting row may carry a line under its name; only Why? buttons has one. |

**The Why? button and card**

| file | one line |
|---|---|
| `DesignSystem/Components/AxisGroupWhyButton.swift` | The small capsule button beside a missed row's ✕. |
| `DesignSystem/Components/AxisGroup.swift` | Takes an optional `why:` button, drawn in the row's head. Off, the row is as before. |
| `DesignSystem/Components/WhyCard.swift`, `WhyCardWordPair.swift` | The centred card over a scrim: row name, You picked / It is columns with chips and words, differing letters coloured in one `Text`, the tip, Got it. Scrim tap and Got it close it. |
| `DesignSystem/Gallery/WhyCardBench.swift` | Pages `why-rows`, `why-card`, `why-card-no-words`, `why-card-largest`. |
| `Features/Quiz/QuizModel+Why.swift`, `QuizModel+Types.swift` | `rowExplanations(lexicon:conjugation:)`: a `RowExplanation` per missed row with a tip or a word pair; a row with neither gets no button. |
| `Features/Quiz/QuizWhySection.swift`, `QuizParseAnswers.swift`, `QuizScreen.swift`, `QuizCoverScreen.swift` | The screen draws the buttons and the open card; empty when the setting is off. |

**The short sheet's line**

| file | one line |
|---|---|
| `DesignSystem/Components/AnswerSheet.swift`, `AnswerSheet+OpenLine.swift`, `AnswerSheetHead.swift` | After any miss, a short sheet that has more to show draws "Drag up to see what went wrong" with an up chevron in the note's place; a tap opens the sheet as the handle does. The tall sheet keeps the note. |
| `DesignSystem/Components/AnswerSheet+EveryBlock.swift` | The every-block rule moved out of `AnswerSheet.swift` unchanged (a refactor commit), to keep it under 400 lines. |
| `Features/Quiz/QuizModel+Sheet.swift`, `QuizAnswerSheetSection.swift`, `DesignSystem/Gallery/QuizComponentsBench.swift` | The line is set on every wrong answer, nil on a right one. |

**Wiring** (`98563cc8 wiring: ut-sheet`): `App/RootView.swift` hands `settings[.whyButtons]` to the quiz; `DesignSystem/DesignSystemGallery.swift` lists `WhyCardBench.benches`.

## Every sentence worded

| where it shows | the words |
|---|---|
| The button on a missed parse row | Why? |
| The card's left column head | You picked |
| The card's right column head | It is |
| The card's close button | Got it |
| A short sheet after a wrong answer, in the note's place | Drag up to see what went wrong |
| More → Study, the setting's name | Why? buttons |
| More → Study, the line under the name | On a missed row, a button that explains the mistake. |

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| Differing letters: every letter (with its ḥarakāt) outside the longest common run of letters. يَكْتُبُ / يُكْتَبُ → letters 1 and 3 on both sides. A letter added in front (أَكْتُبُ / يَكْتُبُ) is marked alone. | Comparing letter by letter in place, which marks everything after an added letter. | `PickedWordPair.swift`, CHOICE comment |
| Picked word's letters in `Midad.sign` (the red grammar ink), the card's in `Midad.correct`. The brief said "wrong colour", but `Midad.wrong` is a neutral ink in Midād, so red reads better and matches the mock-up. | `Midad.wrong`. | `WhyCard.swift`, CHOICE comment |
| The Why? button's text and border in `selectLine`, as the mock-up draws it. | The sign ink, or plain ink. | `AxisGroupWhyButton.swift` |
| Column heads in sentence case with the `.label` style. | Spaced capitals. | `WhyCard.swift`, CHOICE comment |
| "Exactly one wrong chip": the picks that are not right chips must be exactly one. A right chip picked beside it is allowed (it changes nothing in the cell); a right chip left out with no wrong pick gives no word. | Counting every pick. | `Answer+PickedWordPair.swift` |
| You picked lists every chip the student picked on that row, right ones too; It is lists the row's right chips. | Only the wrong pick. | `QuizModel+Why.swift` |
| The open line swaps with the note at rest: short shows the line, tall the note. The short head is measured with the line, so the closed height fits it. | Showing both. | `AnswerSheet.swift`, `AnswerSheet+OpenLine.swift` |
| `AnswerSheet(openLine:)` defaults to nil and `QuizParseAnswers` keeps `whyRows` empty by default, so History's card and every other caller draw as before with no change. | Making callers outside my area pass them. | `AnswerSheet.swift`, `QuizParseAnswers.swift`, CHOICE comments |
| The services are handed to `rowExplanations` by the screen, as the Full table peek's are. | Storing them on the model. | `QuizModel+Why.swift`, CHOICE comment |
| Its own gallery bench, as the quiz bench file is full. | Adding pages to `QuizComponentsBench`. | `WhyCardBench.swift`, CHOICE comment |

## Needs the owner

1. **Present picked for a past or command word** (e.g. نَصَرَتْ, muḍāriʿ picked): which mood? I give no word, only the tip. `FUTURE FIX, which present:` in `Answer+PickedWordPair.swift`. Marfūʿ is the likely answer.
2. **Command picked for a word not in the 2nd person** (يَكْتُبُ, amr picked): there is no command for him, so no word. Fine as is?
3. **Mood picked on a past or command word, and mabnī picked on a present**: no word (no cell exists). Only the tip shows.
4. **Gender, person or number picked where more than one cell fits** (e.g. dual picked for a 1st person word): no word. Only an exact single cell gets a word.
5. The brief said "the wrong colour" for the picked word's letters; I used the red sign ink, since Midād's wrong is grey. Confirm.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter "AnswerPickedWordPairTests\|PickedWordPairTests"` | 25 passed |
| `agent-app-test.sh … -only-testing:` AnswerSheetTests, AnswerSheetHeadTests, QuizModelSheetTests, QuizModelWhyTests, SettingsTests, MoreModelTests, MoreWordingTests, QuizCopyTests | 114 tests in 8 suites; one failed (my own new measurement test read the Full table's ink), fixed |
| `agent-app-test.sh … -only-testing:` AnswerSheetHeadTests, DesignSystemGalleryTests | 11 passed |

## The tall sheet and its last tip

Checked on the real app, not changed. With every row missed and the sheet opened, the details scroll until the last
tip sits fully above Quit and Continue, with the scroll indicator at its foot: يُظَهِّرُ in Paper
(`quiz-tall-last-tip-light.png`) and حَكَّمْنَ in Night (`quiz-tall-last-tip-dark.png`). The scroll view stands above
the bar in the sheet's stack, so nothing is drawn under it.

## Screenshots

In `docs/max/cards/ut-sheet-shots/`. The `quiz-*` and `more-*` shots are the real app on the agents' simulator; the
`why-*` and `quiz-sheet-*` shots are gallery pages.

| what | Paper | Night |
|---|---|---|
| Checked card with Why? buttons, and the short sheet's new line | `quiz-checked-light.png` (يُظَهِّرُ, three rows missed) | `quiz-checked-dark.png` (حَكَّمْنَ) |
| Card with a word pair | `quiz-why-form-light.png` (Form I picked: يَظْهَرُ beside يُظَهِّرُ), `quiz-why-doer-light.png` (تُظَهِّرَانِ), `why-card-light.png` (يَكْتُبُ beside يُكْتَبُ) | `quiz-why-doer-dark.png` (حَكَّمْتَ beside حَكَّمْنَ) |
| Card without words | `why-card-no-words-light.png` (mabnī picked) | `quiz-why-no-words-dark.png` (present picked for a past word) |
| Short sheet's new line | `quiz-sheet-light.png` (gallery, short above tall) | `quiz-checked-dark.png` |
| The line opens the sheet; the note is back | `quiz-tall-opened-light.png` | — |
| Tall sheet scrolled to the last tip | `quiz-tall-last-tip-light.png` | `quiz-tall-last-tip-dark.png` |
| The setting in More → Study | `more-light.png` | `more-dark.png` |
| Card at the largest accessibility size | `why-card-largest-light.png`, `why-card-largest-scrolled-light.png` (the card scrolls inside itself) | — |
| Missed rows with their buttons (gallery) | `why-rows-light.png` | — |

يُكْتَبُ and يَكْتُبُ stay joined with their two letters coloured, at the normal size and at the largest.

## Not checked

- **Gallery pages in Night.** The agents' simulator ignores `simctl ui appearance dark` (its own home screen stays
  light), so `agent-gallery-shot.sh … dark` draws Paper. I deleted those files. The Night shots above come from the
  real app with Night picked in More, which covers the card, the buttons and the sheet. The largest-size card is only
  seen in Paper.
- **A fresh install shows Paper picked in More** although the appearance setting's initial is System. Not mine to look
  into; it may be the same simulator quirk. *Checked on 2026-12-07: not the app. A shot had written the appearance with
  `defaults write` into the simulator's shared preferences, which an uninstall does not clear. With that removed a
  fresh install shows System.*
- **VoiceOver** on the card (it is marked modal with an escape action) was not tried by ear.
- **Reduce Motion** (the card then appears without the fade) was not tried on screen.
- **The setting turned off** was not looked at on screen; the tests show the model gives no rows then, and the screen
  draws the card exactly as before when `whyRows` is empty.
- **The open line at the largest text** is held by a test (`AnswerSheetHeadTests`), not by a screenshot.
- A whole-app test run was not done, as the brief asks.
- The Form row's pair marks three letters on each side (يَظْهَرُ / يُظَهِّرُ share only the last), which is the rule
  working, but it reads heavier than the one-vowel cases.
