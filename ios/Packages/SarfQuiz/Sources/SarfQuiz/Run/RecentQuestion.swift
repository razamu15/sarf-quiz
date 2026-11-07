// One question the stream asked lately, as what makes another question the same one.

// CHOICE: the same question is the same kind of question about the same word,
// drawn from the same cell: its category and its WordSpec.
// ACCEPTED TRADE-OFF: a spelling that is two cells is two questions, so تَنْصُرُ
// drawn as she and then as you (m) can come back within 30.
/// What makes two questions the same, for the rule that no question comes back
/// within the last 30 asked: its kind, and the word it is about.
///
///     parse         نصر · Form I · present active marfūʿ · 3fs
///     derivedKind   خرج · Form X · ism mafʿūl
///     derivedForm   خرج · Form X · ism mafʿūl     another question on the same noun
///
/// Used by: QuestionStream (its recent questions).
struct RecentQuestion: Hashable, Sendable {
    let category: QuestionCategory
    let wordSpec: WordSpec

    /// The question as the stream remembers it.
    ///
    /// Used by: QuestionStream, for each question it hands out.
    init(_ question: Question) {
        category = question.category
        wordSpec = question.wordSpec
    }
}
