// What one right-or-wrong verdict counts toward: a row of a parse card, or a whole question.

// CHOICE: one flat enum over the axes' and the categories' own ids, not a nested
// axis-or-question enum, so the saved column is one plain id.
/// The category one verdict is counted in. A parse card has a verdict per row,
/// and each counts as its axis. Every other question has one verdict, and it
/// counts as the question's category. So there is no `parse` here.
///
///     تَنْصُرُ on a parse card     five verdicts    form · tense · mood · voice · doer
///     its doer asked in three    seven verdicts   form · tense · mood · voice · gender · person · number
///     نَاصِر, which derivative?    one verdict      derivedKind
///
/// The raw values are the axes' and the categories' own.
///
/// Used by: the saved answers' index (the stats bucket), the tips (which verdict
/// a tip is about), Results' By question, Home's weakest question.
public enum JudgementCategory: String, CaseIterable, Codable, Sendable {
    case form, tense, mood, voice, doer, gender, person, number
    case derivedPick, derivedKind, derivedForm, produce, fromMeaning

    /// A parse row's verdict counts as its axis.
    ///
    /// Used by: an answer's verdicts, one per parse row, and through them the
    /// saved answers' index, the tips and Results' By question.
    public init(_ axis: ParseAxis) {
        switch axis {
        case .form:   self = .form
        case .tense:  self = .tense
        case .mood:   self = .mood
        case .voice:  self = .voice
        case .doer:   self = .doer
        case .gender: self = .gender
        case .person: self = .person
        case .number: self = .number
        }
    }

    /// A whole question's verdict counts as its category. Nil for `parse`, which
    /// is judged row by row.
    ///
    /// Used by: an answer's verdicts, one for a whole question, and through them
    /// the saved answers' index, the tips and Results' By question.
    public init?(_ category: QuestionCategory) {
        switch category {
        case .parse:       return nil
        case .derivedPick: self = .derivedPick
        case .derivedKind: self = .derivedKind
        case .derivedForm: self = .derivedForm
        case .produce:     self = .produce
        case .fromMeaning: self = .fromMeaning
        }
    }

    /// The kind of question this verdict comes from: every parse row's is the
    /// parse card. Its quiz type is the question's.
    ///
    ///     voice     parse         identify
    ///     produce   produce       produce
    ///
    /// Used by: the weak-spot drill (its quiz type).
    public var questionCategory: QuestionCategory {
        switch self {
        case .form, .tense, .mood, .voice, .doer, .gender, .person, .number: return .parse
        case .derivedPick: return .derivedPick
        case .derivedKind: return .derivedKind
        case .derivedForm: return .derivedForm
        case .produce:     return .produce
        case .fromMeaning: return .fromMeaning
        }
    }
}
