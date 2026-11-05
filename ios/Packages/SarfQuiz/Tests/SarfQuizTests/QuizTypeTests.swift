// The four quiz types' ids are saved in every answer, so each is typed out here.

import Testing
@testable import SarfQuiz

@Suite("Quiz types")
struct QuizTypeTests {
    @Test func theSavedIds() {
        #expect(QuizType.identify.rawValue == "identify")
        #expect(QuizType.produce.rawValue == "produce")
        #expect(QuizType.derived.rawValue == "derived")
        #expect(QuizType.fromMeaning.rawValue == "fromMeaning")
    }

    @Test func thereAreFour() {
        #expect(QuizType.allCases.count == 4)
    }
}
