// What is open over the quiz, and what is left of it once the table goes back down.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct QuizPopUpTests {
    private func peek() throws -> QuizPeekModel {
        try FullTableCards.peek(try QuizModelQuestions.taNsuru())
    }

    @Test func aCardAloneHasNoTable() {
        let popUp = QuizPopUp.whyCard(.doer)
        #expect(popUp.whyAxis == .doer)
        #expect(popUp.tableOverTheCard == nil)
    }

    /// The table opened from a card keeps the card, and goes back to it.
    @Test func theTableOverACardGoesBackToTheCard() throws {
        let popUp = QuizPopUp.tableOverWhyCard(.gender, try peek())
        #expect(popUp.whyAxis == .gender)
        #expect(popUp.tableOverTheCard?.citation == "نَصَرَ يَنْصُرُ")
        let left = try #require(popUp.withoutTheTable)
        #expect(left.whyAxis == .gender)
        #expect(left.tableOverTheCard == nil)
    }

    /// The sheet's own table stands over no card, and goes back to the question.
    @Test func theSheetsTableGoesBackToTheQuestion() throws {
        let popUp = QuizPopUp.table(try peek())
        #expect(popUp.whyAxis == nil)
        #expect(popUp.tableOverTheCard == nil)
        #expect(popUp.withoutTheTable == nil)
    }
}
