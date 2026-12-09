// One question exactly as it was asked: its kind, its word, what it showed, how it is answered.

// CHOICE: a question saves only what was drawn or made. The ask, the hints and
// every chip, row and pill label follow from an id, and are the glossary's.
/// One question, exactly as asked. An answer saves it whole, so the options it
/// offered, in their order, can be shown again.
///
///     category  parse
///     wordSpec  نصر · Form I · present active marfūʿ · 3fs
///     prompt    word(تَنْصُرُ, "to help")
///     response  parse: form · tense · mood · voice · doer
///     feedback  two readings, the word, its facts and notes
///
/// The word itself has no field. It is wherever the question put it: on the
/// prompt when it is shown, in the response when it is the answer.
///
/// Only SarfQuiz makes one: its builders.
///
/// Used by: the builders (make it), the quiz run, grade(), Answer, the Quiz
/// screen, Results, the saved answers.
public struct Question: Hashable, Sendable, Codable {
    public let category: QuestionCategory

    // CHOICE: named after its type.
    /// The word that was drawn. On a parse card it is the cell drawn, not every
    /// reading its spelling admits; those are the right chips.
    public let wordSpec: WordSpec

    public let prompt: Prompt
    public let response: Response
    public let feedback: Feedback

    // CHOICE: internal, so only SarfQuiz's builders make a question.
    // FUTURE FIX, decoding refuses a mismatched saved record: a saved question whose
    // category, prompt kind and response mode don't go together, or with a choice or
    // row that has no right option, is read back without complaint; decoding should
    // refuse it.
    init(category: QuestionCategory, wordSpec: WordSpec, prompt: Prompt, response: Response, feedback: Feedback) {
        self.category = category
        self.wordSpec = wordSpec
        self.prompt = prompt
        self.response = response
        self.feedback = feedback
    }

    // CHOICE: read off the category, not saved.
    /// The quiz type this question is asked in.
    ///
    /// Used by: the saved answers' index (its quiz type column), which keeps
    /// reading and writing apart in every stat.
    public var quizType: QuizType { category.quizType }
}
