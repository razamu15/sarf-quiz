// An answer's wrong verdicts as the tips read them: one per wrong parse row in card order, or the whole question's.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

@Suite("Confusions")
struct ConfusionTests {
    /// Each wrong row, in card order, with what was picked and the row's right
    /// chips. The right rows have none.
    @Test func aParseAnswerHasOneForEachWrongRowInCardOrder() throws {
        let answer = Self.answer(try Samples.parseCard(), .parse(rows: [
            AxisJudgement(axis: .form, picked: [.form(.i)], isCorrect: true),
            AxisJudgement(axis: .tense, picked: [.tense(.madi)], isCorrect: false),
            AxisJudgement(axis: .mood, picked: [.irabState(.raf)], isCorrect: true),
            AxisJudgement(axis: .voice, picked: [.voice(.malum)], isCorrect: true),
            AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false),
        ]), isCorrect: false)
        #expect(Confusion.all(in: answer) == [
            .keys(category: .tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)]),
            .keys(category: .doer, picked: [.pronounSlot(.p3fs)], wanted: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]),
        ])
    }

    /// A row left blank is a wrong row that picked nothing.
    @Test func aBlankRowPickedNothing() throws {
        let answer = Self.answer(try Samples.parseCard(), .parse(rows: [
            AxisJudgement(axis: .voice, picked: [], isCorrect: false),
        ]), isCorrect: false)
        #expect(Confusion.all(in: answer) == [.keys(category: .voice, picked: [], wanted: [.voice(.malum)])])
    }

    @Test func aWrongChoiceIsTheWholeQuestionsInItsCategory() throws {
        let answer = Self.answer(try Samples.derivedPick(), .choice(picked: [.word("مُسْتَخْرِج")]), isCorrect: false)
        #expect(Confusion.all(in: answer) == [
            .keys(category: .derivedPick, picked: [.word("مُسْتَخْرِج")], wanted: [.word("مُسْتَخْرَج")]),
        ])
    }

    @Test func aWrongTypedAnswerKeepsWhereItDiverged() throws {
        let answer = Self.answer(try Samples.produce(), .typed(text: "يَنْصُرُ", divergeAt: 3), isCorrect: false)
        #expect(Confusion.all(in: answer) == [
            .typed(category: .produce, text: "يَنْصُرُ", acceptedWord: "يَنْصُرَ", divergeAt: 3),
        ])
    }

    /// A right answer has no wrong verdict, in any mode.
    @Test func aRightAnswerHasNone() throws {
        let card = try Samples.parseCard()
        guard case .parse(let rows) = card.response else { preconditionFailure("not a parse card") }
        let rightCard = Self.answer(card, .parse(rows: rows.map {
            AxisJudgement(axis: $0.axis, picked: $0.correctKeys, isCorrect: true)
        }), isCorrect: true)
        #expect(Confusion.all(in: rightCard).isEmpty)
        let rightChoice = Self.answer(try Samples.derivedKind(), .choice(picked: [.derivedNounType(.ismFail)]),
                                      isCorrect: true)
        #expect(Confusion.all(in: rightChoice).isEmpty)
        let rightTyped = Self.answer(try Samples.produce(), .typed(text: "يَنْصُرَ", divergeAt: nil), isCorrect: true)
        #expect(Confusion.all(in: rightTyped).isEmpty)
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// An answer given in another mode than its question's is not grade()'s, and
    /// stops rather than being read as some other answer.
    @Test func anAnswerInAnotherModeStops() async {
        await #expect(processExitsWith: .failure) {
            let answer = Self.answer(try Samples.produce(), .choice(picked: [.word("يَنْصُرَ")]), isCorrect: false)
            _ = Confusion.all(in: answer)
        }
    }

    /// A row judged that the card never asked stops.
    @Test func aRowTheCardDoesNotHaveStops() async {
        await #expect(processExitsWith: .failure) {
            let card = Question(category: .parse, wordSpec: try Samples.parseCard().wordSpec,
                                prompt: .word(text: "تَنْصُرُ", gloss: "to help"), response: .parse(rows: []),
                                feedback: Feedback(readings: [], word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ", facts: [], notes: []))
            let answer = Self.answer(card, .parse(rows: [AxisJudgement(axis: .voice, picked: [], isCorrect: false)]),
                                     isCorrect: false)
            _ = Confusion.all(in: answer)
        }
    }
    #endif

    /// Used by: the tests above.
    private static func answer(_ question: Question, _ given: GivenAnswer, isCorrect: Bool) -> Answer {
        Answer(question: question, given: given, isCorrect: isCorrect, answeredAt: Date(timeIntervalSince1970: 0))
    }
}
