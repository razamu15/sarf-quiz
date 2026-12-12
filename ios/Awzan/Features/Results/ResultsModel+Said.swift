// How a miss card says its tip's line.

import SarfQuiz

extension ResultsModel.Miss {
    /// The tip's line, as the answer sheet printed it. Nil when no tip fits.
    ///
    ///     doer-same-hiya-anta   In the muḍāriʿ هِيَ and أَنْتَ are always written the same. …   ["تَنْصُرُ"]
    ///
    /// Used by: ResultsMissCard, under the sentences.
    var tipLine: TipLine? { tip.map(QuizCopy.tipLine) }
}
