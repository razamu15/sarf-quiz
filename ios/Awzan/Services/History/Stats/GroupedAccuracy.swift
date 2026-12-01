// Accuracy per group, beside how many answers were left out because they saved a value this version doesn't know.

/// Accuracy per group, and how many answers were left out of every group
/// because they saved a value this version doesn't know, so a screen can say so.
///
///     rows                      Form I 40 of 52 · Form II 12 of 30
///     answersWithUnknownValue   3                  saved under a verb type since removed
///
/// An answer whose column doesn't apply, a derived noun's slot, is in neither.
///
/// Used by: StatsService.accuracy(by:in:), accuracyByQuizType() and
/// weakSpots(upTo:minimumAnswers:answeredSince:); the verb type fold.
struct GroupedAccuracy<Row: Hashable & Sendable>: Hashable, Sendable {
    let rows: [Row]
    let answersWithUnknownValue: Int
}
