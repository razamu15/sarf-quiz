// What a stream remembers between questions, by name, and its two numbers, from quiz-run.js.

import Testing
@testable import SarfQuiz

@Suite("Question streams")
struct QuestionStreamTests {
    /// Every stored field, read back by name: a rename stops the tests building.
    @Test func aStreamKeepsWhatItWasMadeWith() throws {
        let recent = [RecentQuestion(try QuestionSamples.parseCard()), RecentQuestion(try QuestionSamples.produce())]
        var source = SteppingRandomSource()
        let firstNumber = source.next()
        var stream = QuestionStream(droppedForSession: [.voice], recentQuestions: recent,
                                    random: SteppingRandomSource())
        #expect(stream.droppedForSession == [.voice])
        #expect(stream.recentQuestions == recent)
        #expect(stream.random.next() == firstNumber)
    }

    /// No question comes back within the last 30 asked (`quiz-run.js:44`, `questions.md:194`).
    @Test func aQuestionMustDifferFromTheLastThirty() {
        #expect(QuestionStream.recentQuestionLimit == 30)
    }

    /// 250 draws in a row with nothing new and the pool counts as dry (`quiz-run.js:35`).
    @Test func twoHundredAndFiftyFailuresInARowMeanTheEnd() {
        #expect(QuestionStream.failuresBeforeGivingUp == 250)
    }

    /// A stream holds values only, so its drawing could leave the main thread.
    @Test func aStreamIsSendable() {
        let _: any Sendable.Type = QuestionStream.self
    }
}
