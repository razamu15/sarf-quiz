// One quiz type's accuracy: reading a word and writing one, never merged.

import SarfQuiz

/// One quiz type's accuracy: Write the word, 31 of 60.
///
/// Used by: StatsService.accuracyByQuizType, the stats segment's first scope (StatsModel.Figures).
struct QuizTypeAccuracy: Hashable, Sendable {
    let quizType: QuizType
    let accuracy: Accuracy
}
