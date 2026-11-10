// grade() stops the app on a submission the screen can't send: another mode, a pick never offered, a blank row or question, two picks where one is asked, a blank word.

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

    /// The sample card's form row offers I, III and VIII, not X. Every other row
    /// is answered right.
    @Test func aChipTheRowNeverOfferedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            var picked = rightPicks(for: try #require(parseRows(of: card)))
            picked[.form] = [.form(.x)]
            _ = grade(card, .parse(picked: picked), answeredAt: Date())
        }
        #expect(standardError(result).contains("picked keys that were not offered"))
    }

    /// The sample card without its form row, answered right and with a form.
    @Test func aPickForARowTheCardDoesntAskStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            let rows = try #require(parseRows(of: card)).filter { $0.axis != .form }
            let noFormRow = Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                                     response: .parse(rows: rows), feedback: card.feedback)
            var picked = rightPicks(for: rows)
            picked[.form] = [.form(.i)]
            _ = grade(noFormRow, .parse(picked: picked), answeredAt: Date())
        }
        #expect(standardError(result).contains("picks for rows the card doesn't ask: [\"form\"]"))
    }

    // MARK: What Check keeps the screen from sending

    /// The sample card answered right, but with no entry for the doer row.
    @Test func aRowLeftOutStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            var picked = rightPicks(for: try #require(parseRows(of: card)))
            picked[.doer] = nil
            _ = grade(card, .parse(picked: picked), answeredAt: Date())
        }
        #expect(standardError(result).contains("the doer row was left blank"))
    }

    /// The same, with the doer row's entry there and nothing in it.
    @Test func aRowPickedEmptyStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            var picked = rightPicks(for: try #require(parseRows(of: card)))
            picked[.doer] = []
            _ = grade(card, .parse(picked: picked), answeredAt: Date())
        }
        #expect(standardError(result).contains("the doer row was left blank"))
    }

    /// The tense row takes one pick. The sample card answered right, but with
    /// māḍī and muḍāriʿ both picked there.
    @Test func twoPicksOnAOnePickRowStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let card = try QuestionSamples.parseCard()
            var picked = rightPicks(for: try #require(parseRows(of: card)))
            picked[.tense] = [.tense(.madi), .tense(.mudari)]
            _ = grade(card, .parse(picked: picked), answeredAt: Date())
        }
        #expect(standardError(result).contains("the tense row takes one pick, not 2"))
    }

    /// The noun-type sample takes one pick: ism fāʿil and maṣdar both.
    @Test func twoPicksOnAOnePickQuestionStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.derivedKind(),
                      .choice(picked: [.derivedNounType(.ismFail), .derivedNounType(.masdar)]), answeredAt: Date())
        }
        #expect(standardError(result).contains("the question takes one pick, not 2"))
    }

    @Test func aChoiceWithNothingPickedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.derivedKind(), .choice(picked: []), answeredAt: Date())
        }
        #expect(standardError(result).contains("the question was left blank"))
    }

    /// Space and a newline, nothing else.
    @Test func aWordOfOnlySpaceStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = grade(try QuestionSamples.produce(), .typed(text: " \n "), answeredAt: Date())
        }
        #expect(standardError(result).contains("the typed word is blank"))
    }
}

#endif
