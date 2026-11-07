// An answer's verdicts: one per parse row, filed under its axis, or one for the whole question, filed under its category.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: the parse tests below.
private func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// Every way of answering the sample card with each row right, or wrong by its
/// first wrong chip: 32 answers.
///
/// Used by: the parse tests below.
private func everyRightOrWrongCard() throws -> [Answer] {
    let card = try Samples.parseCard()
    let rows = try #require(parseRows(of: card))
    let picksPerRow = try rows.map { row in
        [Set(row.correctKeys), [try #require(row.options.first { !$0.isCorrect }).key]]
    }
    let cards = picksPerRow.reduce(into: [[Set<OptionKey>]]([[]])) { cards, picks in
        cards = cards.flatMap { card in picks.map { card + [$0] } }
    }
    return cards.map { picks in
        grade(card, .parse(picked: Dictionary(uniqueKeysWithValues: zip(rows.map(\.axis), picks))),
              answeredAt: answeredAt)
    }
}

@Suite("An answer's verdicts")
struct AnswerVerdictsTests {
    /// One verdict per row, in card order, each under its axis with the row's
    /// own verdict, whatever the card's.
    @Test func aParseAnswerHasOneVerdictPerRow() throws {
        let answers = try everyRightOrWrongCard()
        #expect(answers.count == 32)
        for answer in answers {
            guard case .parse(let judgements) = answer.given else {
                Issue.record("a parse card gives a parse answer"); continue
            }
            #expect(answer.verdicts.map(\.category) == [.form, .tense, .mood, .voice, .doer])
            #expect(answer.verdicts.map(\.isCorrect) == judgements.map(\.isCorrect))
        }
    }

    /// Every other kind of question has one verdict, under its own category, and
    /// it is the answer's.
    @Test func everyOtherAnswerHasOneVerdict() throws {
        let rightAndWrong: [(Question, Submission, Submission)] = [
            (try Samples.fromMeaning(), .choice(picked: [.word("تُنْصَرَ")]), .choice(picked: [.word("تُنْصَرُ")])),
            (try Samples.derivedPick(), .choice(picked: [.word("مُسْتَخْرَج")]), .choice(picked: [])),
            (try Samples.derivedKind(), .choice(picked: [.derivedNounType(.ismFail)]),
             .choice(picked: [.derivedNounType(.masdar)])),
            (try Samples.produce(), .typed(text: "يَنْصُرَ"), .typed(text: "يَنْصُرُ")),
        ]
        for (question, right, wrong) in rightAndWrong {
            let category = try #require(JudgementCategory(question.category))
            for (submission, isCorrect) in [(right, true), (wrong, false)] {
                let verdicts = grade(question, submission, answeredAt: answeredAt).verdicts
                #expect(verdicts.map(\.category) == [category], "\(question.category)")
                #expect(verdicts.map(\.isCorrect) == [isCorrect], "\(question.category) \(submission)")
            }
        }
    }

    /// A verdict is saved under its source's own id: the axis's on a parse card,
    /// the question's otherwise.
    @Test func eachVerdictIsFiledUnderItsOwnId() throws {
        let card = try #require(try everyRightOrWrongCard().first)
        #expect(card.verdicts.map(\.category.rawValue) == ParseAxis.allCases.map(\.rawValue))
        let derivedKind = grade(try Samples.derivedKind(), .choice(picked: []), answeredAt: answeredAt)
        #expect(derivedKind.verdicts.map(\.category.rawValue) == ["derivedKind"])
    }

    // MARK: smoke.mjs's history fan-out, asked of the verdicts it is read from

    /// The doer row answered wrong, every other row right.
    ///
    /// Used by: the three tests below.
    private func oneWrongRow() throws -> (answer: Answer, rows: [AxisRow]) {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        var picked = Dictionary(uniqueKeysWithValues: rows.map { ($0.axis, Set($0.correctKeys)) })
        picked[.doer] = [.pronounSlot(.p3ms)]
        return (grade(card, .parse(picked: picked), answeredAt: answeredAt), rows)
    }

    @Test("one parse card writes one history row per axis")
    func oneParseCardWritesOneRowPerAxis() throws {
        let (answer, rows) = try oneWrongRow()
        #expect(answer.verdicts.count == rows.count)
    }

    @Test("and each row is filed under its own AXIS, not under the card")
    func eachRowIsFiledUnderItsOwnAxis() throws {
        let (answer, rows) = try oneWrongRow()
        #expect(answer.verdicts.map(\.category) == rows.map { JudgementCategory($0.axis) })
    }

    @Test("each row carries its own correctness, not the card verdict")
    func eachRowCarriesItsOwnCorrectness() throws {
        let (answer, rows) = try oneWrongRow()
        #expect(!answer.isCorrect)
        #expect(answer.verdicts.filter(\.isCorrect).count == rows.count - 1)
    }

    // The iOS simulator has no exit tests, so this one runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A parse card read back with a choice answer has no category to count its
    /// one verdict under, so reading it stops instead of guessing one.
    @Test func aParseCardWithOneVerdictStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let mismatched = Answer(question: try QuestionSamples.parseCard(), given: .choice(picked: []),
                                    isCorrect: false, answeredAt: Date())
            _ = mismatched.verdicts
        }
        #expect(standardError(result).contains("a parse card is judged row by row"))
    }
    #endif
}
