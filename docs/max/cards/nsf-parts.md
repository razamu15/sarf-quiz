# nsf-parts · The pieces the new-student screens share

*Branch `u/nsf-parts` · base `beb1f6e0`*

Six components, each on plain strings, bools and closures. No screen uses them yet; the gallery shows each.

## What was built

All in `ios/Awzan/DesignSystem/Components/` unless a path is given.

| File | One line |
|---|---|
| `ExampleWordsRow.swift`, `ExampleWordsLook.swift` | Arabic words right to left: in boxes, in boxes on a tinted card, or bare. |
| `TopicCard.swift`, `TopicCardAccessory.swift` | Name, term and first words, with a tick, an Add button or neither. |
| `TickRow.swift`, `TickRowTrailing.swift` | A row that ticks, a row that is always in, or a row that leads somewhere. |
| `TickSection.swift`, `TickSectionHeading.swift`, `TickSectionSelectAll.swift`, `TickSectionOpener.swift`, `TickSectionLayout.swift` | The bordered card of rows: heading, All, chevron or link, summary, list or two columns. A second initialiser has no heading, for the lone Forms row. |
| `LevelCard.swift` | The level question's card. |
| `NotCoveredYetRow.swift` | The closed line, with its dashed rule above it. |
| `OutlinedCardSurface.swift` | The card background they share, picked or not. |
| `IncludedTick.swift` | The muted tick of a row that is always in. |
| `DesignSystem/Gallery/CoverageComponentsBench.swift` | Six pages: `example-words`, `topic-card`, `tick-row`, `tick-section`, `level-card`, `not-covered-yet`, and each again in Night (`tick-row-night`). |

Existing file touched: `DesignSystemGallery.swift`, the one registration line. No existing component changed.

Reused: `TickBox` for every tick, `FlowLayout`, `DisclosureCard`'s radius, borders and fold motion, `DisclosureWords`,
the `midadSmall` button, and `selectSoft` with `selectLine` for a picked card, as a picked answer option has.

## Every sentence worded

None. Every word comes from the caller; the gallery's samples are the mock-up's words. VoiceOver labels join two of the
caller's words: "Add, The present", "Forms, All", "Customize, Charts", "Not covered yet, 6 tables".

## Choices made

| Chose | Passed over | Where |
|---|---|---|
| The app's square `TickBox` | The mock-up's round tick, which the app has nowhere | `TickRow`, `TopicCard`, `TickSectionHeading` |
| Add as the outlined small button | The mock-up's gold pill: the design system keeps gold for the one main button on a screen | `TopicCard.addButton` |
| Unpicked level word in `inkMuted` | The mock-up's fainter grey, which the design system bars for text to be read | `LevelCard` |
| Row names in `body`, headings in `headline` | Both semibold, as in the mock-up | `TickRow` |
| All is ticked only when every row is; otherwise empty | A half-filled box | `TickSectionSelectAll` |
| The chevron of the closed line at the far right, as on every list row | The mock-up's, straight after the words | `NotCoveredYetRow` |
| Two columns become one at the accessibility text sizes | Two squeezed columns | `TickSection` |

## Needs the owner

- Add: outlined, as built, or gold as in the mock-up?
- Ticks: the app's square box, as built, or round as in the mock-up?

## Leaves for later

- `DisclosureCard` has no place for `NotCoveredYetRow`. Closed, the whole card is one button, so the line cannot go
  inside it as it is. The `practice` unit needs a footer slot there, and a form of the card with no chevron for the
  beginner's cards, which do not open.
- Each component's `Used by:` names only the gallery and its tests. A screen that uses one adds itself.

## Tests run

`agent-app-test.sh <worktree>` with `-only-testing` for `CoverageComponentsBenchTests`, `ExampleWordsRowTests`,
`TopicCardTests`, `LevelCardTests`, `TickRowTests`, `TickSectionTests`, `NotCoveredYetRowTests` and
`DesignSystemGalleryTests`: 18 tests, all pass.

Screenshots in `nsf-parts-shots/`: each page as `<page>-normal-light.png`, `<page>-normal-dark.png` and
`<page>-largest-light.png`. The parts of the largest-text pages below the first screen were looked at in a one-off
render, along with the largest standard size; those images are not kept.

`agent-gallery-shot.sh … dark` gave light pictures here: the simulator reported dark and the app stayed in Paper, on a
fresh install too. The cause was not found. The Night shots are the `-night` pages, which set the scheme themselves.
Any other unit's dark shots should be looked at for the same.

## Not checked

- VoiceOver itself. The labels and traits are set in code and were not listened to.
- Tapping: folding, ticking and Add were not driven by hand; the gallery's closures are empty.
- Night at the largest text size, except the topic cards (`topic-card-largest-dark.png`).
- The app following the system into dark by itself, for the reason above.
