// What Results writes that the glossary doesn't: the setup label for every kind of session, the score, and each way out's button.

@testable import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Results' wording")
struct ResultsWordingTests {
    /// The model of a run with one right parse card, started as `sessionKind`.
    private func model(as sessionKind: SessionKind, quizType: QuizType = .identify) throws -> ResultsModel {
        let answer = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard())
        let run = try ResultsAnswers.finishedRun(of: [answer], quizType: quizType, as: sessionKind)
        return ResultsModel(finished: run, readDayStreak: { 0 })
    }

    /// The setup label names what started the session, then its quiz type.
    @Test func theSetupLabelNamesTheKindThenTheQuizType() throws {
        #expect(try model(as: .preset(.salim)).setupLabel == "Sound verbs · Parse the word")
        #expect(try model(as: .preset(.mutall)).setupLabel == "Weak verbs · Parse the word")
        #expect(try model(as: .preset(.mazeed)).setupLabel == "Mazīd fīhi · Parse the word")
        #expect(try model(as: .custom, quizType: .produce).setupLabel == "Custom setup · Write the word")
        #expect(try model(as: .endless, quizType: .derived).setupLabel == "Endless · Derived nouns")
        #expect(try model(as: .replay, quizType: .fromMeaning).setupLabel == "Same setup again · Match the meaning")
        #expect(try model(as: .drillTheMisses).setupLabel == "Your misses again · Parse the word")
    }

    /// The score is a plain fraction of words.
    @Test func theScoreIsAPlainFraction() throws {
        let card = try ResultsAnswers.taNsuruCard()
        let answers = [ResultsAnswers.parse(card), ResultsAnswers.parse(card, wrong: [.doer]),
                       ResultsAnswers.parse(card)]
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: .identify), readDayStreak: { 0 })
        #expect(model.scoreFraction == "2 / 3")
    }

    /// Drill these again counts what it asks; one miss reads as one.
    @Test func eachWayOutHasItsButton() throws {
        let card = try ResultsAnswers.taNsuruCard()
        #expect(ResultsModel.Exit.drillTheMisses([card, card, card]).label == "Drill these 3 again")
        #expect(ResultsModel.Exit.drillTheMisses([card, card]).label == "Drill these 2 again")
        #expect(ResultsModel.Exit.drillTheMisses([card]).label == "Drill this one again")
        #expect(ResultsModel.Exit.sameSetupAgain.label == "Same setup again")
        #expect(ResultsModel.Exit.done.label == "Done")
    }
}
