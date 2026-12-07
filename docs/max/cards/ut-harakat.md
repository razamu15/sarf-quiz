# ut-harakat · Write the word: a wrong answer marks every wrong ḥaraka, not only the first

*Branch `u/ut-harakat` · base `e8f7e427` · kind: Model + Component. Follow-up on `u/ut-charts` (base `76ec03eb`): the owner's two answers below.*

## What was built

| file | one line |
|---|---|
| `SarfCore/Text/SpellingDifference.swift` | New. How a written word differs from the right one: `.harakat(at:)`, every letter whose marks differ when the letters line up, or `.letters(harakatBefore:partAt:)` when they don't: the paired letters before the parting one whose marks differ, and the parting letter, kept apart. `clustersKnownToDiffer` is what gets marked. |
| `SarfCore/Tests/.../SpellingDifferenceTests.swift` | Every case below, with real words. |
| `DesignSystem/Components/AnswerDiff.swift` | Takes `marking: Set<Int>` in place of `divergeAt: Int?`, and marks those clusters on both lines. |
| `Features/Quiz/QuizModel+Types.swift`, `QuizModel+Sheet.swift` | `TypedMiss.differingClusters` replaces `divergeAt`. The note names the letter when one is marked and counts them when more are (`QuizCopy.lettersDiffer` in `QuizWording.swift`). |
| `Features/Shared/WhatWasSaid.swift`, `+Answer.swift`; `Results/ResultsMissCard.swift`; `History/HistoryQuestionRow.swift` | Results' miss cards and History's rows mark the same letters as the quiz's diff. |
| `Features/Quiz/Guide/QuizGuideWording.swift` | The callout now says "The sheet marks the letters that differ." It said "the first letter". |
| `DesignSystem/Gallery/AnswerDiffBench.swift` (new), `QuizComponentsBench.swift`, `DesignSystemGallery.swift` | Pages `answer-diff` and `answer-diff-night`: one wrong, three wrong, a letter more. The quiz bench's "nothing to mark" diff became "three ḥarakāt wrong". |
| `product-spec/screens/02-quiz.md` | Which clusters are marked, the callout line, the checklist line. |

Grading is untouched: `grade()` still decides right and wrong and still stores `divergeAt`.

## Each case

| case | example (typed for right) | marked |
|---|---|---|
| one wrong ḥaraka | يَنْصُرُ for يَنْصُرَ | رُ, as before |
| several wrong | يُنْصِرُ for يَنْصُرَ | يُ, صِ, رُ |
| missing ḥaraka | يَنْصُر for يَنْصُرَ; bare ينصر | ر; every letter |
| extra ḥaraka | قَاَلَ for قَالَ | the alif |
| shadda with a vowel, one wrong | عَلِّمَ / عَلَمَ for عَلَّمَ | the whole لّ (a letter is never marked apart from its marks) |
| tanwīn | نَصَرٌ for نَصَرَ | رٌ: it is a mark |
| tanwīn with its alif | نَصَرًا for نَصَرَ | only رً: the alif is a letter more |
| a letter more | يَنْصِرُوا for يَنْصُرَ | صِ, رُ and و: the wrong ḥarakāt before it, and the و; not the ا after |
| a letter short | نَصَرَ for نَصَرَتْ | only تْ, on the right word (the typed word has no letter there) |
| the first letter differs | اَكَلَ for أَكَلَ | only the first letter: nothing comes before it |
| another letter inside | سَئَلَ for سَأَلَ | only the ئ / أ |

## Decided (owner, 2026-12-07)

1. **Letters that don't line up: mark all that can be known.** The wrong ḥarakāt before the parting letter, and the parting letter; nothing after it. (Before: only the first letter.)
2. **The note counts.** One letter marked: "It diverges at letter 4.", unchanged. More: "3 letters differ." History's question screen gives the same note for old sessions too: an answer saves both words, so the count is worked out, not guessed. Results' cards and History's rows show no note; they mark the same letters.

## Tests run

| command | result |
|---|---|
| `swift test --filter "SpellingDifferenceTests\|FirstDifferingClusterTests"` (SarfCore) | 17 tests in 2 suites passed |
| `agent-app-test.sh … -only-testing:` AnswerDiffTests, AnswerSheetTests, QuizModelSheetTests, QuizModelTests, HistoryQuestionModelTests, HistorySessionModelTests, ResultsMissTests, ResultsModelTests, ResultsMissCardTests, ResultsSaidTests, QuizComponentsBenchTests, SignTextTests, DesignSystemGalleryTests | 120 tests in 13 suites passed |
| `agent-app-test.sh … -only-testing:` DesignSystemGalleryTests, QuizGuideWordingTests, AnswerDiffTests, QuizComponentsBenchTests (after the new bench and the callout) | 23 tests in 4 suites passed |
| follow-up: `swift test --filter "SpellingDifferenceTests\|FirstDifferingClusterTests"` (SarfCore) | 18 tests in 2 suites passed |
| follow-up: `agent-app-test.sh … -only-testing:` QuizCopyTests, QuizModelSheetTests, QuizModelTests, HistoryQuestionModelTests, ResultsMissTests, ResultsModelTests, ResultsMissCardTests, AnswerDiffTests, QuizComponentsBenchTests, DesignSystemGalleryTests | 90 tests in 10 suites passed |

## Screenshots

In `docs/max/cards/ut-harakat-shots/`, gallery pages on the agents' simulator.

| what | file |
|---|---|
| one wrong (It diverges at letter 4.), three wrong (3 letters differ.), a letter more with صِ, رُ, و marked (3 letters differ.) — Paper | `answer-diff-light.png` |
| the same in Night | `answer-diff-dark.png` (page `answer-diff-night`; the simulator draws the gallery in Paper whatever its appearance) |
| the quiz bench: three wrong, and a word that stops short | `diffs-light.png` |

## Not checked

- **The real quiz screen** was not driven: the simulator has no Arabic keyboard. The sheet draws the same `AnswerDiff`, and `QuizModelSheetTests` holds what it is handed.
- **A whole-app test run**, as the brief asks.
