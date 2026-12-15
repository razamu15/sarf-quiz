// Which rows of the parse card ask about the word's pronoun, the ones the full table answers.

import SarfQuiz

extension ParseAxis {
    /// Whether the row asks who the word is for: the pronoun itself, or its gender, person or
    /// number. The full table has a cell for each pronoun, so it answers a miss in these. It
    /// holds one form, tense, iʿrāb and voice, so it says nothing of a wrong pick in those.
    ///
    ///     تَنْصُرُ, Pronoun missed   the table outlines هِيَ and أَنْتَ
    ///     تَنْصُرُ, Tense missed     the table holds no past
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:), for which cards open the table.
    var asksAboutThePronoun: Bool {
        switch self {
        case .form:   false
        case .tense:  false
        case .mood:   false
        case .voice:  false
        case .doer:   true
        case .gender: true
        case .person: true
        case .number: true
        }
    }
}
