// One question the stream asked lately, as what makes another question the same one: its kind and its word.

/// What makes two questions the same, for the rule that no question comes back
/// within the last 30 asked: its kind, and the word the card is about. A card
/// that shows a word is about its spelling, so a drill never shows one twice.
///
///     parse         shown تَنْصُرُ        drawn as she or as you (m), the same question
///     derivedKind   shown مُسْتَخْرَج
///     derivedForm   shown مُسْتَخْرَج     another kind on the same noun, another question
///     produce       described نصر · I · present active marfūʿ · 3fs
///
/// Used by: QuestionStream (its recent questions).
struct RecentQuestion: Hashable, Sendable {
    let category: QuestionCategory
    let cardWord: CardWord

    /// The question as the stream remembers it.
    ///
    /// Used by: QuestionStream, for each question it hands out.
    init(_ question: Question) {
        category = question.category
        switch question.prompt {
        // The card shows the word, so the same spelling from another cell reads as the same card.
        case .word(let text, _), .derivedWord(let text, _):
            cardWord = .shown(text)
        // The card shows no word to repeat: a description, a reading, or the verb a noun is asked of.
        case .spec, .meaning, .derivedRequest:
            cardWord = .described(question.wordSpec)
        }
    }
}
