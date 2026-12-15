// A quiz question as a report carries it: the quiz, what the card showed, and the answer once checked.

/// A question as the student saw it, as display text. Before Check there is no answer.
///
///     quiz "Break down the word" · card word تَنْصُرُ · answer nil
///     quiz "Match the meaning" · card described "“she will not be helped”" · answer choice(…)
///
/// Used by: ReportSubject.question; QuizModel.reportedQuestion builds it; ReportWording
/// writes it out.
struct ReportedQuestion: Equatable {
    /// The quiz type's name: "Break down the word".
    let quizName: String
    let card: ReportedCard
    /// Nil until the question is checked.
    let answer: ReportedAnswer?
}

/// What the prompt card showed.
///
/// Used by: ReportedQuestion.
enum ReportedCard: Equatable {
    /// The card shows the word itself: تَنْصُرُ.
    case word(String)
    // The word is the answer here, so a report sent before Check must not name it.
    /// The card describes the word: a meaning, a verb and the noun wanted, or a root
    /// and the cell wanted, written on one line.
    case described(String)
}

/// The answer as the app graded it: what was given beside what is right, each named as
/// the app names it. The verdicts are the grader's.
///
///     choice   right false · picked [doer noun (ism fāʿil)] · right [done-to noun (ism mafʿūl)]
///     typed    right false · typed يَنْصُ · accepted يَنْصُرُ
///     parse    rows [Form: Form I ✓, Pronoun: picked [she], right [you (m)] ✕]
///
/// Used by: ReportedQuestion.answer; ReportWording.details(of:).
enum ReportedAnswer: Equatable {
    case choice(isCorrect: Bool, picked: [String], right: [String])
    case typed(isCorrect: Bool, text: String, accepted: String)
    /// Every row the card asked, in card order.
    case parse(isCorrect: Bool, rows: [ReportedParseRow])
}

/// One parse row as answered.
///
/// Used by: ReportedAnswer.parse.
struct ReportedParseRow: Equatable {
    /// The row's name: "Pronoun".
    let name: String
    let isCorrect: Bool
    let picked: [String]
    let right: [String]
}
