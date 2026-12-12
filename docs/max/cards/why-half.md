# why-half · A row with only right picks lists every right answer

*Branch `u/why-half` · base `c6835af6`*

When a student picks some of a row's right chips and nothing wrong, the card no longer says "You picked" against "It is".
It says the picks were right, how many were found, and lists every right answer with the word where it belongs.

## What was built

**SarfQuiz**

| file | one line |
|---|---|
| `Models/Answer+PartlyFoundRow.swift` | `partlyFoundRow(in:root:conjugation:)`: the right chips of such a row, each with its cell. Nil when a wrong chip was picked. |
| `Models/PartlyFoundRow.swift`, `RightChipReading.swift`, `RightChipPlace.swift` | The result: the card's word, each chip picked or not, and its cell with the pronoun, particle or English read beside it, or `noCell`. |
| `Models/Question+ChartsNamed.swift` | The charts a saved card's own rows name. |
| `Models/Answer+MissedRow.swift` | Finds a missed row and its judgement; now also used by `wrongPickWords`. |

**The app**

| file | one line |
|---|---|
| `DesignSystem/Components/WhyCardContents.swift` | The two kinds of card: `pickedAgainstRight` and `rightAnswers`. |
| `DesignSystem/Components/WhyCardRightAnswer.swift`, `WhyRightAnswers.swift` | One answer, and the list that draws them. |
| `DesignSystem/Components/WhyCard.swift` | Takes the contents, and draws the line under the title. |
| `Features/Quiz/WhyCardRightAnswer+RightChipReading.swift` | SarfQuiz's result as the list draws it. |
| `Features/Quiz/QuizCopy+WhyCard.swift`, `QuizModel+Why.swift`, `QuizModel+Types.swift`, `QuizWhySection.swift` | The words, and `RowExplanation.contents` in place of its heads, chips and words. |
| `DesignSystem/Gallery/WhyCardBench.swift`, `WhyCardBench+RightAnswers.swift` | Nine new pages. |

## Every sentence worded

| when | the words |
|---|---|
| Two right, one found | Both are right. You found one of the two. |
| Three right, one found | All three are right. You found one. |
| Three right, two found | All three are right. You found two. |
| Under an answer that was picked | you picked this |
| Under one that was left out | you missed this |
| The right column's head beside a wrong pick, two or three right | Both are right · All three are right |

No row has more than three right. Nothing found needs no sentence: Check stays off while a row is empty, and `grade()` stops
on one.

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| The drawn pronoun is used wherever it fits; otherwise the first in chart order. | Chart order alone, which would change pronoun between two chips that share one. | `Answer+PartlyFoundRow.swift` |
| A manṣūb or majzūm word always has its particle, on every row. On Voice too: لَنْ يُحَاجَّ "he will not dispute with" beside "he will not be disputed with". | The particle on Iʿrāb alone, with English that says "will not" over a bare word. | same |
| A pronoun's marfūʿ is read before its manṣūb, so هِيَ has no لَنْ unless she needs one. | The mood the word was drawn in. | same |
| A chip no cell spells shows the card's word alone. Only a saved question asked again can reach it, if the app has since changed how that verb is spelt. Cards saved before the readings fix marked too few chips right, never a false one, so they are fine. | Stopping the app, or guessing a cell. | `RightChipPlace.noCell` |
| "Both are right" heads the right column for a wrong pick against two right chips. It fits. | Leaving "It is" over two chips. | `QuizCopy.whyRightHead` |
| The chip's English name alone, as in the mock-up. | Its Arabic too, which on Pronoun would repeat the pronoun before the word. | `WhyCardRightAnswer+RightChipReading.swift` |
| The word is 28 points (`arabicTitle`); the mock-up's 30 is not in the type scale. | 40, as in the two columns, which leaves no room for a pronoun and a particle. | `WhyRightAnswers.swift` |

## Needs the owner

1. The sentences above are drafts.
2. **خِفْتَ has no English in the shipped word list** (خوف Form I has meanings but no English verb parts), so its two voices show the
   same bare خِفْتَ with nothing to tell them apart but their names and the tip. بِعْتَ has it: "you (m) sold", "you (m) were
   sold". Adding the English to خوف would fix that verb. I did not touch the word list.
3. On Gender, أَنَا and أَنْتُمَا are right for both, so both lines read the same: أَنَا نَصَرْتُ twice. On Pronoun, the two
   أَنْتُمَا lines differ only by their names, "you two (m)" and "you two (f)".

## Leaves for later

- A quiz with one mood asks no iʿrāb, so a saved past card doesn't say which mood its presents were in. أُكِبَّ in a quiz of the
  past and majzūm shows أَنَا لَنْ أُكِبَّ, which is true, though that quiz held only لَمْ.
- `product-spec/screens/02-quiz.md` (*Why?*) still describes the old card.

- The list is worked out again each time the quiz screen draws, about 0.7 ms a row on the Mac.

## For the units after this

`WhyCard` has one `close` button at the foot of its stack; a second one goes above it for either kind of card. A row with
nothing picked wrong now always has a Why? button, with or without a tip.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter 'AnswerPartlyFound\|AnswerWrongPick'` | 48 passed |
| `agent-app-test.sh` on `QuizModelWhyTests`, `QuizCopyWhyCardTests`, `WhyRightAnswersTests`, `WhySideBySideTests`, `WelcomeModelTests`, `QuizModelSplitDoerTests` | 29 passed |

**Scratch sweep** (not committed): 135,997 cards from `.importedLexicon` in nine kinds of quiz, the doer asked both ways, with
and without the Voice row. Every way of leaving right chips out, 226,690 of them, 513,296 entries: each had a cell, the cell
spelt the card's word and agreed with its chip, and the particle fitted its mood. No row had more than three right.

## Screenshots (`why-half-shots/`)

`found`, `found-three`, `found-voice`, `both-right`; `found-night`, `found-voice-night`; `found-largest`,
`found-three-largest`, `found-voice-largest`. `list-whole-largest` and `list-long-words` are the list drawn alone, since the
gallery cuts a tall card off: at the largest text every entry is whole, and long words go under their names.

## Not checked

- The card opened by a tap in a running quiz.
- VoiceOver by ear. Each answer is one element: its name, whether it was picked, its word, its English.
