// One row of an answered parse card, with its judgement, when it was missed.

extension Answer {
    /// This row of the card and what was picked on it. Nil when the row was right.
    ///
    ///     تَنْصُرُ, Pronoun, she alone picked   →   the Pronoun row, its judgement: picked [she], wrong
    ///
    /// Only a parse card has rows; asking any other question, or for a row the card
    /// doesn't ask, is a mistake in the code.
    ///
    /// Used by: wrongPickWords(in:root:conjugation:); partlyFoundRow(in:root:conjugation:).
    func missedRow(in axis: ParseAxis) -> (row: AxisRow, judgement: AxisJudgement)? {
        guard case .parse(let rows) = question.response, case .parse(let judgements) = given else {
            preconditionFailure("only a parse card has rows, not a \(question.category) question")
        }
        guard let row = rows.first(where: { $0.axis == axis }),
              let judgement = judgements.first(where: { $0.axis == axis })
        else { preconditionFailure("the card asks no \(axis) row") }
        return judgement.isCorrect ? nil : (row, judgement)
    }
}
