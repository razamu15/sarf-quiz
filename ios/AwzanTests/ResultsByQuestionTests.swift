// Results' By question, from answers built by hand: a parse card counted once in each row, the rows worst first, and the ties.

import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Results' By question")
struct ResultsByQuestionTests {
    /// Each row as `category correct/answered`, in the model's order.
    private func rows(of answers: [Answer], quizType: QuizType) throws -> [String] {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: quizType), doerRowName: .pronoun, readDayStreak: { 0 })
        return model.byQuestion.map {
            "\($0.judgementCategory.rawValue) \($0.accuracy.correct)/\($0.accuracy.answered)"
        }
    }

    /// Two parse cards, one wrong on the doer row, one wrong on the tense and doer
    /// rows: each row counts once per card, so the doer at none of two leads the
    /// tense at one of two.
    @Test func aParseCardCountsOnceInEachRow() throws {
        let card = try ResultsAnswers.taNsuruCard()
        let answers = [ResultsAnswers.parse(card, wrong: [.doer]), ResultsAnswers.parse(card, wrong: [.doer, .tense])]
        #expect(try rows(of: answers, quizType: .identify) == ["doer 0/2", "tense 1/2"])
    }

    /// The lower share right leads, compared exactly: one of three is worse than
    /// one of two.
    @Test func theLowerShareRightLeads() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: false),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: false),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: false),
        ]
        #expect(try rows(of: answers, quizType: .derived) == ["derivedPick 1/3", "derivedKind 1/2"])
    }

    /// At the same share, the category answered more often leads: none of two is
    /// worse than none of one.
    @Test func atTheSameShareTheOneAnsweredMoreLeads() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichFormCard(), right: false),
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: false),
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: false),
        ]
        #expect(try rows(of: answers, quizType: .derived) == ["derivedKind 0/2", "derivedForm 0/1"])
    }

    /// At the same share and count, the category first in case order leads, not
    /// the one asked first.
    @Test func atATieCaseOrderDecides() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichFormCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: true),
        ]
        #expect(try rows(of: answers, quizType: .derived) == ["derivedPick 1/1", "derivedKind 1/1", "derivedForm 1/1"])
    }
}
