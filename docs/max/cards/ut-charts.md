# ut-charts · The Which charts card stays, greyed out, for a derived noun quiz

*Branch `u/ut-charts` · base `e8f7e427` · kind: Component + Screen*

## What was built

| file | one line |
|---|---|
| `DesignSystem/Components/DisclosureAvailability.swift` | New: `.available` or `.unavailable(reason:)`, with `isAvailable` and `reason`. |
| `DesignSystem/Components/DisclosureCard.swift` | New input `availability` (default `.available`). Unavailable: drawn closed whatever `isExpanded` says, dashed `lineStrong` edge, faint title, no chevron, the reason in the line's place, answer pills faint, a disabled button (VoiceOver: dimmed, the reason as its hint). A small `NoSystemDimming` button style stops the system dimming on top of the faint inks. |
| `DesignSystem/Components/Pill.swift` | New `isEnabled` input: false draws the words in `inkFaint`. |
| `Features/Practice/PracticeCard.swift` | `availability(of:for:)` (every card written out; charts follows `PlanDraft.chartAxesApply`) and `shownOpen(_:for:)` (an unavailable card is never shown open). |
| `Features/Practice/PracticeWording.swift` | `chartsDoNotApplyToDerivedNouns`: "Charts do not apply to derived nouns." |
| `Features/Practice/PracticeScreen.swift` | The `if chartAxesApply` is gone; the card is always drawn and is handed its availability. |
| `DesignSystem/Gallery/PracticeHomeBench.swift` | The disclosure-card page shows an unavailable charts card. |
| `AwzanTests/PracticeCardTests.swift`, `DisclosureCardTests.swift`, `PracticeScreenCardsTests.swift` (new) | Availability per kind, never shown open, the choices survive a round trip; the card's look; the screen draws three cards with the charts one off only for derived nouns. |
| `product-spec/screens/03-practice.md` | The "hidden" lines now say greyed out in place. |

The look reuses the disabled chip's: dashed edge, faint ink, unfilled. Nothing in the plan path changed: the draft keeps its tenses, voices and iʿrāb, `plan()` is untouched.

## Decided

- The fact is `QuizType.wordsSitInCharts` through `PlanDraft.chartAxesApply`, as before; nothing is inferred from an empty list.
- The reason shows even while another card is open (the other closed cards drop their lines then), because it explains the state.
- Answer pills stay, faint, so the card keeps its height and the page does not move.
- `PracticeChartScopeSection.scope(of:)` still returns nil for derived nouns; the card never draws its content.

## Not done

- No tap on the disabled card says anything extra; the reason is on the card.
- VoiceOver was not listened to; dimmed rests on `.disabled(true)`.
- The reason shows even while another card is open, so the page gains one line under Which charts at the moment derived nouns is picked (the quiz-type card is open then). Alternative: show it only with every card closed.
- Only the gallery page was shot, not the live Practice tab.
