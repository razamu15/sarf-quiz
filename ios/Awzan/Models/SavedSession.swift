// One quiz session as history keeps it: what started it, its plan, when it ran, and its answers.

import Foundation
import SarfQuiz
import SwiftData

extension HistorySchemaV1 {
    /// One session as history keeps it: what started it, the plan it drew from, when
    /// it ran, and every answer given in it.
    ///
    ///     sessionKind    "salim"          a Sound verbs drill from Home
    ///     plan           the plan's JSON  identify · madi, mudari · malum · raf · I · salim, mudaaf · 5
    ///     startedAt      2026-11-04 21:30
    ///     endedAt        2026-11-04 21:34
    ///     savedAnswers   five, one per word
    ///
    /// Only HistoryService makes one.
    ///
    /// Used by: HistoryService (opens, closes and deletes it), StatsService (Home's last
    /// drill), the session list, a replay from history.
    @Model
    final class SavedSession {
        // CHOICE: a SessionKind's raw value, a plain string, so a query can compare it.
        /// What started the session, as `SessionKind`'s raw value: "salim", "coveredMix",
        /// "custom", "endless", "replay", "drillTheMisses", "drillTheWeakSpot". `SessionKind(rawValue:)`
        /// reads it back.
        var sessionKind: String

        // CHOICE: the plan's own JSON, read back only through QuizPlan.restore, which
        // leaves out and reports any choice that no longer exists.
        /// The plan the session drew from, as `QuizPlan` encodes itself. A drill of the
        /// misses keeps the plan of the session whose misses it drills.
        var plan: Data

        var startedAt: Date

        // CHOICE: kept from the first build because the spec's session record has it,
        // though no stat reads it yet. Added later, every older session would be nil too.
        /// When Results appeared or the student quit. Nil while the session runs, and
        /// for one the app was closed in first.
        var endedAt: Date?

        /// Every answer given in the session, deleted with it.
        @Relationship(deleteRule: .cascade, inverse: \SavedAnswer.savedSession)
        var savedAnswers: [SavedAnswer] = []

        // CHOICE: the kind is taken as its type and saved as its raw value; the plan
        // comes already encoded, by HistoryService.
        init(sessionKind: SessionKind, plan: Data, startedAt: Date) {
            self.sessionKind = sessionKind.rawValue
            self.plan = plan
            self.startedAt = startedAt
            endedAt = nil
        }
    }
}
