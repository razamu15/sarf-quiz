// One answered question as history keeps it: the whole Answer, when it was given, and its verdicts.

import Foundation
import SwiftData

extension HistorySchemaV1 {
    /// One answered question as history keeps it. It holds the whole `Answer`, and
    /// the answer holds its `Question`, so the question can be shown again exactly as
    /// it was asked. Its verdicts are the rows every stat counts.
    ///
    ///     answer          the Answer's JSON: the parse card for تَنْصُرُ, and what was picked
    ///     answeredAt      2026-11-04 21:31:07
    ///     savedVerdicts   five: form ✓ · tense ✓ · mood ✓ · voice ✓ · doer ✕
    ///
    /// Only HistoryService makes one.
    ///
    /// Used by: SavedSession, HistoryService (makes it), SavedAnswer.read() (the
    /// session detail, confusion pairs, the distractor profile).
    @Model
    final class SavedAnswer {
        // CHOICE: the answer's bytes are stored once, however many verdicts point at them.
        /// The whole `Answer`, encoded. No stat reads it. A screen that shows the answer
        /// again decodes it, and says so when this version can't.
        var answer: Data

        // CHOICE: kept beside the bytes, so answers sort in the order they were given and
        // one that can't be decoded still has its place.
        /// When it was answered: the same instant as the encoded answer's `answeredAt`.
        var answeredAt: Date

        /// The session it was given in. Nil only until it is added to one.
        var savedSession: SavedSession?

        /// One per verdict, deleted with the answer.
        @Relationship(deleteRule: .cascade, inverse: \SavedVerdict.savedAnswer)
        var savedVerdicts: [SavedVerdict] = []

        // CHOICE: the answer comes already encoded, by HistoryService.
        init(answer: Data, answeredAt: Date) {
            self.answer = answer
            self.answeredAt = answeredAt
            savedSession = nil
        }
    }
}
