// One wrong verdict as the tips read it: what was given, against what was wanted.

// CHOICE: one case for each kind of answer, keys or a typed word, not one pair
// of given and wanted lists for both: a typed word is not an option key.
/// One wrong verdict of an answer, as the tips read it: the category
/// it counts in, and what the student gave where something else was right.
///
///     the doer row of تَنْصُرُ    keys(doer, picked [p3fs], wanted [p3fs, p2ms])
///     يَنْصُرُ typed for يَنْصُرَ    typed(produce, "يَنْصُرُ", acceptedWord "يَنْصُرَ", divergeAt 3)
///
/// A right verdict has no confusion, so no tip can follow it.
///
/// Used by: TipMistake (what a row's lookup reads), Tip.forEachMissedRow(of:),
/// Tip.answering(_:in:), Tip.shown(for:), Tip.fitting(_:in:), TipTrigger; the app's confusion
/// pairs, which count the same mistakes across saved answers.
public enum Confusion: Hashable, Sendable {
    /// Chips or options: the keys picked, and the keys that were right, each in
    /// the order shown.
    case keys(category: JudgementCategory, picked: [OptionKey], wanted: [OptionKey])

    /// A typed word against the one accepted spelling. `divergeAt` is the first
    /// letter, with its marks, where they differ.
    case typed(category: JudgementCategory, text: String, acceptedWord: String, divergeAt: Int?)

    /// The category the verdict counts in, which picks the tips it can have.
    ///
    /// Used by: Tip.fitting(_:in:), TipMistake.category, Tip.forEachMissedRow(of:).
    var category: JudgementCategory {
        switch self {
        case .keys(let category, _, _):     return category
        case .typed(let category, _, _, _): return category
        }
    }

    // CHOICE: the tips walk the answer themselves, because what they read of a
    // verdict is its picks against its right keys, not only its category and
    // whether it was right.
    /// The wrong verdicts of an answer, in card order: one for each wrong parse
    /// row, or one for the whole question. Empty for a right answer.
    ///
    ///     تَنْصُرُ, wrong on Tense and on Who the doer can be   →   the tense row's, then the doer row's
    ///
    /// Used by: Tip.forEachMissedRow(of:), Tip.shown(for:); the app's confusion pairs.
    public static func all(in answer: Answer) -> [Confusion] {
        let question = answer.question
        switch (question.response, answer.given) {
        case (.parse(let rows), .parse(let judgements)):
            return judgements.filter { !$0.isCorrect }.map { judgement in
                guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                    preconditionFailure("the answer judges a \(judgement.axis) row its question does not have")
                }
                return .keys(category: JudgementCategory(judgement.axis),
                             picked: judgement.picked, wanted: row.correctKeys)
            }
        case (.choice(_, let options), .choice(let picked)):
            if answer.isCorrect { return [] }
            return [.keys(category: wholeQuestionCategory(of: question),
                          picked: picked, wanted: options.filter(\.isCorrect).map(\.key))]
        case (.typed(let acceptedWord), .typed(let text, let divergeAt)):
            if answer.isCorrect { return [] }
            return [.typed(category: wholeQuestionCategory(of: question),
                           text: text, acceptedWord: acceptedWord, divergeAt: divergeAt)]
        case (.parse, _), (.choice, _), (.typed, _):
            preconditionFailure("an answer is given in its question's response mode, and \(question.category)'s was not")
        }
    }

    /// The category a choice or typed question's one verdict counts in.
    ///
    /// Used by: all(in:).
    private static func wholeQuestionCategory(of question: Question) -> JudgementCategory {
        guard let category = JudgementCategory(question.category) else {
            preconditionFailure("a parse card is judged row by row, never as one choice or typed answer")
        }
        return category
    }
}
