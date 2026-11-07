// Each right-or-wrong verdict in one answer, and the category it counts toward.

extension Answer {
    /// Each verdict in this answer and what it counts toward: one per parse row,
    /// in card order, or one for the whole question.
    ///
    ///     تَنْصُرُ on a parse card     form ✓ · tense ✓ · mood ✓ · voice ✓ · doer ✕
    ///     نَاصِر, which derivative?    derivedKind ✓
    ///
    /// A parse card's own verdict is not among them: its rows already count.
    ///
    /// Used by: the saved answers' index, Results' By question, the tips.
    public var verdicts: [(category: JudgementCategory, isCorrect: Bool)] {
        switch given {
        case .choice, .typed:
            // CHOICE: a choice or typed answer to a parse card stops: it has no
            // category to count under, and only a bad saved answer can be one.
            guard let category = JudgementCategory(question.category) else {
                preconditionFailure("a parse card is judged row by row, but its answer has one verdict")
            }
            return [(category: category, isCorrect: isCorrect)]
        case .parse(let rows):
            return rows.map { (category: JudgementCategory($0.axis), isCorrect: $0.isCorrect) }
        }
    }
}
