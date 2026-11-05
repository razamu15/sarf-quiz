// How many questions a pool can give, and the unit the setup bar names.

import Testing
@testable import SarfQuiz

@Suite("Question counts")
struct QuestionCountTests {
    /// A count says what it counts: words for a parse session, questions
    /// otherwise. 141 derived nouns, three live kinds, 423 questions.
    @Test func aCountCarriesItsUnit() {
        #expect(QuestionCount.words(1400) != QuestionCount.questions(1400))
        #expect(QuestionCount.questions(423) == .questions(141 * 3))
    }
}
