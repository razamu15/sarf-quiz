// Reading a saved answer's bytes back into the Answer they were written from.

import Foundation
import SarfQuiz

extension SavedAnswer {
    /// The answer as it was saved, or `.unreadable` with its time when this
    /// version can't decode it: an older or later shape, or a verb type no longer known.
    /// No stat reads it, so an unreadable answer still counts through its rows.
    ///
    /// Used by: HistoryBrowser.sessionDetail, StatsService.confusionPairs; the
    /// distractor profile, when it comes.
    func read() -> SavedAnswerReading {
        do {
            return .readable(try JSONDecoder().decode(Answer.self, from: answer))
        } catch {
            return .unreadable(answeredAt: answeredAt)
        }
    }
}
