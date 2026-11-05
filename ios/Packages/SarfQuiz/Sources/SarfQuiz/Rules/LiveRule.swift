// When a parse row or a kind of question is worth asking, and what it says when it isn't.

// CHOICE: the rule is data, a fact to count and a sentence, not a closure over
// the pool.
/// When a parse row or a kind of question is live. A question whose answer is
/// the same for every word in the pool is a free point, so it is retired.
///
///     always                                              Write the word
///     whileChartCellsVary(.voices, "only one voice reachable")     Voice
///     whileDerivedNounsVary(.forms, "only one form selected")      Which form it is from
///
/// The reason is printed as it is, after the row's label, when the row is
/// retired. It says what to widen to get it back.
///
/// Used by: ParseAxisRule, QuestionRule, relevance.
public enum LiveRule: Hashable, Sendable {
    /// Never retired.
    case always
    /// Live while the pool's chart cells take two or more values of the fact.
    case whileChartCellsVary(ChartCellFact, reason: String)
    /// Live while the pool's derived nouns take two or more values of the fact.
    case whileDerivedNounsVary(DerivedNounFact, reason: String)
}
