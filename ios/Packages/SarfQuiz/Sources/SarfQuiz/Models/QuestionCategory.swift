// The six kinds of question the quiz asks; each one's id is saved with every answer.

// CHOICE: a typed id, saved as the rule's own id string.
/// The six kinds of question. Each is the rule that built the question, and
/// belongs to one quiz type.
///
///     parse         one word, every axis named at once        identify
///     derivedPick   pick the derived noun a verb makes        derived
///     derivedKind   which derived noun a word is              derived
///     derivedForm   which form a derived noun comes from      derived
///     produce       write the verb                            produce
///     fromMeaning   pick the verb an English reading says     fromMeaning
///
/// The raw values are saved with every answer, so a case can be renamed but its
/// raw value can't. The names students see are in the glossary.
///
/// Used by: Question (what was asked), the question rules (one row each), the
/// glossary (each one's label and ask), JudgementCategory.
public enum QuestionCategory: String, CaseIterable, Codable, Sendable {
    case parse, derivedPick, derivedKind, derivedForm, produce, fromMeaning

    // CHOICE: worked out here, never saved beside the category: each rule is in
    // exactly one quiz type.
    /// The quiz type a session asks this kind of question in.
    ///
    /// Used by: Question.quizType, and through it the saved answers' index;
    /// relevance (`Relevance(of:droppedForSession:)`), for the kinds a session asks.
    public var quizType: QuizType {
        switch self {
        case .parse:                                   return .identify
        case .derivedPick, .derivedKind, .derivedForm: return .derived
        case .produce:                                 return .produce
        case .fromMeaning:                             return .fromMeaning
        }
    }
}
