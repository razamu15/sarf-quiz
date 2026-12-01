// One verdict as a row of the stats index: the word's facts, the quiz type, the category, and right or wrong.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData

extension HistorySchemaV1 {
    // CHOICE: one row per verdict, each pointing at one saved answer, so a parse card
    // writes five rows and its answer once.
    // ACCEPTED TRADE-OFF, two units: accuracy and every grouping count these rows, so a
    // parse card is up to seven answers there. A count shown to the student (this week,
    // the stats tile, the delete count) counts SavedAnswers, and Results' score counts
    // questions: a parse card is one.
    // CHOICE: no typed accessors here. Reading a column back as its type is the query's,
    // since only it knows what an id this version no longer has should mean.
    // CHOICE: no #Index until a measurement asks for one.
    /// One verdict, with every fact a stat groups by copied beside it. A parse card
    /// has one per row; every other question has one.
    ///
    ///     تَنْصُرُ, the doer row   نصر · I · salim · au · mudari · malum · raf · 3fs · nil
    ///                             identify · doer · wrong · 2026-11-04 21:31:07
    ///     نَاصِر, which noun?      نصر · I · salim · au · nil · nil · nil · nil · ismFail
    ///                             derived · derivedKind · right · 2026-11-04 21:40:12
    ///
    /// Each column is a copy of the field it is named after, saved as that field's raw
    /// value; the category is named after its type. It is an index, rebuildable from the saved answer, never a second source
    /// of truth. Nil means the field does not apply: a derived noun has no slot.
    ///
    /// Only HistoryService makes one.
    ///
    /// Used by: SavedAnswer, HistoryService (makes them), StatsService (accuracy,
    /// the weakest question), and the stats segment (every grouping).
    @Model
    final class SavedVerdict {
        // The word, copied from the question's WordSpec.
        var rootKey: String
        var form: String
        /// The engine type, "ajwaf_waw", never the group a student picks.
        var verbType: String
        var bab: String?
        var tense: String?
        var voice: String?
        var mood: String?
        var slot: String?
        var derivedNounType: String?

        /// Copied from the question's `quizType`, so reading and writing stay apart.
        var quizType: String

        // CHOICE: named after its type. A question's own `category` is a QuestionCategory,
        // `parse` on a parse card, while each of the card's rows is counted as its axis.
        /// The verdict's `JudgementCategory`: a parse row's axis, "doer", or the
        /// question's own category, "derivedKind".
        var judgementCategory: String

        var isCorrect: Bool

        /// Copied from the answer's `answeredAt`.
        var answeredAt: Date

        /// The answer this verdict is part of. Nil only until it is added to one.
        var savedAnswer: SavedAnswer?

        // CHOICE: each column is taken as its type and saved as its raw value, so a
        // column only ever holds an id that existed when it was written.
        init(wordSpec: WordSpec, quizType: QuizType, judgementCategory: JudgementCategory, isCorrect: Bool,
             answeredAt: Date) {
            rootKey = wordSpec.rootKey
            form = wordSpec.form.rawValue
            verbType = wordSpec.verbType.rawValue
            bab = wordSpec.bab?.rawValue
            tense = wordSpec.tense?.rawValue
            voice = wordSpec.voice?.rawValue
            mood = wordSpec.mood?.rawValue
            slot = wordSpec.slot?.rawValue
            derivedNounType = wordSpec.derivedNounType?.rawValue
            self.quizType = quizType.rawValue
            self.judgementCategory = judgementCategory.rawValue
            self.isCorrect = isCorrect
            self.answeredAt = answeredAt
            savedAnswer = nil
        }
    }
}
