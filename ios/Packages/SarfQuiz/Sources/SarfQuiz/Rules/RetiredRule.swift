// One parse row or kind of question a session will not ask, and why.

/// A row or kind that is not asked, named by the category its verdicts would
/// count in.
///
///     voice   fewerThanTwoAnswers("only one voice reachable")
///
/// Used by: Relevance, the setup bar and the quiz bar (each prints the label,
/// then the reason).
public struct RetiredRule: Hashable, Sendable {
    public let judgementCategory: JudgementCategory
    public let reason: RetirementReason
}
