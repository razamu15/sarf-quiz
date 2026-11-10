// Right out of answered, over some verdicts: saved ones, or a run's own.

/// Right out of answered, over some verdicts: 23 of 40. `answered` is at least 1:
/// with no answers there is no accuracy, never a 0.
///
/// Used by: StatsService (overall and per category), CategoryAccuracy, Home's stat
/// strip, ResultsModel.byQuestion (each row, over the run's own answers),
/// ResultsModel.rowCount.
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
}
