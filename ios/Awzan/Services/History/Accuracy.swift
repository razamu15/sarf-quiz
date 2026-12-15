// Right out of answered, over some verdicts: saved ones, or a run's own.

/// Right out of answered, over some verdicts: 23 of 40. `answered` is at least 1:
/// with no answers there is no accuracy, never a 0.
///
/// Used by: StatsService (overall, per category, and every grouped stat),
/// CategoryAccuracy, ResultsModel.byQuestion (each row, over
/// the run's own answers), ResultsModel.rowCount, ResultsByQuestionSection (each bar).
struct Accuracy: Hashable, Sendable {
    let correct: Int
    let answered: Int

    // CHOICE: checked here, so an accuracy over no answers can't be made by mistake.
    init(correct: Int, answered: Int) {
        precondition(answered >= 1, "an accuracy over no answers")
        precondition((0...answered).contains(correct), "\(correct) right out of \(answered)")
        self.correct = correct
        self.answered = answered
    }

    /// The share right, from 0 to 1.
    ///
    ///     23 of 40   →   0.575
    ///
    /// Used by: ResultsByQuestionSection, for each row's bar.
    var share: Double { Double(correct) / Double(answered) }

    /// Whether `one` did worse than `other`: the lower share right, compared by
    /// cross multiplying, so 143 of 250 is below 287 of 500 though both are 57%.
    /// At the same share, the one answered more often. Of two level on both,
    /// neither is weaker: the caller breaks that tie.
    ///
    /// Used by: CategoryAccuracy.isWeaker, StatsService.weakSpots.
    static func isWeaker(_ one: Accuracy, _ other: Accuracy) -> Bool {
        let oneRight = one.correct * other.answered
        let otherRight = other.correct * one.answered
        if oneRight != otherRight {
            return oneRight < otherRight
        }
        return one.answered > other.answered
    }
}
