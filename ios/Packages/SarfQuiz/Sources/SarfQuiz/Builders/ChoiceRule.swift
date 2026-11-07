// How each kind of choice question offers its options: one pick or several, and how many wrong ones.

// CHOICE: each choice kind declares its rule here, as each parse row does on
// ParseAxisRule, so neither the pick nor the count is worked out from what one
// question happens to hold.
/// How one kind of choice question offers its options: whether a tap answers it,
/// and how many wrong options it shows beside the right one.
///
///     derivedPick   one   2 or 3 wrong   the verb's other nouns, then the same noun from its other forms
///     derivedKind   one   2 wrong        the other two noun types
///     derivedForm   one   2 or 3 wrong   other forms that write a different word
///     fromMeaning   one   2 or 3 wrong   other cells of the same root, each read differently
///
/// A builder that finds fewer wrong options than the fewest makes no question
/// from that word. Write the word has no options, and the parse card's rows
/// are ParseAxisRule's.
///
/// Used by: the four choice builders (how many wrong options to look for, and
/// the fewest they can ask with), their tests (each question carries its kind's
/// selection rule).
struct ChoiceRule: Hashable, Sendable {
    let category: QuestionCategory

    /// One pick or several. The question's `Response.choice` carries it.
    let selectionRule: SelectionRule

    /// The fewest wrong options the kind can be asked with, and the most it
    /// shows.
    let wrongOptionCount: ClosedRange<Int>
}

extension ChoiceRule {
    static let derivedPick = ChoiceRule(category: .derivedPick, selectionRule: .one, wrongOptionCount: 2...3)

    // Always the other two of the three noun types.
    static let derivedKind = ChoiceRule(category: .derivedKind, selectionRule: .one, wrongOptionCount: 2...2)

    static let derivedForm = ChoiceRule(category: .derivedForm, selectionRule: .one, wrongOptionCount: 2...3)

    static let fromMeaning = ChoiceRule(category: .fromMeaning, selectionRule: .one, wrongOptionCount: 2...3)
}
