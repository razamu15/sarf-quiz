# nsf-home · Quick practice on what is covered

*Branch `u/nsf-home` · base `b254cf88`*

Home's Quick practice card now follows what the student has covered. A student who was never asked sees today's card,
unchanged.

## What was built

In `ios/Awzan/Features/Home/`:

| File | One line |
|---|---|
| `HomeQuickPracticeCard.swift` | Which card Home shows: three drills, three drills covering everything, one table, several tables, or no table to ask. Decided once, from the coverage. |
| `HomeQuickQuiz.swift` | What Start starts: a drill, or the mix of what is covered. |
| `HomeModel.swift`, `HomeModel+Types.swift` | One way to find words, start and give a reason, now shared by the drills and the mix. It finds words only for what the card can start. |
| `HomeCoveredPracticeSection.swift` | The card for one or several tables, and the topic its Add opens. |
| `HomeWording+Covered.swift` | Every new sentence. |
| `HomeQuickPracticeSection.swift`, `HomeScreen.swift`, `AppModel+Home.swift` | The "Covering everything" line, the switch between cards, the sheet, and the coverage handed in. |

In `ios/Awzan/DesignSystem/`:

| File | One line |
|---|---|
| `Components/TopicsStartCard.swift` | DrillCard's shape with pills, example words and a note in place of the switch. |
| `Components/CardFootLink.swift`, `CardFootLinkPart.swift` | The centred line under Start. |
| `Components/DrillCard.swift` | Additive: an optional `foot`, nil by default. |
| `Gallery/TopicsStartCardBench.swift` | Pages `topics-start-card` and `topics-start-card-night`; one line in `DesignSystemGallery.swift`. |

`ExampleWordsRow`, `Pill` and `Hint` have only their `Used by:` lines changed.

## Every sentence worded

| Where | Words |
|---|---|
| One table, under the title | The table you’ve covered. |
| Several tables, or none to ask | A mix of what you’ve covered. |
| Naming the verbs | Common verbs. · Sound verbs. · Sound and doubled verbs. · Sound, doubled and weak verbs. |
| Weak verbs covered in part | Sound and hollow verbs. |
| Forms beyond Form I | Forms I and II. · Form II. · Every form. |
| Under Start | 1 of 7 tables covered · Add › |
| Under Start, every table covered but not every verb or form | 7 of 7 tables covered · Add verbs › |
| Under Start, everything covered | Covering everything › |
| Start off, only derived nouns covered | Quick practice asks verb tables. Add one to start. |
| Start off, no words | None of the verbs you’ve covered can be drawn yet. |
| Start off, no question | What you’ve covered could not make a question. |

## Choices made

| Chose | Passed over | Where |
|---|---|---|
| The line sits inside the card under Start, as in the mock-up | Under the card | `TopicsStartCard`, `DrillCard` |
| With all seven tables covered, Add opens the verbs and says so | A tables sheet with nothing to add | `HomeCoveredPracticeSection.topicToAdd` |
| Weak verbs covered in part are named by kind ("hollow") | Leaving them out, or calling them "weak" | `HomeWording.verbNames` |
| All nine forms read "Every form." | Listing nine numerals | `HomeWording.formsSentence` |
| The example words are in boxes, in the app's cell size | The mock-up's smaller size | `ExampleWordsRow`, as built |
| The one-table card does not name the verbs, as the brief and the mock-up have it | Adding "Common verbs." to it | `HomeCoveredPracticeSection` |

## Needs the owner

- Past and derived nouns covered: the card says "The table you’ve covered." over "2 of 7 tables covered", since the mix
  asks only the past. Is that clear enough, or should the line change?
- "Add verbs" also leads to the forms. Is the label right?

## Tests run

`agent-app-test.sh <worktree>` with `-only-testing` for `HomeModelTests`, `HomeModelDrillTests`,
`HomeModelCoverageTests`, `HomeQuickPracticeCardTests`, `HomeCoveredWordingTests`, `HomeWordingTests`,
`AppModelHomeTests`, `TopicsStartCardTests`, `CardFootLinkTests`, `DrillCardTests`, `PracticeHomeBenchTests`:
57 tests in 11 suites passed.

A throwaway test, not kept, put the real Home on screen and pressed each line: the beginner's put up the sheet, and the
advanced one's asked for the list.

Screenshots, in `nsf-home-shots/`, all looked at:

- `home-{none,beginner,intermediate,advanced}-{light,dark}.png`: Home on the simulator.
- `card-beginner-largest-text.png`, `card-intermediate-largest-text-dark.png`: the whole card at the largest text size,
  drawn offscreen because a screenshot cuts it off.
- `card-derived-nouns-only.png`: the card that can't start, drawn offscreen.
- `gallery-topics-start-card.png`: the gallery page.

`agent-screen-shot.sh … dark` gives a light picture. The dark ones here were launched with
`-settings.v1 '{appearance=night;}'` after the bundle id, which sets the app's own appearance for that launch only.

## Not checked

- The sheet and the list with their real insides, which other units are building. In particular "see the whole list"
  closes the sheet and asks for the list at the same moment; look at that once both are merged.
- The whole app suite.
