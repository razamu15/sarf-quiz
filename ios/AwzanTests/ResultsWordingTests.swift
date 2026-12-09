// What Results writes that the glossary doesn't: the setup label for every kind of session, the score, the misses heading, the streak line, and each way out's button.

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
        return ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 })
    }

    /// The setup label names what started the session, then its quiz type.
    @Test func theSetupLabelNamesTheKindThenTheQuizType() throws {
        #expect(try model(as: .preset(.salim)).setupLabel == "Sound verbs · Break down the word")
        #expect(try model(as: .preset(.mutall)).setupLabel == "Weak verbs · Break down the word")
        #expect(try model(as: .preset(.mazeed)).setupLabel == "Mazīd fīhi · Break down the word")
        #expect(try model(as: .custom, quizType: .produce).setupLabel == "Custom setup · Write the word")
        #expect(try model(as: .endless, quizType: .derived).setupLabel == "Endless · Derived nouns")
        #expect(try model(as: .replay, quizType: .fromMeaning).setupLabel == "Same setup again · Match the meaning")
        #expect(try model(as: .drillTheMisses).setupLabel == "Your misses again · Break down the word")
        #expect(try model(as: .drillTheWeakSpot).setupLabel == "Weak spot drill · Break down the word")
    }

    /// The score is a plain fraction of words.
    @Test func theScoreIsAPlainFraction() throws {
        let card = try ResultsAnswers.taNsuruCard()
        let answers = [ResultsAnswers.parse(card), ResultsAnswers.parse(card, wrong: [.doer]),
                       ResultsAnswers.parse(card)]
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: .identify), doerRowName: .pronoun, readDayStreak: { 0 })
        #expect(model.scoreFraction == "2 / 3")
    }

    /// The misses heading counts the cards in words.
    @Test func theMissesHeadingCountsInWords() throws {
        let card = try ResultsAnswers.taNsuruCard()
        let twoMissed = [ResultsAnswers.parse(card, wrong: [.doer]), ResultsAnswers.parse(card),
                         ResultsAnswers.parse(card, wrong: [.tense])]
        let two = ResultsModel(finished: try ResultsAnswers.finishedRun(of: twoMissed, quizType: .identify), doerRowName: .pronoun,
                               readDayStreak: { 0 })
        #expect(two.missesHeading == "Two to look at again")
        let oneMissed = [ResultsAnswers.parse(card, wrong: [.doer])]
        let one = ResultsModel(finished: try ResultsAnswers.finishedRun(of: oneMissed, quizType: .identify), doerRowName: .pronoun,
                               readDayStreak: { 0 })
        #expect(one.missesHeading == "One to look at again")
    }

    /// The streak line says the days in words, one in the singular; a streak of
    /// 0, or one that couldn't be read, has no line.
    @Test func theStreakLineSaysTheDaysInWords() throws {
        let run = try ResultsAnswers.finishedRun(of: [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard())],
                                                 quizType: .identify)
        #expect(ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 5 }).streakLine == "Added to your streak — five days.")
        #expect(ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 1 }).streakLine == "Added to your streak — one day.")
        #expect(ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 21 }).streakLine
                == "Added to your streak — twenty-one days.")
        #expect(ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { 0 }).streakLine == nil)
        #expect(ResultsModel(finished: run, doerRowName: .pronoun, readDayStreak: { throw StreakReadFailure() }).streakLine == nil)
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

    /// Stands in for a history store that can't be read.
    private struct StreakReadFailure: Error {}
}
