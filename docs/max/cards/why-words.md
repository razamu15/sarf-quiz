# why-words · The explanation card always shows a word, or says why it can't

*Branch `u/why-words` · base `b2ce7775`*

A missed parse row with one wrong chip now always has something in the picked box: the word it makes, a made-up word
marked as one, or one line saying why there is none. The right box always shows the card's own word.

## What was built

**SarfCore**

| file | one line |
|---|---|
| `Conjugation/ConjugationService+AsIfInForm.swift` | `conjugate(_:asIfInForm:shape:slot:)`, the verb beside `derivedNoun(_:asIfInForm:type:)`. Nil for a Form I the root isn't listed in. |
| `Tests/…/VerbAsIfInFormTests.swift` | Its rule on real roots. |

**SarfQuiz**

| file | one line |
|---|---|
| `Models/PickedWord.swift` | The result: `word(pair, after: particle)`, `asIfInUnlistedForm(pair, form)`, `noWord(reason)`. |
| `Models/NoPickedWordReason.swift` | The 14 reasons, each a named case. |
| `Models/WrongPickWords.swift` | The picked word, the card's word, and the particle before the card's word. |
| `Models/PickedWord+Picking.swift` | Finds the cell a chip names, or the reason there is none (was `PickedWordPair+Picking.swift`). Closes `FUTURE FIX, which present`. |
| `Models/Answer+WrongPickWords.swift` | `Answer.wrongPickWords(in:root:conjugation:)` (was `pickedWordPair(in:…)`). |
| `Glossary/IntroductionExample.swift` | Still gives the bare pair for the welcome screen. |

**The app**

| file | one line |
|---|---|
| `DesignSystem/Components/WhyCardWord.swift`, `WhyCardPickedWord.swift`, `WhyCardWords.swift` | What the two columns hold (replace `WhyCardWordPair`). |
| `DesignSystem/Components/WhySideBySide.swift` | Draws the dashed box, the reason line and the particle. |
| `DesignSystem/Components/TipLineText.swift` | A tip's example moves to its own line whole when it doesn't fit beside the rule. One longer than a line still breaks between its entries. Every screen that draws a tip gets this. |
| `Features/Quiz/QuizCopy+WhyCard.swift` | The card's words, moved out of `QuizWording.swift`, with the new ones. |
| `Features/Quiz/WhyCardWords+WrongPickWords.swift` | SarfQuiz's result as the columns draw it. |
| `Features/Quiz/QuizModel+Why.swift`, `QuizModel+Types.swift`, `QuizWhySection.swift` | `RowExplanation` gains `pickedHead`. A row has a button when it has a tip, a word or a reason. |
| `DesignSystem/Gallery/WhyCardBench.swift` | A page for each state, at the largest text and at Night. |

## Every sentence worded

| when | the words |
|---|---|
| Head over a made-up word | It would be |
| Under a made-up word; and alone for Form I, or a form the engine can't make | not a form we list for this verb |
| An unlisted form that would be spelt like the card (Form IV for يُنْصَرُ) | Form IV would look the same, but it’s not a form we list for this verb |
| Command picked, and the pronoun isn't "you" | there is no command for هُنَّ |
| Command picked for a majhūl word, or majhūl picked for a command | a command has no majhūl |
| Majhūl of a verb with no object in that form (Form and Voice rows) | it takes no object in Form V, so it has no majhūl |
| Marfūʿ, manṣūb or majzūm picked for a past | a past has no iʿrāb |
| The same for a command | a command has no iʿrāb |
| The same for a هُنَّ or أَنْتُنَّ present | for هُنَّ the word is the same in all three |
| Mabnī picked for a present whose ending changes | a present is mabnī only for هُنَّ and أَنْتُنَّ |
| A person that fits two pronouns | that could be هُوَ or هِيَ |
| 1st person picked for a dual, or dual for a 1st person | there is no 1st person dual |
| 1st or 3rd person picked for a command | a command is only for “you” |
| The pick's word is spelt like the card's | it looks the same as the word on the card |
| A listed form the engine can't write (Form VIII of زهر) | we can’t write this word yet |

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| A word right for two states (يَكْتُبُوا, manṣūb and majzūm) is shown bare in the right box. | The particle of the chart the word was drawn from. It would say the word is only one of the two. | `Answer+WrongPickWords.swift` |
| The particle is in the word's own ink. | The red it has in *Match the meaning*. Here red marks the letters that differ. | `WhySideBySide.swift` |
| A word with a particle shrinks to fit, so the columns stay side by side wherever the bare words would. | Letting the particle push the columns into a stack. Long words (يَسْتَنْصِرُونَ) still stack, as before. | `WhySideBySide.swift` |
| No unlisted Form I at all, not even a majhūl, which needs no bāb. | Making the majhūl alone. | `ConjugationService+AsIfInForm.swift` |
| Command picked for a majhūl هُنَّ word gives the pronoun reason first. | The majhūl reason. Both are true. | `PickedWord+Picking.swift` |

## Needs the owner

1. The sentences above are drafts.
2. The bare right word when two states are right (first choice above).

## Leaves for later

- `FUTURE FIX, a label at the largest text` (`WhySideBySide.swift`): at the largest sizes a chip's label breaks inside a
  word ("manṣū" / "b"). It did before this unit, and the welcome screen has it too, so it was left alone.
- A word with readings in two tenses is explained by the tense it was drawn from. أُكْتِبَ drawn as a past, with marfūʿ
  picked, says "a past has no iʿrāb" beside a right answer of manṣūb and mabnī.
- `product-spec/screens/02-quiz.md` (*Why?*, "When there is a word" and "When there is a button") and Q-22 in
  `OPEN_QUESTIONS.md` describe the old card. Not edited here, since the next units change the same section.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfCore --filter 'VerbAsIf\|DerivedNounAsIf'` | 14 passed |
| `swift test --package-path ios/Packages/SarfQuiz --filter 'AnswerWrongPick\|IntroductionEx\|PickedWordPairT\|MeaningService'` | 57 passed |
| `agent-app-test.sh` on the card, welcome, tip line, answer sheet, guide, gallery and miss card suites | 160 passed |

**Scratch sweep** (not committed): 6,000 draws from `.importedLexicon`, every tense, voice, mood and form but IX, the
doer asked both ways, four pools. Every single wrong chip gave a word or a named reason, over 130,000 of them. All the
reasons came up but "it looks the same as the word on the card", which has a unit test only.

**The welcome screen**: its three steps drawn before and after this unit at five text sizes and two widths. All ten
pictures are the same byte for byte.

## Screenshots (`why-words-shots/`)

`two-words`, `particles`, `long-word`, `made-up`, `no-word`, `labels-alone`; `particles-night`, `made-up-night`,
`no-word-night`; `particles-largest`, `long-word-largest`, `made-up-largest`, `no-word-largest`. The gallery draws in
Paper whatever the simulator's appearance, so Night has pages of its own.

## Not checked

- The card opened by a tap in a running quiz. The model's cards and the drawn card are each checked on their own.
- The lower half of each card at the largest text, which is below the edge of the screenshot.
- VoiceOver.
