// grade() stops the app on a programming error: a submission in another mode, or a pick the question never offered.

import Foundation
import Testing
@testable import SarfQuiz

// The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
#if os(macOS)

@Suite("Grading stops on a programming error")
struct GradingStopTests {
    @Test func aChoiceQuestionAnsweredByTypingStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.derivedKind(), .typed(text: "اسْم فَاعِل"), answeredAt: Date())
        }
        #expect(standardError(result).contains("a choice question is answered by picking"))
    }

    @Test func aTypedQuestionAnsweredWithChipsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.produce(), .parse(picked: [.tense: [.tense(.mudari)]]), answeredAt: Date())
        }
        #expect(standardError(result).contains("a typed question is answered by typing"))
    }

    @Test func aParseCardAnsweredWithOnePickStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.parseCard(), .choice(picked: [.tense(.mudari)]), answeredAt: Date())
        }
        #expect(standardError(result).contains("a parse card is answered row by row"))
    }

    /// The meaning sample never offered يُنْصَرُ.
    @Test func aPickTheChoiceNeverOfferedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.fromMeaning(), .choice(picked: [.word("يُنْصَرُ")]), answeredAt: Date())
        }
        #expect(standardError(result).contains("picked keys that were not offered"))
    }

    /// The sample card's form row offers I, III and VIII, not X.
    @Test func aChipTheRowNeverOfferedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.parseCard(), .parse(picked: [.form: [.form(.x)]]), answeredAt: Date())
        }
        #expect(standardError(result).contains("picked keys that were not offered"))
    }

    /// The sample card without its form row, answered with a form.
    @Test func aPickForARowTheCardDoesntAskStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            guard case .parse(let rows) = card.response else { return }
            let noFormRow = Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                                     response: .parse(rows: rows.filter { $0.axis != .form }), feedback: card.feedback)
            _ = grade(noFormRow, .parse(picked: [.form: [.form(.i)]]), answeredAt: Date())
        }
        #expect(standardError(result).contains("picks for rows the card doesn't ask: [\"form\"]"))
    }
}

#endif
