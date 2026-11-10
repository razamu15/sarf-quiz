// The Quiz model's bar: ticks and a count for a set length, the score for endless, the rows the session dropped, whether ✕ asks first, and where End quiz goes.

import Testing
@testable import Awzan
import SarfQuiz

@Suite("The Quiz model's bar") @MainActor
struct QuizModelBarTests {
    // MARK: A set length

    /// The count reads from 1 and follows the question on screen; checking moves nothing, because the ticks never
    /// say right or wrong.
    @Test func aSetLengthCountsTheQuestionOnScreen() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .fixed(5)))
        #expect(model.barProgress == .fixedLength(now: 0, total: 5, count: "1 of 5"))
        try QuizModelAnswers.wrong(model)
        #expect(model.barProgress == .fixedLength(now: 0, total: 5, count: "1 of 5"))
        model.advance()
        #expect(model.barProgress == .fixedLength(now: 1, total: 5, count: "2 of 5"))
    }

    /// The last question of a set length reads 5 of 5, and its sheet goes to Results.
    @Test func theLastQuestionReadsItsTotal() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.produce, length: .fixed(5)))
        for _ in 0..<4 {
            QuizModelAnswers.right(model)
            model.advance()
        }
        #expect(model.barProgress == .fixedLength(now: 4, total: 5, count: "5 of 5"))
        QuizModelAnswers.right(model)
        #expect(model.answerSheet?.continueStep == .seeResults)
    }

    // MARK: Endless

    /// Endless has no total: the bar counts words right and wrong as they are checked, and the next question is
    /// drawn once one is checked, so Continue goes on.
    @Test func endlessCountsRightAndWrong() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .endless))
        #expect(model.barProgress == .endless(right: 0, wrong: 0))
        QuizModelAnswers.right(model)
        #expect(model.barProgress == .endless(right: 1, wrong: 0))
        #expect(model.answerSheet?.continueStep == .nextQuestion)
        model.advance()
        try QuizModelAnswers.wrong(model)
        #expect(model.barProgress == .endless(right: 1, wrong: 1))
        model.advance()
        #expect(model.barProgress == .endless(right: 1, wrong: 1))
    }

    // MARK: A dropped row

    /// A row the session dropped is named under the bar, as the setup bar names a retired row, and no card asks it.
    @Test func aDroppedRowIsNamedAndNotAsked() throws {
        let model = QuizModel(run: try QuizModelRuns.droppingVoice(length: .fixed(5)))
        #expect(model.droppedRows == [QuizModel.DroppedRow(axis: .voice)])
        #expect(model.droppedRows.map(\.label) == ["Voice"])
        #expect(model.droppedRows.map(\.reason) == ["no word fits every row"])
        guard case .parse(let rows) = model.answerArea else {
            Issue.record("not a parse card")
            return
        }
        #expect(!rows.map(\.axis).contains(.voice))
        // The line stays for the rest of the session.
        QuizModelAnswers.right(model)
        model.advance()
        #expect(model.droppedRows.map(\.axis) == [.voice])
    }

    /// An endless run that drops a row keeps its score bar, and names the row too.
    @Test func anEndlessRunNamesItsDroppedRow() throws {
        let model = QuizModel(run: try QuizModelRuns.droppingVoice(length: .endless))
        #expect(model.barProgress == .endless(right: 0, wrong: 0))
        #expect(model.droppedRows.map(\.axis) == [.voice])
    }

    /// Two dropped rows are named in card order, Voice before the doer, whatever order they went in.
    @Test func droppedRowsAreNamedInCardOrder() throws {
        let model = QuizModel(run: try QuizModelRuns.saying(dropped: [.doer, .voice]))
        #expect(model.droppedRows.map(\.axis) == [.voice, .doer])
        #expect(model.droppedRows.map(\.label) == ["Voice", "Who the doer can be"])
    }

    /// A session that asks every row it can names none.
    @Test func aSessionThatDropsNothingNamesNothing() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .fixed(5)))
        #expect(model.droppedRows.isEmpty)
    }

    // MARK: Quitting

    /// ✕ just leaves while nothing is answered, and asks first once something is, on the next question too.
    @Test func quitAsksFirstOnceSomethingIsAnswered() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.fromMeaning, length: .fixed(5)))
        #expect(!model.quitAsksFirst)
        QuizModelAnswers.right(model)
        #expect(model.quitAsksFirst)
        // The next question is blank, but one answer is saved.
        model.advance()
        #expect(!model.isChecked)
        #expect(model.quitAsksFirst)
    }

    /// End quiz leaves straight away while nothing is answered, and goes to Results once something is, on the next
    /// question too.
    @Test func endQuizGoesToResultsOnceSomethingIsAnswered() throws {
        let model = QuizModel(run: try QuizModelRuns.drawn(.identify, length: .endless))
        #expect(model.endQuizStep == .leave)
        try QuizModelAnswers.wrong(model)
        #expect(model.endQuizStep == .seeResults)
        model.advance()
        #expect(!model.isChecked)
        #expect(model.endQuizStep == .seeResults)
    }
}
