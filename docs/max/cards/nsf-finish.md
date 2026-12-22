# nsf-finish: gates, the flow, fixes, one review

Branch `u/nsf-finish`, cut from `nsf`. The pictures are in [`walkthroughs/nsf.md`](../walkthroughs/nsf.md).

## Gates

All six passed on the merge as it stood, and again on the final code. No gate failed.

| Gate | Final code |
|---|---|
| SarfCore, whole suite | 508 tests, 98 suites passed (2 known issues) |
| SarfQuiz, whole suite | 998 tests, 144 suites passed (1 known issue) |
| Whole app suite | 1,683 tests, 243 suites passed |
| `web-prototype/test/smoke.mjs` | 548 passed, 0 failed |
| `export-content.mjs --check` | up to date |
| `export-app-lexicon.mjs --check` | current |

## The flow, by taps in the running app

Driven on the agents' simulator from fresh installs, with real taps instead of tests that press through `RootView`.

| Step | Seen working |
|---|---|
| Welcome → level question → Beginner → list → Start → Home with one table | yes, and Back to the question |
| Home's Start: a common verb's past, asking Gender, Person, Number | yes |
| Practice → the closed line → Add the present → the sheet moves on → Done → ticked, 5 tables left | yes |
| Two quick taps on Add | yes, one table added |
| See the whole list, from Practice and from Home | yes, once each |
| Home's "Add ›" and "Covering everything ›" | yes |
| More → What you've covered → untick → Done → Home and Practice follow | yes |
| Intermediate: Home, Practice, one quiz | yes |
| Advanced: Home, Practice, one quiz | yes |
| Advanced and never asked look the same | Practice is identical. Home differs by one line, "Covering everything ›", which only the advanced student has, as the home brief asks |
| A relaunch keeps the coverage | yes, in the app and in a test on real `UserDefaults` |

## Fixed

| What | Where |
|---|---|
| Practice first opens with everything covered ticked. With everything covered, or never asked, it opens on today's choices. | `PlanDraft.follow` |
| A beginner's one table is a pill, as the mock-up draws it, so the last line clears the floating row. | `PracticeCardAnswers.charts` |
| **Found in review:** from Practice, See the whole list could fail to open the list, then open it when a later sheet closed. Practice and Home now open it the same way. | `PracticeScreen`, `HomeScreen` |
| Two quick taps on Add add one: a second within 0.6 s is ignored. | `NotCoveredYetModel.takesAdd` |
| Back from the first list to the level question. | `StartingPointModel.canGoBack` |
| Stale `Used by:` lines, and doc comments naming tests that don't exist. | eight files |
| Dark screenshots came out light because the simulator had stopped passing its appearance to apps. Its own Settings app stayed light too. A restart cured it. Not the scripts' fault, so their headers now say so. | `agent-screen-shot.sh`, `agent-gallery-shot.sh` |

`TopicCard` and `ExampleWordsRow` needed no `Used by:` change: Practice no longer draws a topic card.

## Tests changed because the behaviour changed

- `PlanDraftCoverageTests`: `theFirstCoverageTicksAllItCovers` and `theFirstCoverageDropsWhatItLacks` replace two tests of the old rule. Five others have new expected ticks: `whatTheStudentUntickedStaysUnticked`, `anAddedFormAndGroupAreTicked`, `anAxisTheStudentEmptiedStaysEmpty`, `anEmptyAxisWithOneCoveredValueIsFilled`, `oneTableOnItsOwnIsAskedWhole`. New: `everythingButOneFormIsTickedWhole`.
- `PracticeModelCoverageTests`: `anIntermediateStartsOnAllTheyCovered` replaces the first-open one.
- `PracticeCardAnswersTests`: `aRowWithOneCoveredValueIsNotNamed` updated, with `everyCoveredKindTickedIsNotEveryVerbType` folded into it. New: `theOneTableCoveredIsOnePill`.
- New: `aFirstLaunchCanGoBackToTheQuestion`, `twoQuickTapsAddOne`, `theDevicesStorageKeepsItAcrossARelaunch`.

## The review

All changed app, package and web source was read once. Tests and JSON were only partly read. Apart from the fixes above:

- No `nil` coverage is turned into a full one, and no screen builds a plan or decides what is covered.
- One file is over 400 lines: `lexicon/roots/salim.js`, 476, which the rules allow as content.
- No unit names, decision ids or mock-up references in comments.

## Still open

- At the largest text size, words break in the middle in the side-by-side component (already a named future fix).
- The weak-spot drill ignores coverage (already a named future fix).
- Coverage is tables, verbs and forms, combined: someone who covers the past passive and the present can be asked the present passive.
- The ṣ in the big titles is drawn in another font.
- The kind-of-question line names things a beginner hasn't covered: form, iʿrāb, voice.
- In the lexicon merge, a hand edit to one imported fact is overwritten unless its row is `verified` (from the lexicon card).
- `agent-gallery-shot.sh` can shoot the all-components page while it is still blank. Naming one bench avoids it.

## Not checked

VoiceOver by ear, and a phone smaller than the iPhone 17 Pro.

## Questions for the owner, from all nine cards

**What the app does**

1. An advanced student unticks Form X. In the same session Practice shows Forms I and II ticked, but at the next launch it ticks everything they still cover. Right, or should it stay on today's few choices?
2. Someone covering only the derived nouns can't start Home's quick practice. Should it become a derived-noun quiz?
3. The list has no "Derived nouns" row, so an advanced student can't untick them, and Start stays on with every chart unticked. Add the row?
4. Tables are offered in this order: past, present, manṣūb and majzūm, command, past passive, present passive, derived nouns. Does it match how you teach?
5. Every kind of verb is offered before Form II. Right order?

**Words and content**

6. Past and derived nouns covered: Home says "The table you've covered." over "2 of 7 tables covered". Clear enough?
7. "Add verbs" on Home also leads to the forms. Right label?
8. Please check لعب I: لَعِبَ يَلْعَبُ, maṣdar لَعِب, "to play", intransitive.
9. Some first meanings are odd for a beginner: نظر "to perceive with the eyes", حكم "to pass judgment", درس "to learn", حفظ "to preserve". Change them?
10. قَتَلَ "to kill" is the first example on "All sound verbs". Keep it?
11. All the new sentences are drafts, and so are the Arabic names of the three levels, which no screen shows.

**Look**

12. The Add button: outlined, as built, or gold, as in the mock-up?
13. The ticks: square, as built, or round, as in the mock-up?

**Clean-up**

14. `IntroductionExample` and its iʿrāb tip are used by no screen. Remove them and their test?

Answered by this unit's brief: Back on a first launch (added), the beginner's charts card (the pill), and what an intermediate sees ticked at first (everything covered).
