# ut-harakat · Write the word: a wrong answer marks every wrong ḥaraka, not only the first

*Branch `u/ut-harakat` · base `e8f7e427` · kind: Model + Component*

## What was built

| file | one line |
|---|---|
| `SarfCore/Text/SpellingDifference.swift` | New. How a written word differs from the right one: `.harakat(at:)`, every letter whose marks differ when the letters line up, or `.letters(firstAt:)`, only the first letter they part at when they don't. `clustersKnownToDiffer` is what gets marked. |
| `SarfCore/Tests/.../SpellingDifferenceTests.swift` | Every case below, with real words. |
| `DesignSystem/Components/AnswerDiff.swift` | Takes `marking: Set<Int>` in place of `divergeAt: Int?`, and marks those clusters on both lines. |
| `Features/Quiz/QuizModel+Types.swift`, `QuizModel+Sheet.swift` | `TypedMiss.differingClusters` replaces `divergeAt`; the note still names the first letter. |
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
| letters differ or a letter more or less | يَنْصِرُوا for يَنْصُرَ; سَئَلَ for سَأَلَ; نَصَرَ for نَصَرَتْ | **today's rule kept**: only the first letter they part at |

## Needs the owner

1. **Letters that don't line up.** Today, and still: only the first letter they part at. The other way: mark every wrong ḥaraka *before* the letters part, and the first letter that differs. Example: يَنْصِرُوا for يَنْصُرَ marks صِ today; the other way marks صِ and the و. I kept today's: past a missing or extra letter nothing can be paired honestly, and the other way still says nothing after it.
2. **The note** still says "It diverges at letter 1." when three letters are marked. It is true but names one. Keep it, or say how many differ ("Three letters differ.")?

## Tests run

| command | result |
|---|---|
| `swift test --filter "SpellingDifferenceTests\|FirstDifferingClusterTests"` (SarfCore) | 17 tests in 2 suites passed |
| `agent-app-test.sh … -only-testing:` AnswerDiffTests, AnswerSheetTests, QuizModelSheetTests, QuizModelTests, HistoryQuestionModelTests, HistorySessionModelTests, ResultsMissTests, ResultsModelTests, ResultsMissCardTests, ResultsSaidTests, QuizComponentsBenchTests, SignTextTests, DesignSystemGalleryTests | 120 tests in 13 suites passed |
| `agent-app-test.sh … -only-testing:` DesignSystemGalleryTests, QuizGuideWordingTests, AnswerDiffTests, QuizComponentsBenchTests (after the new bench and the callout) | 23 tests in 4 suites passed |

## Screenshots

In `docs/max/cards/ut-harakat-shots/`, gallery pages on the agents' simulator.

| what | file |
|---|---|
| one wrong, three wrong, a letter more (Paper) | `answer-diff-light.png` |
| the same in Night | `answer-diff-dark.png` (page `answer-diff-night`; the simulator draws the gallery in Paper whatever its appearance) |
| the quiz bench: three wrong, and a word that stops short | `diffs-light.png` |

## Not checked

- **The real quiz screen** was not driven: the simulator has no Arabic keyboard. The sheet draws the same `AnswerDiff`, and `QuizModelSheetTests` holds what it is handed.
- **A whole-app test run**, as the brief asks.
