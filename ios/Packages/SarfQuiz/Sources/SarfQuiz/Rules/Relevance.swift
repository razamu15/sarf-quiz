// What a pool is worth asking: the live parse rows or kinds of question, and the retired ones with why.

/// What a session asks, decided from what its pool holds, not from what was
/// ticked: a row whose answer is the same for every word is retired.
///
///     sound verbs · I, II, X · madi, mudari · malum · raf, as a parse session
///       live     form · tense · doer
///       retired  mood   "iʿrāb needs the muḍāriʿ in more than one state"
///                voice  "only one voice reachable"
///
/// It decides and builds nothing.
///
/// Used by: dispatch (which rows or kinds to build), the setup bar (its ticks,
/// its retired lines and its count), the quiz run (asks again when it drops a
/// row).
public enum Relevance: Hashable, Sendable {
    /// A parse session: the rows every card asks, in card order.
    case parseCard(live: [ParseAxisRule], retired: [RetiredRule])
    /// Any other session: the kinds of question it mixes.
    case questionKinds(live: [QuestionRule], retired: [RetiredRule])
}

// CHOICE: the setup bar reads one shape whatever the quiz type: a category to
// name, and a reason for each one retired.
extension Relevance {
    /// What is asked, as the categories the setup bar ticks.
    ///
    /// Used by: the setup bar ("✓ Form ✓ Tense ✓ Who the doer can be").
    public var liveCategories: [JudgementCategory] {
        switch self {
        case .parseCard(let live, _):     return live.map(\.judgementCategory)
        case .questionKinds(let live, _): return live.map(\.judgementCategory)
        }
    }

    /// What is not asked, and why.
    ///
    /// Used by: the setup bar ("Voice — only one voice reachable"), the quiz bar
    /// (a row dropped for the session).
    public var retired: [RetiredRule] {
        switch self {
        case .parseCard(_, let retired):     return retired
        case .questionKinds(_, let retired): return retired
        }
    }
}
