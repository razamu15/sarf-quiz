// A run's score: words right out of words answered, and the ones wrong read off them.

import Testing
@testable import SarfQuiz

@Suite("Quiz scores")
struct QuizScoreTests {
    /// Both stored fields, read back by name.
    @Test func aScoreKeepsWhatItWasMadeWith() {
        let score = QuizScore(correct: 7, answered: 10)
        #expect(score.correct == 7)
        #expect(score.answered == 10)
    }

    /// The wrong ones are the answered ones that were not right: ✓ 7 ✕ 3.
    @Test func theWrongAreTheRest() {
        #expect(QuizScore(correct: 7, answered: 10).wrong == 3)
        #expect(QuizScore(correct: 0, answered: 0).wrong == 0)
    }

    /// A score can be handed back from wherever it was counted.
    @Test func aScoreIsSendable() {
        let _: any Sendable.Type = QuizScore.self
    }
}
