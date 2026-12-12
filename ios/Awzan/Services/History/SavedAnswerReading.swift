// A saved answer read back: the Answer itself, or the fact that this version can't read it.

import Foundation
import SarfQuiz

// CHOICE: a result the reader must handle, never a nil to filter out or a throw to
// `try?` away, so an answer this version can't read keeps its place in its session.
/// A saved answer read back, or the fact that this version can't read it.
///
///     readable(the parse card for تَنْصُرُ, and what was picked)
///     unreadable(answeredAt: 2026-11-04 21:31:07)    "This answer can't be shown in this version"
///
/// Used by: SavedAnswer.read(), and through it SessionDetail's answers and
/// StatsService.confusionPairs; StatsSnapshot, which keeps the latest mistakes' readings.
enum SavedAnswerReading: Sendable {
    case readable(Answer)
    case unreadable(answeredAt: Date)

    /// When the answer was given, whether or not this version could read it.
    ///
    /// Used by: StatsModel.Figures, to count the common mistakes from the reset's date.
    var answeredAt: Date {
        switch self {
        case .readable(let answer): return answer.answeredAt
        case .unreadable(let answeredAt): return answeredAt
        }
    }
}
