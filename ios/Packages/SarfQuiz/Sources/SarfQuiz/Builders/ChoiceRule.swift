// How each kind of choice question offers its options: one pick or several, and how many wrong ones.

// CHOICE: each choice kind declares its rule here, as each parse row does on
// ParseAxisRule, so neither the pick nor the count is worked out from what one
// question happens to hold. A builder reads its kind's row by name, so a rule
// carries no category.
/// How one kind of choice question offers its options: whether a tap answers it,
/// and how many wrong options it shows beside the right one. One row per kind,
/// named after it:
///
///     derivedPick   one   2 or 3 wrong   the verb's other nouns, then the same noun from its other forms
///     derivedKind   one   1 to 4 wrong   the noun types it isn't, of the ones its form has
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
    /// One pick or several. The question's `Response.choice` carries it.
    let selectionRule: SelectionRule

    /// The fewest wrong options the kind can be asked with, and the most it
    /// shows.
    let wrongOptionRange: ClosedRange<Int>
}

extension ChoiceRule {
    static let derivedPick = ChoiceRule(selectionRule: .one, wrongOptionRange: 2...3)

    // The other four of Form I's five noun types, or the other two of another form's three.
    // One fewer for a noun spelt as two types: مُشْتَقّ leaves only the maṣdar.
    static let derivedKind = ChoiceRule(selectionRule: .one, wrongOptionRange: 1...4)

    static let derivedForm = ChoiceRule(selectionRule: .one, wrongOptionRange: 2...3)

    static let fromMeaning = ChoiceRule(selectionRule: .one, wrongOptionRange: 2...3)
}
