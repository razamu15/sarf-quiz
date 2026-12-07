// The weak spots: the judgement category by form cells with the lowest accuracy, over a floor of answers the caller sets, since the date the caller gives.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData

extension StatsService {
    // CHOICE: across every quiz type, with no scope to pass: each judgement category
    // is asked in one quiz type only (the parse rows in identify, produce in produce,
    // the three derived ones in derived, fromMeaning in fromMeaning), so no cell
    // mixes reading a word with writing one.
    /// The weakest cells of judgement category by form, weakest first, at most
    /// `count`, of those with at least `minimumAnswers` rows: fewer when fewer
    /// qualify, never padded. Only rows answered at or after `answeredSince` count;
    /// nil counts the whole history. Weaker is the lower accuracy, then the larger
    /// sample, then the category and the form first in case order. A row holding a
    /// category or form this version doesn't know is counted in `answersWithUnknownValue`.
    ///
    ///     upTo 2, minimumAnswers 10, since nil   →   voice · VII 12 of 31 · mood · II 21 of 40
    ///
    /// Used by: the stats tests, which check the stats segment's weak spots against it.
    func weakSpots(upTo count: Int, minimumAnswers: Int,
                   answeredSince: Date?) throws -> GroupedAccuracy<WeakSpotAccuracy> {
        var rows = FetchDescriptor<SavedVerdict>()
        if let answeredSince {
            rows.predicate = #Predicate { $0.answeredAt >= answeredSince }
        }
        return Self.weakSpots(of: try context.fetch(rows).map(VerdictRow.init), upTo: count,
                              minimumAnswers: minimumAnswers, answeredSince: answeredSince)
    }

    /// The weak spots over rows already read. Rows answered before `answeredSince` are left out.
    ///
    /// Used by: weakSpots(upTo:minimumAnswers:answeredSince:); the stats segment's weak spots,
    /// over a snapshot's rows and the date the student last reset them, or nil if never.
    nonisolated static func weakSpots(of rows: [VerdictRow], upTo count: Int, minimumAnswers: Int,
                                      answeredSince: Date?) -> GroupedAccuracy<WeakSpotAccuracy> {
        precondition(count >= 1, "a list of \(count) weak spots")
        precondition(minimumAnswers >= 1, "a weak spot with no answers")
        let counted = CategoryInFormAccuracy(of: rows, answeredSince: answeredSince)
        let qualifying = counted.cells.compactMap { cell, accuracy -> WeakSpotAccuracy? in
            guard accuracy.answered >= minimumAnswers else { return nil }
            return WeakSpotAccuracy(judgementCategoryInForm: cell, accuracy: accuracy)
        }
        return GroupedAccuracy(rows: Array(qualifying.sorted(by: Self.isWeaker).prefix(count)),
                               answersWithUnknownValue: counted.answersWithUnknownValue)
    }

    /// Whether `one` is weaker than `other`: the weaker accuracy, then the category
    /// first in case order, then the form.
    ///
    /// Used by: weakSpots(of:upTo:minimumAnswers:answeredSince:).
    private nonisolated static func isWeaker(_ one: WeakSpotAccuracy, _ other: WeakSpotAccuracy) -> Bool {
        if Accuracy.isWeaker(one.accuracy, other.accuracy) { return true }
        if Accuracy.isWeaker(other.accuracy, one.accuracy) { return false }
        let (oneSpot, otherSpot) = (one.judgementCategoryInForm, other.judgementCategoryInForm)
        if oneSpot.judgementCategory != otherSpot.judgementCategory {
            let categories = JudgementCategory.allCases
            return categories.firstIndex(of: oneSpot.judgementCategory)!
                < categories.firstIndex(of: otherSpot.judgementCategory)!
        }
        return VerbForm.allCases.firstIndex(of: oneSpot.form)! < VerbForm.allCases.firstIndex(of: otherSpot.form)!
    }
}
