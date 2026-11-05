// The kinds of question outside the parse card as rules: when each is worth asking.

/// One kind of question a produce, derived-noun or meaning session can ask, and
/// when it is live. A parse session asks the parse rows instead.
///
///     derivedForm   live while the nouns come from two forms
///     produce       always
///
/// Its label is the glossary's, by its category. Which builder makes it is
/// dispatch's choice, not the rule's.
///
/// Used by: relevance (which kinds a pool asks), dispatch (it picks a live
/// kind), the setup bar (through relevance).
public struct QuestionRule: Hashable, Sendable {
    public let category: QuestionCategory
    public let liveRule: LiveRule

    /// The category this kind's verdicts count in. The setup bar, Results and
    /// Home name the kind by it.
    ///
    /// Used by: relevance (the setup bar's ticks and retired lines).
    public var judgementCategory: JudgementCategory {
        // CHOICE: a question rule for parse is a mistake in the table below, so
        // it stops here. A parse card is judged row by row, by its parse rows.
        guard let judgementCategory = JudgementCategory(category) else {
            preconditionFailure("a parse card has parse rows, not a question rule")
        }
        return judgementCategory
    }
}

extension QuestionRule {
    // CHOICE: a rule decides only. It carries no builder.
    /// The five kinds, in the order a session's kinds are listed.
    ///
    /// Used by: relevance (the kinds of the session's quiz type).
    public static let all: [QuestionRule] = [
        QuestionRule(
            category: .derivedPick,
            liveRule: .whileDerivedNounsVary(.derivedNounTypes, reason: "nothing to choose between")),
        QuestionRule(
            category: .derivedKind,
            liveRule: .whileDerivedNounsVary(.derivedNounTypes, reason: "only one kind of derivative in scope")),
        QuestionRule(
            category: .derivedForm,
            liveRule: .whileDerivedNounsVary(.forms, reason: "only one form selected")),
        // Writing a fully vowelled word is never a free point.
        QuestionRule(category: .produce, liveRule: .always),
        // Nor is picking one word out of four near misses from the same root.
        QuestionRule(category: .fromMeaning, liveRule: .always),
    ]
}
