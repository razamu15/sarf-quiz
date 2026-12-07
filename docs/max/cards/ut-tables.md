# ut-tables · a second tap starts Tables over, no idle ✕, a plain reason for a missing majhūl

*Branch `u/ut-tables` · base `62def46f` · kind: Screen + Component + wiring*

## What was built

| file | what changed |
|---|---|
| `Features/Tables/TablesModel.swift` | `startOver()`: the empty search, no verb to go back to, the pickers at māḍī maʿrūf marfūʿ, no table, no comparison. |
| `App/AppModel.swift` | `startOver(_ tab:)`, an explicit switch: `.tables` calls `tables.startOver()`, the other three do nothing. |
| `App/TabPagerController.swift`, `TabPager.swift`, `RootView.swift` | A new `startOver` closure beside `popToRoot`. A second tap at a tab's own screen ends any typing on it, calls `startOver(tab)`, then scrolls to the top as before. A second tap over a pushed page still only pops. |
| `DesignSystem/Components/WordBar.swift` | The search shows no ✕ when `onCancelSearch` is nil. |
| `Features/Tables/WordBarSection.swift` | Doc only: nil now means no ✕. |
| `DesignSystem/Components/ReasonNote.swift` (new) | A `signSoft` note with an info icon in `sign`. `pulses: Int`; each change pulses it once: a `sign` outline plus a 3% scale, the outline alone with Reduce Motion. Nil draws nothing. |
| `DesignSystem/Components/DisabledSegmentLook.swift` (new) | `.faint` (as today) or `.struckThrough`. |
| `DesignSystem/Components/SegmentedRow.swift` | `Segment.disabledLook` (default `.faint`), `Segment.isStruckThrough`. `SegmentedRow(onDisabledTap:)` hears a tap on a disabled segment through a clear overlay hidden from VoiceOver, so the button stays disabled. |
| `Features/Tables/TablesSegments.swift`, `ChartPickersSection.swift` | Majhūl asks for `.struckThrough`. The reason is a `ReasonNote`, and a tap on the struck-through majhūl pulses it. The amr line stays a `Hint`. |
| `Features/Tables/TablesWording.swift` | `MajhulGap.sentence` is reworded, see below. |
| `Features/Tables/TablesModel+Chart.swift` | A `FUTURE FIX, majhūl reason` comment, see Leaves for later. |
| `DesignSystem/Components/Hint.swift` | The `SegmentHint` alias is gone; its last caller was Tables. This closes that alias's FUTURE FIX. |
| `Gallery/TablesComponentsBench.swift`, `SharedPiecesBench.swift` | They show the struck-through segment with a `ReasonNote`. The Tables bench pulses it on a tap. |
| Tests | `TablesStartOverTests` (new, 4), `TablesWordBarTests.theCrossShowsOnlyWhenItHasSomethingToDo`, `SegmentedRowTests.aDisabledSegmentIsStruckThroughOnlyWhenAskedFor`, 3 new `TabPagerControllerTests`, `AppModelTests.startingTablesOverEmptiesItsSearchAndOtherTabsLeaveItAlone`, and the reworded sentence in the wording, preset and compare-wording tests. |

### What ✕ did before, in the four cases

| | a verb to go back to | nothing to go back to |
|---|---|---|
| **a term typed** | goes back to the verb and drops the term | clears the term |
| **no term** | goes back to the verb | **shown, does nothing** |

Only the bottom-right case changed: there is no ✕ there now. No other case showed a ✕ that did nothing. The comparison's
right-verb search always passes a cancel, so its ✕ is unchanged.

### Keyboard after a second tap

A first open never focuses the field, so after a second tap nothing has focus either. On a phone the keyboard covers
the tab bar, so the case only comes up with a hardware keyboard. There, the field kept its cursor until I added
`endEditing` (commit `8a02280c`). The search otherwise works as before: a tap on the verb's bar opens an empty field
with focus.

## Every sentence worded

| where it shows | the words |
|---|---|
| The tinted note under the Voice row, a verb with no majhūl | `خَرَجَ has no majhūl. It is intransitive.` |
| The same, when the engine has no citation to name the verb | `This verb has no majhūl. It is intransitive.` |
| The comparison's summary and a greyed preset's reason, which reuse the sentence | the same two |

`MajhulGap` has one case, `.intransitive(pastWord:)`. With no past word, the sentence keeps today's "This verb".

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| `startOver` resets everything a first open has. The pickers go back to māḍī maʿrūf marfūʿ and an open comparison closes. Example: you were reading نَصَرَ in muḍāriʿ majhūl; after a second tap, the next verb opens in māḍī maʿrūf. | Reset only the search and leave the pickers and comparison as they were (what tapping the verb's bar does today). The next verb would then open in muḍāriʿ majhūl, and a comparison would reopen on it. | no | `TablesModel.startOver` (CHOICE) |
| A strike is something a segment asks for (`DisabledSegmentLook`), not the look of every disabled segment. Today the only disabled segments in the app are Tables' majhūl and the benches that copy it, so either way would look the same now. | Strike every disabled segment. Simpler, but a segment that is off only for now, like a setting, would read as "does not exist". | no | `DisabledSegmentLook.swift`, `SegmentedRow.swift` |
| A disabled segment's tap is heard through a clear overlay outside the disabled button, so VoiceOver still reads it as dimmed with its reason as the hint. | Keep the button enabled and branch in its action. VoiceOver would then call it an active button. | no | `SegmentedRow.swift` |
| The note's text is `label` (13/18 at 600). The mock-up asks for 13/18 at 500, which no type style has, and `caption` (12pt) is what people missed before. | `caption`, as `Hint` uses | no | `ReasonNote.swift` (CHOICE) |
| The design system had no tinted note, so `ReasonNote` is new. Its colours follow the mock-up: `signSoft` ground, `sign` icon, `ink` text. | Reuse `Hint` with a background | no | `ReasonNote.swift` |
| The pulse is a `sign` outline plus a 3% scale for 0.45 s. With Reduce Motion it is the outline alone. | A tint flash, or a shake | no | `ReasonNote.swift` |
| A second tap on any tab at its own screen calls `endEditing` on that tab. Only Tables has a text field, so the other tabs behave as before. | Drop focus only for Tables, which would need a tab check in the pager | no | `TabPagerController.tappedAgain` |
| The struck-through majhūl keeps today's faint `inkFaint` colour, as in the mock-up. In Night it is very faint (shot 3-dark), and the note carries the message. | `inkMuted`, so the strike reads better | no | `SegmentedRow.foreground` |

## Needs the owner

1. **Should a second tap reset the pickers too?** I reset them (first row above). Say if only the search should go.
2. **The note reads well, but the Tense row breaks at the largest text size** (shot `8-note-largest-text-dark.png`,
   above the note). The labels wrap letter by letter. This was already the case and is outside this unit. The
   magnifier also overlaps the typed text at that size (seen while driving, not shot).

## Leaves for later

- `FUTURE FIX, majhūl reason` (`TablesModel+Chart.swift`): every verb with no passive is called intransitive. Forms VII
  and IX have no majhūl whatever the verb. All 16 VII and IX forms in the lexicon are marked intransitive today, so
  the sentence is true, but a transitive one would get the wrong reason. The fix is a second `MajhulGap` case for
  "the form has no majhūl", worded fact-first like the first.

## Tests run

- `ios/tools/agent-app-test.sh <worktree>` with `-only-testing` for `TablesStartOverTests`, `TablesWordBarTests`,
  `TablesWordingTests`, `TabPagerControllerTests`, `AppModelTests`, `SegmentedRowTests`, `TablesComparePresetTests`,
  `TablesCompareWordingTests`, `TablesSelectionTests`, `DesignSystemGalleryTests`: **129 tests in 10 suites passed**,
  twice (before and after the focus fix).
- No SarfQuiz or SarfCore code changed.

## Screenshots (`docs/max/cards/ut-tables-shots/`)

| shot | what |
|---|---|
| `1-first-open-light.png`, `1-first-open-dark.png` | First open: no ✕ |
| `2-term-typed-light.png`, `2-term-typed-dark.png` | A term typed: ✕ |
| `3-kharaja-note-light.png`, `3-kharaja-note-dark.png` | خَرَجَ: majhūl struck through, the tinted note |
| `4-kharaja-pulse-mid-light.png` | Just after a tap on majhūl: the note mid-pulse. Voice stays maʿrūf, and the note settles back pixel for pixel. |
| `5-second-tap-from-table-light.png` | خَرَجَ's table open, then a second tap: the empty search at the top, no ✕ |
| `6-second-tap-from-term-dark.png` | "help" typed with the field focused, then a second tap: the term is gone, no cursor |
| `7-nasara-unchanged-light.png`, `7-nasara-unchanged-dark.png` | نَصَرَ: Voice as before, no note |
| `8-note-largest-text-light.png`, `8-note-largest-text-dark.png` | The note at AX5 (accessibility-extra-extra-extra-large) |

## Not checked

- **VoiceOver was not run on a device.** By construction, the majhūl button keeps `.disabled` with the reason as its
  hint, and the tap overlay is hidden from VoiceOver. Neither is tested.
- **Reduce Motion was not switched on.** The no-scale path is read from the code, not seen.
- **The pulse has no automated test.** It is view state; shot 4 is the only evidence.
- **Dark shots used the app's own Night setting.** On the agents' simulator, `simctl ui appearance dark` (and so
  `agent-screen-shot.sh … dark`) left the app light this session. That looks like a problem with the simulator or
  the script, not the app.
- The other tabs' second tap was checked once, on Home: Tables kept its verb.
