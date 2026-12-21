# nsf-sheet · Adding a topic

*Branch `u/nsf-sheet` · base `b254cf88`*

The sheet behind "Not covered yet" shows the next topic with Add, and a row that unfolds the rest.
No screen opens it yet. The gallery opens the real sheet on the app's own verbs.

## What was built

In `ios/Awzan/Features/Coverage/`:

| File | One line |
|---|---|
| `NotCoveredYetItem.swift` | One thing to add: a table, all sound verbs, a kind of verb or a form. Lists them in order, and covers one. |
| `NotCoveredYetModel.swift` | The list read from the coverage, and Add. Stops the app if there is no coverage. |
| `NotCoveredYetSheet.swift` | The sheet. The stub's initialiser works as before; an extra `isUnfolded`, false unless given, is for the gallery. |
| `NotCoveredYetCard.swift` | An item as a `TopicCard`. |
| `NotCoveredYetRestRow.swift` | The row that counts the rest and unfolds them. |
| `NotCoveredYetWording.swift` | Every word of the sheet that is not in the glossary. |
| `NotCoveredYetSheetBench.swift` | Seven gallery pages, each again in Night. |

Outside the folder: `CoverageExamples.swift` in SarfQuiz gains `words(for: VerbTypeGroup)`, with tests;
`DesignSystemGallery.swift` gains the registration line; `TopicCard.swift` a `Used by:` name.

**Where a kind's words come from.** `CoverageExamples.make`, at launch: the first three Form I verbs of the kind in
the lexicon's order, leaving out those marked common. Without that, "All sound verbs" would show كَتَبَ نَصَرَ ضَرَبَ,
the verbs a beginner already has. Today: sound قَتَلَ ظَهَرَ سَلِمَ, doubled مَدَّ رَدَّ ظَلَّ, assimilated وَجَبَ وَصَلَ وَجَدَ, hollow
قَالَ نَامَ خَافَ, defective دَعَا بَهَا سَمَا. Lafīf has no engine, so no words, and it is not playable.

## Every sentence worded

| Where | Words |
|---|---|
| Title | Not covered yet · tables / Not covered yet · verbs |
| Under it | Add one when you’ve been taught it. It joins your quizzes straight away. |
| Under it, nothing left | Nothing left to add. You’ve covered every table. |
| | Nothing left to add. You’ve covered every kind of verb and every form. |
| Buttons | Add · Done · See the whole list |
| First verbs card for a beginner | All sound verbs |
| The row | 5 more tables · 4 more kinds of verb and 8 forms · 7 more forms |
| Under the row | Tap to see them / Tap to hide them |
| Screen reader | Expanded · Collapsed · Shows or hides the rest · Added: The present |

## Choices made

| Chose | Passed over | Where |
|---|---|---|
| A Done button beside the title, as Practice's setup pop-up has | The mock-up's grab bar alone | `NotCoveredYetSheet.heading` |
| Title in `headline`, as that pop-up's | The mock-up's serif title | the same |
| The row stays above the cards once open, and folds them again | A row that disappears once tapped | `NotCoveredYetRestRow` |
| A down chevron, as the app's other folds; no ⋯ tile | The mock-up's › and tile | the same |
| Kinds and forms counted apart in the row | One number, "12 more" | `NotCoveredYetWording.more` |
| A form's card has its pattern and no words | Three verbs in that form | `NotCoveredYetCard` |
| The whole list opens once the sheet is down | Both at the same moment, when a second sheet could fail to open | `NotCoveredYetSheet`, `onDisappear` |

Add is the outlined button `TopicCard` draws, not the mock-up's gold.

## Needs the owner

- The order of the tables has not been checked against a syllabus: the past, the present, manṣūb and majzūm, the
  command, the past passive, the present passive, derived nouns.
- The order of the verbs: sound, Doubled, Assimilated, Hollow, Defective, then Forms II to VIII and X. Every kind
  comes before the first form, so a student taught Form II first opens the row to find it.
- قَتَلَ (to kill) is the first word on "All sound verbs". Keep it, or choose the three by hand?

## Tests run

- `swift test --filter CoverageExamplesTests`: 5 passed.
- `agent-app-test.sh` with `NotCoveredYetModelTests`, `NotCoveredYetWordingTests`, `NotCoveredYetSheetBenchTests`,
  `DesignSystemGalleryTests`: 21 passed.

## Screenshots

In `nsf-sheet-shots/`, named after their gallery pages. `-night` is the sheet forced to dark; the page behind it
stays light.

## Not checked

- Nothing was tapped in the running app. The model's Add is tested, but the card's fade, the sheet changing height
  after an Add or an unfold, and See the whole list opening after the sheet closes have not been seen.
- Two quick taps on Add may add two topics, since the next card takes the first one's place.
- VoiceOver was not run.
- At the largest text size only the top of the sheet was seen; the first card's Add is a scroll away.
