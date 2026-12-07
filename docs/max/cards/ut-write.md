# ut-write · Write the word: a label over the facts, the facts as a labelled list, a hint with an example

*Branch `u/ut-write` · base `aa524b14` · kind: Wording + Component + Screen*

## What was built

**The hint's words (SarfQuiz)**

| file | one line |
|---|---|
| `Glossary/QuizTerms.swift` | `Question.hint` for a write-the-word question is now "Put a ḥaraka on every letter:"; new `Question.hintExample`, one branch per question category, gives the example pair on a write-the-word question and nil on every other. |
| `Glossary/VowellingExample.swift` | The pair as data: `darasa` (دَرَسَ / درس) and `dhahaba` (ذَهَبَ / ذهب). A question on the root درس gets `dhahaba`. |
| `Tests/.../QuestionHintExampleTests.swift`, `QuizTermsTests.swift` | Which pair a root gets, that the pair's letters are never the question's root (every root in the lexicon), that no question you tap has one, the new hint. |

**The card**

| file | one line |
|---|---|
| `DesignSystem/Components/PromptFact.swift` | One row's words: its name, its English value, its optional Arabic value. |
| `DesignSystem/Components/PromptFactList.swift` | The list: a hairline above and between rows, the name on the left in muted label text, the value on the right. At large text sizes a row that doesn't fit stacks its value under its name. |
| `DesignSystem/Components/PromptCard.swift` | `PromptCardContent.spec` now holds `factsLabel` and `facts` in place of pills; the card draws the label (only at full size) and the list. `PromptCardSize.factRowMinHeight`: 40 full, 32 compact. |
| `Features/Quiz/QuizSpecPrompt.swift` | `facts(form:shape:slot:)` replaces `pills`: the same facts in the same order and with the same glossary values, written out one entry each, named by `ParseAxis.label` and "Doer". The Form value is the numeral alone (I). |
| `Features/Quiz/QuizWording.swift` | `specFactsLabel`, `specDoerLabel`, and the new `typedFieldPlaceholder`. |
| `DesignSystem/Gallery/QuizComponentsBench.swift` | The spec page shows a present card at both sizes and a past card. |

**The hint and the field**

| file | one line |
|---|---|
| `Features/Quiz/QuizAskHintSection.swift` | Takes the hint and an optional example. With one, it draws the sentence then the vowelled word with a tick and the bare word with a cross, as one line of text that wraps as a sentence. VoiceOver reads "… دَرَسَ, correct. درس, wrong." |
| `Features/Quiz/QuizModel+Types.swift`, `QuizModel.swift`, `QuizScreen.swift` | `QuizModel.Ask` carries `hintExample`; the screen hands it to the hint. |
| `Features/Quiz/QuizScreen.swift`, `QuizTypedAnswer.swift` | When the keyboard has risen, the screen scrolls the answer field's whole box above Check, and the field keeps 4pt under it for its focus ring. Before, iOS scrolled only the text inside the field into view and left the box's bottom under Check. |

**Wiring** (`982871dd wiring: ut-write`): `Features/History/HistoryQuestionModel.swift` builds its `Ask` with the new field; the glossary's `Used by` lines in `Terms.swift` and `QuizTerms.swift` name the card's facts in place of the pills.

### Where each drawing of these facts ended up

| where | now |
|---|---|
| Quiz screen, Write the word, while asked | the label and the list (full card) |
| Quiz screen, Write the word, once checked | the list without the label, rows 32pt high (compact card) |
| History's question screen (`HistoryQuestionContent`) | the label and the list: it draws the same `QuizPromptSection` at full size. Its hint is not drawn there, so no example pair. |
| Pick the derivative (`QuizDerivedRequestPrompt`) | pills, unchanged: a tapped question, and only form and noun |
| The answer sheet's facts, Results' misses | unchanged: they never drew the spec pills |

## Every sentence worded

| where it shows | the words |
|---|---|
| The card, between the gloss and the list | Write the word that is all of these |
| The list's row names | Form · Tense · Voice · Iʿrāb (the glossary's parse row names) · Doer (new) |
| The hint under the card | Put a ḥaraka on every letter: دَرَسَ ✓   درس ✗ |
| The hint, on a question about د ر س | Put a ḥaraka on every letter: ذَهَبَ ✓   ذهب ✗ |
| VoiceOver, the hint | Put a ḥaraka on every letter: دَرَسَ, correct. درس, wrong. |
| The empty answer field | Type it with its ḥarakāt |

The heading stays "Write this verb".

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| The Form row's value is the numeral alone, "I", the parse card's form chip English (`VerbForm.term.english`), so the row doesn't read "Form  Form I". | `VerbForm.name` ("Form I"), as the pill had it. | `QuizSpecPrompt.facts`, CHOICE |
| The doer row is named "Doer" in `QuizCopy`, not added to the glossary: the parse card's row name stays "Who the doer can be". | A `ParseAxis.shortLabel`. | `QuizWording.swift`, CHOICE |
| The label goes once the question is checked, as the hint does; the compact card's rows are 32pt, not 40, so the pinned card leaves the answer and the sheet room. | Keeping the label and 40pt rows after Check. | `PromptCard.swift`, `PromptCardSize.factRowMinHeight`, CHOICE |
| The label is a `SectionLabel` at the list's leading edge (a header for VoiceOver). | Centred, as the gloss is. | `PromptCard.swift` |
| Values in `headline` (17/24 semibold), names in `label` (13/18 semibold), Arabic in `arabicLabel` (19/30). The design's 15/20 semibold, 13/18 medium and 20/28 have no style. | New type styles. | `PromptFactList.swift`, CHOICE |
| The bare example word is faint ink and not struck through. The mock-up draws a line through it; the cross already says it's wrong, and a drawn line sits above Arabic letters. | A strike line. | `QuizAskHintSection.swift`, CHOICE |
| The tick and cross are `VerdictMark.tick` / `.cross`, as the answer chips mark right and wrong. In Midād `wrong` is a dark grey, not the red sign ink. | `Midad.sign` for the cross. | `QuizAskHintSection.swift` |
| The example pair lives in the SarfQuiz glossary next to the hint, chosen per question category with every case written out, so it's tested without drawing. | Choosing it in the app's wording, or switching on the answer mode (typed). | `Question.hintExample` |
| The keyboard fix scrolls to the answers on `keyboardDidShowNotification`. Only a typed answer raises a keyboard on this screen. | Leaving the field's bottom under Check. | `QuizScreen.swift` |

## Needs the owner

1. **With the keyboard up the card and the field don't fit together, even on the large phone.** Measured on the iPhone 17 Pro: the room between the bar and Quit/Check is 365pt, and a present word's card is 411pt high. The screen scrolls so that the hint and the field show, plus the card's last rows; the root and the first rows scroll off. On the smallest phone (iPhone SE, 667pt, keyboard about 260pt) the room works out to about 275pt: the field (71pt with its ring) and the hint fit, plus about two rows of the list. To read the top the student scrolls up, and a downward drag can lower the keyboard.
   - (a) Leave it as it is: the student scrolls. Example: on the SE, Doer and Iʿrāb show over the hint; Form and Tense need a scroll.
   - (b) While the keyboard is up, use the compact card (32pt rows, no label, smaller tiles), which saves about 80pt.
   - (c) Put the facts in one line over the field while typing (Form I · present · maʿrūf · marfūʿ · he).
   I recommend (a) for now and (b) if testers miss rows.
2. **The bare word**: no strike line (see Choices). Should it be struck through, as the mock-up draws it?
3. **The cross's colour**: Midād's `wrong` is a dark grey. The answer chips use it, so I used it too. ut-sheet used the red sign ink for a wrong pick's letters. Which should the hint use?
4. **The placeholder** "Type it with its ḥarakāt" is drawn in the field's own Arabic face at 28pt, so its Latin letters look big and bookish (see the shots). The field is the design system's `TypedAnswerField`, which this unit doesn't touch. A smaller sans placeholder would be a change there.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter "QuestionHintExampleTests\|QuizTermsTests"` | 25 tests in 2 suites passed |
| `swift build --package-path ios/Packages/SarfQuiz` | builds |
| `agent-app-test.sh … -only-testing:` QuizSpecPromptTests, QuizPromptSectionTests, PromptCardTests, PromptFactListTests, QuizAskHintSectionTests, QuizCopyTests, QuizModelTests, HistoryQuestionModelTests, QuizComponentsBenchTests, DesignSystemGalleryTests | 75 tests in 10 suites passed |
| `agent-app-test.sh … -only-testing:` QuizAskHintSectionTests, QuizModelTests, HistorySmokeTests (after the two screen fixes) | 11 tests in 3 suites passed |

## Screenshots

In `docs/max/cards/ut-write-shots/`, the real app on the agents' simulator (iPhone 17 Pro).

| what | Paper | Night |
|---|---|---|
| A present question (five rows) | `present-light.png` (غفر X, marfūʿ, they) | `present-dars-root-dark.png` (درس I: the hint shows ذَهَبَ / ذهب) |
| A past question (no Iʿrāb row) | `past-light.png` (جلس I, you two) | `past-dark.png` (كتب X, we) |
| The keyboard up, the whole field above Check | `keyboard-light.png` | `keyboard-dark.png` |
| The largest accessibility text size (rows stacked, the hint wrapped with its cross) | `largest-light.png` | `largest-dark.png` |

## Not checked

- **The smallest phone itself.** Only the agents' iPhone 17 Pro was used; the SE numbers above are worked out from the 17 Pro's measurements and the SE's height.
- **The Arabic keyboard.** The simulator has only the English keyboard. The shots show it; the Arabic one is about the same height.
- **The top of the card at the largest text** was not shot: the screen opens scrolled to the field. A test holds that rows stack there (`PromptFactListTests`).
- **The cross at the largest size** is held by the screenshot, not a test: Midād's grey `wrong` is too close to the ink's edge pixels for a colour test to catch a missing cross.
- **VoiceOver** on the list and the hint was not listened to.
- **Gallery pages** were not shot; the gallery's Night ignores the simulator's appearance (ut-sheet's note).
- **A whole-app test run** was not done, as the brief asks.
- **QuizScreen.swift is at 399 lines** and `QuizComponentsBench.swift` at 398: the next change to either needs a split.
- **I disturbed the shared simulator once.** For about a minute (11:43 to 11:44) I drove it without holding the lock: my monitor fired on a leftover ready file. I relaunched the installed app twice (another worktree's build) and made one swipe. Another agent's screenshot or test from that minute may be off.
