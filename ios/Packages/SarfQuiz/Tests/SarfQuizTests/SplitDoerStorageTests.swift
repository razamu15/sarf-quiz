// How the three rows' ids and chips are saved, and that an answer saved with a doer row still reads back.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private func json(_ value: some Encodable) throws -> String { try SavedJSON.encode(value) }

@Suite("Saved Gender, Person and Number")
struct SplitDoerStorageTests {
    /// One field named after the case, as every other key is saved.
    @Test func eachChipIsSavedLikeThis() throws {
        #expect(try json(OptionKey.grammaticalGender(.feminine)) == #"{"grammaticalGender":"feminine"}"#)
        #expect(try json(OptionKey.grammaticalPerson(.third)) == #"{"grammaticalPerson":"third"}"#)
        #expect(try json(OptionKey.grammaticalNumber(.dual)) == #"{"grammaticalNumber":"dual"}"#)
    }

    /// Every chip reads back as itself, and as no other kind of key.
    @Test func everyChipReadsBackEqual() throws {
        var keys: [OptionKey] = []
        keys += GrammaticalGender.allCases.map { .grammaticalGender($0) }
        keys += GrammaticalPerson.allCases.map { .grammaticalPerson($0) }
        keys += GrammaticalNumber.allCases.map { .grammaticalNumber($0) }
        for original in keys {
            #expect(try SavedJSON.decode(OptionKey.self, from: try json(original)) == original)
        }
        #expect(Set(keys).count == keys.count)
    }

    /// A value no chip has, or two fields, is refused rather than read as something else.
    @Test func aWrongChipIsRefused() {
        #expect(throws: DecodingError.self) { try SavedJSON.decode(OptionKey.self, from: #"{"grammaticalPerson":"fourth"}"#) }
        #expect(throws: DecodingError.self) {
            try SavedJSON.decode(OptionKey.self, from: #"{"grammaticalGender":"masculine","grammaticalNumber":"dual"}"#)
        }
    }

    /// The rows' saved ids are the categories' too.
    @Test func theRowsIdsAreSavedAsTheirNames() throws {
        for axis in [ParseAxis.gender, .person, .number] {
            #expect(try json([axis]) == "[\"\(axis.rawValue)\"]")
            #expect(JudgementCategory(axis).rawValue == axis.rawValue)
        }
        #expect([ParseAxis.gender, .person, .number].map(\.rawValue) == ["gender", "person", "number"])
    }

    /// A split card's answer reads back exactly as it was saved.
    @Test func aSplitAnswerRoundTrips() throws {
        let pool = try SplitDoerSamples.pool(SplitDoerSamples.firstOpen)
        let card = try SplitDoerSamples.card(for: try SplitDoerSamples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs),
                                             in: pool, .genderPersonNumber)
        let answer = grade(card, .parse(picked: rightPicks(for: try SplitDoerSamples.rows(of: card))),
                           answeredAt: Date(timeIntervalSince1970: 1_793_784_600))
        let saved = try JSONEncoder().encode(answer)
        #expect(try JSONDecoder().decode(Answer.self, from: saved) == answer)
    }

    /// An answer saved with a doer row reads back as it was: the doer row, its pronoun chips, its verdict.
    @Test func anAnswerWithADoerRowStillReadsBack() throws {
        let question = QuestionSamples.parseCardJSON
        let given = #"{"parse":{"rows":["#
            + #"{"axis":"form","isCorrect":true,"picked":[{"form":"I"}]},"#
            + #"{"axis":"tense","isCorrect":true,"picked":[{"tense":"mudari"}]},"#
            + #"{"axis":"mood","isCorrect":true,"picked":[{"irabState":"raf"}]},"#
            + #"{"axis":"voice","isCorrect":true,"picked":[{"voice":"malum"}]},"#
            + #"{"axis":"doer","isCorrect":false,"picked":[{"pronounSlot":"3fs"}]}"#
            + "]}}"
        let saved = #"{"answeredAt":"2026-11-04T09:30:00Z","given":"# + given + #","isCorrect":false,"question":"#
            + question + "}"
        let answer = try SavedJSON.decode(Answer.self, from: saved)
        guard case .parse(let judgements) = answer.given, case .parse(let rows) = answer.question.response else {
            Issue.record("the saved answer is a parse card's"); return
        }
        #expect(judgements.map(\.axis) == [.form, .tense, .mood, .voice, .doer])
        #expect(judgements.last?.picked == [.pronounSlot(.p3fs)])
        #expect(rows.last?.correctKeys == [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])
        #expect(answer.verdicts.map(\.category) == [.form, .tense, .mood, .voice, .doer])
    }
}
