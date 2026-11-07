// grade() on picks: a choice, and each parse row, is right for exactly its right set; picks are saved in the order shown.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// Every set of keys a student could pick from these options, the empty one
/// included: 16 sets from four options.
///
/// Used by: the tests below, to grade every pick there is.
private func everyPick(of options: [AnswerOption]) -> [Set<OptionKey>] {
    options.reduce(into: [Set<OptionKey>()]) { picks, option in
        picks += picks.map { $0.union([option.key]) }
    }
}

/// The three sample questions answered by picking from options.
///
/// Used by: the choice tests below.
private func choiceSamples() throws -> [Question] {
    [try Samples.fromMeaning(), try Samples.derivedPick(), try Samples.derivedKind()]
}

/// A question's options, or nil if it isn't a choice.
///
/// Used by: the choice tests below.
private func choiceOptions(of question: Question) -> [AnswerOption]? {
    guard case .choice(_, let options) = question.response else { return nil }
    return options
}

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: the parse tests below.
private func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// An answer's row judgements, or nil if it isn't a parse answer.
///
/// Used by: the parse tests below.
private func rowJudgements(of answer: Answer) -> [AxisJudgement]? {
    guard case .parse(let judgements) = answer.given else { return nil }
    return judgements
}

/// The picks that answer every row of a card right.
///
/// Used by: the parse tests below, which change one row at a time.
private func allRight(_ rows: [AxisRow]) -> [ParseAxis: Set<OptionKey>] {
    Dictionary(uniqueKeysWithValues: rows.map { ($0.axis, Set($0.correctKeys)) })
}

@Suite("Grading picks")
struct GradingTests {
    // MARK: A choice

    /// Every pick from every sample's options: right only for exactly the right
    /// set, and saved in the order the options were shown.
    @Test func aChoiceIsRightForExactlyItsRightSet() throws {
        for question in try choiceSamples() {
            let options = try #require(choiceOptions(of: question))
            let right = Set(options.filter(\.isCorrect).map(\.key))
            for pick in everyPick(of: options) {
                let answer = grade(question, .choice(picked: pick), answeredAt: answeredAt)
                #expect(answer.isCorrect == (pick == right), "\(question.category) \(pick)")
                #expect(answer.given == .choice(picked: options.map(\.key).filter(pick.contains)))
                #expect(answer.question == question)
                #expect(answer.answeredAt == answeredAt)
            }
        }
    }

    /// The meaning sample shows تَنْصُرْ, نُصِرَتْ, تُنْصَرَ, تُنْصَرُ. Picked in any
    /// order, two of them are saved as shown.
    @Test func aChoiceSavesItsPicksInTheOrderShown() throws {
        let answer = grade(try Samples.fromMeaning(),
                           .choice(picked: [.word("تُنْصَرُ"), .word("نُصِرَتْ")]), answeredAt: answeredAt)
        #expect(answer.given == .choice(picked: [.word("نُصِرَتْ"), .word("تُنْصَرُ")]))
        #expect(!answer.isCorrect)
    }

    /// The right option with a wrong one is wrong, and so is nothing at all.
    @Test func aRightOptionWithAWrongOneIsWrong() throws {
        let question = try Samples.derivedKind()
        let rightAndWrong: Set<OptionKey> = [.derivedNounType(.ismFail), .derivedNounType(.masdar)]
        #expect(!grade(question, .choice(picked: rightAndWrong), answeredAt: answeredAt).isCorrect)
        #expect(!grade(question, .choice(picked: []), answeredAt: answeredAt).isCorrect)
        #expect(grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect)
    }

    // MARK: A parse card

    /// Every pick in each row, the other rows right: the row is right for exactly
    /// its right chips, the others stay right, and the card goes with the row.
    /// Each answer keeps the card and the time it was given.
    @Test func eachParseRowIsRightForExactlyItsRightChips() throws {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        for row in rows {
            for pick in everyPick(of: row.options) {
                var picked = allRight(rows)
                picked[row.axis] = pick
                let answer = grade(card, .parse(picked: picked), answeredAt: answeredAt)
                let judged = try #require(rowJudgements(of: answer))
                let rowIsRight = pick == Set(row.correctKeys)
                #expect(judged.map(\.axis) == rows.map(\.axis))
                for judgement in judged {
                    #expect(judgement.isCorrect == (judgement.axis == row.axis ? rowIsRight : true),
                            "\(row.axis) \(pick)")
                }
                #expect(answer.isCorrect == rowIsRight)
                #expect(answer.question == card && answer.answeredAt == answeredAt)
            }
        }
    }

    /// Every pick in every row at once, 65,536 cards: one judgement per row in
    /// card order, each right for exactly its chips and saved as shown, and the
    /// card right only when every row is.
    @Test func aParseCardIsRightOnlyWhenEveryRowIs() throws {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        // One pick per row, in card order, for every way of answering the card.
        let cards = rows.reduce(into: [[Set<OptionKey>]]([[]])) { cards, row in
            cards = cards.flatMap { picks in everyPick(of: row.options).map { picks + [$0] } }
        }
        #expect(cards.count == 65_536)
        var wrongVerdicts = 0
        for picks in cards {
            let picked = Dictionary(uniqueKeysWithValues: zip(rows.map(\.axis), picks))
            let answer = grade(card, .parse(picked: picked), answeredAt: answeredAt)
            let expected = zip(rows, picks).map { row, pick in
                AxisJudgement(axis: row.axis, picked: row.options.map(\.key).filter(pick.contains),
                              isCorrect: pick == Set(row.correctKeys))
            }
            if rowJudgements(of: answer) != expected || answer.isCorrect != expected.allSatisfy(\.isCorrect) {
                wrongVerdicts += 1
            }
        }
        #expect(wrongVerdicts == 0)
    }

    /// A row with no entry was left blank: it is saved with nothing picked, and
    /// grades wrong, the same as an empty pick.
    @Test func aBlankRowGradesWrong() throws {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        var blankDoer = allRight(rows)
        blankDoer[.doer] = nil
        var emptyDoer = allRight(rows)
        emptyDoer[.doer] = []
        for picked in [blankDoer, emptyDoer] {
            let answer = grade(card, .parse(picked: picked), answeredAt: answeredAt)
            let doer = try #require(rowJudgements(of: answer)?.last)
            #expect(doer == AxisJudgement(axis: .doer, picked: [], isCorrect: false))
            #expect(!answer.isCorrect)
        }
    }

    /// تَنْصُرُ's doer row wants هِيَ and أَنْتَ. One of them alone is wrong; both,
    /// picked أَنْتَ first, are right and saved هِيَ first, as shown.
    @Test func theDoerRowWantsEveryReading() throws {
        let card = try Samples.parseCard()
        var picked = allRight(try #require(parseRows(of: card)))
        picked[.doer] = [.pronounSlot(.p3fs)]
        let half = grade(card, .parse(picked: picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: half)?.last == AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false))
        picked[.doer] = [.pronounSlot(.p2ms), .pronounSlot(.p3fs)]
        let both = grade(card, .parse(picked: picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: both)?.last
            == AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)], isCorrect: true))
        #expect(both.isCorrect)
    }
}
