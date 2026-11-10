// Each Settings quiz length, as the plan's length it stands for.

import SarfQuiz
import Testing
@testable import Awzan

struct QuizLengthChoicePlanLengthTests {
    /// Every choice, written out: a set number of questions, or endless.
    @Test func eachChoiceIsItsPlansLength() {
        #expect(QuizLengthChoice.five.planLength == .fixed(5))
        #expect(QuizLengthChoice.ten.planLength == .fixed(10))
        #expect(QuizLengthChoice.twenty.planLength == .fixed(20))
        #expect(QuizLengthChoice.endless.planLength == .endless)
    }

    /// A set length is the choice's own number of questions.
    @Test(arguments: QuizLengthChoice.allCases)
    func aSetLengthIsTheChoicesQuestionCount(choice: QuizLengthChoice) {
        switch choice.planLength {
        case .fixed(let count): #expect(choice.questionCount == count)
        case .endless:          #expect(choice.questionCount == nil)
        }
    }
}
