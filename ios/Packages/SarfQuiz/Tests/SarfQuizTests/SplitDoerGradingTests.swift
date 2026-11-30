// Grading a card that asks the doer's gender, person and number: each row on its own, against every reading.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)

/// The card's right picks with these rows' picks put in their place.
///
/// Used by: the tests below.
private func picks(_ question: Question, with changed: [ParseAxis: Set<OptionKey>]) throws
    -> [ParseAxis: Set<OptionKey>] {
    rightPicks(for: try Samples.rows(of: question)).merging(changed) { _, new in new }
}

/// Each row's verdict, by axis.
///
/// Used by: the tests below.
private func verdicts(_ answer: Answer) throws -> [ParseAxis: Bool] {
    let judgements = try #require(rowJudgements(of: answer))
    return Dictionary(uniqueKeysWithValues: judgements.map { ($0.axis, $0.isCorrect) })
}

@Suite("Grading Gender, Person and Number")
struct SplitDoerGradingTests {
    /// تَنْصُرُ's card in the first-open pool: Form, Tense, Gender, Person, Number.
    private func taNsuru() throws -> Question {
        try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs),
                         in: try Samples.pool(Samples.firstOpen), .genderPersonNumber)
    }

    /// Every row right: the card is right, with a verdict per row in its own category.
    @Test func everyRowRightIsARightCard() throws {
        let card = try taNsuru()
        let answer = grade(card, .parse(picked: try picks(card, with: [:])), answeredAt: answeredAt)
        #expect(answer.isCorrect)
        #expect(answer.verdicts.map(\.category) == [.form, .tense, .gender, .person, .number])
    }

    /// Both genders and both persons, though nothing pairs feminine with 3rd: each row is graded alone.
    @Test func eachRowIsGradedOnItsOwn() throws {
        let card = try taNsuru()
        let answer = grade(card, .parse(picked: try picks(card, with: [
            .gender: [.grammaticalGender(.masculine), .grammaticalGender(.feminine)],
            .person: [.grammaticalPerson(.second), .grammaticalPerson(.third)],
            .number: [.grammaticalNumber(.singular)],
        ])), answeredAt: answeredAt)
        #expect(answer.isCorrect)
    }

    /// One of two right genders is wrong on Gender alone; the other rows stay right.
    @Test func halfTheGendersMissesGender() throws {
        let card = try taNsuru()
        let answer = grade(card, .parse(picked: try picks(card, with: [.gender: [.grammaticalGender(.feminine)]])),
                           answeredAt: answeredAt)
        #expect(!answer.isCorrect)
        #expect(try verdicts(answer) == [.form: true, .tense: true, .gender: false, .person: true, .number: true])
    }

    /// The 3rd person alone misses Person: تَنْصُرُ is the 2nd too.
    @Test func halfThePersonsMissesPerson() throws {
        let card = try taNsuru()
        let answer = grade(card, .parse(picked: try picks(card, with: [.person: [.grammaticalPerson(.third)]])),
                           answeredAt: answeredAt)
        #expect(try verdicts(answer)[.person] == false)
    }

    /// A wrong number beside the right one misses Number.
    @Test func anExtraNumberMissesNumber() throws {
        let card = try taNsuru()
        let answer = grade(card, .parse(picked: try picks(card, with: [
            .number: [.grammaticalNumber(.singular), .grammaticalNumber(.dual)],
        ])), answeredAt: answeredAt)
        #expect(try verdicts(answer)[.number] == false)
        #expect(try verdicts(answer)[.gender] == true)
    }

    /// أَنْصُرُ wants both genders: masculine alone misses Gender, both are right.
    @Test func aFirstPersonWordWantsBothGenders() throws {
        let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p1s),
                                    in: try Samples.pool(Samples.firstOpen), .genderPersonNumber)
        let masculine = grade(card, .parse(picked: try picks(card, with: [.gender: [.grammaticalGender(.masculine)]])),
                              answeredAt: answeredAt)
        #expect(try verdicts(masculine)[.gender] == false)
        let both = grade(card, .parse(picked: try picks(card, with: [
            .gender: [.grammaticalGender(.masculine), .grammaticalGender(.feminine)],
        ])), answeredAt: answeredAt)
        #expect(both.isCorrect)
    }

    /// The three rows stand in the doer row's place; the card never asks both.
    @Test func theCardHasNoDoerRow() throws {
        let card = try taNsuru()
        #expect(try Samples.rows(of: card).allSatisfy { $0.axis != .doer })
    }
}
