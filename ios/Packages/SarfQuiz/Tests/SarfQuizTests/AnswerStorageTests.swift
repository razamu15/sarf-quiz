// How an answer is saved, one sample per response mode, with its question embedded whole.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

private let answeredAt = "2026-11-04T09:30:00Z"

private func date() throws -> Date {
    try #require(ISO8601DateFormatter().date(from: answeredAt))
}

/// An answer's saved JSON: its own fields, then the question exactly as saved on its own.
private func answerJSON(given: String, isCorrect: Bool, question: String) -> String {
    #"{"answeredAt":""# + answeredAt + #"","given":"# + given + #","isCorrect":\#(isCorrect),"question":"# + question + "}"
}

/// What is saved is a contract: renaming any of these keys or ids is a migration.
@Suite("Saved answers")
struct AnswerStorageTests {
    /// Four rows right and the doer row half right: the card is wrong, and each
    /// row keeps its own verdict.
    @Test func aParseAnswerIsSavedLikeThis() throws {
        let answer = Answer(
            question: try Samples.parseCard(),
            given: .parse(rows: [
                AxisJudgement(axis: .form, picked: [.form(.i)], isCorrect: true),
                AxisJudgement(axis: .tense, picked: [.tense(.mudari)], isCorrect: true),
                AxisJudgement(axis: .mood, picked: [.irabState(.raf)], isCorrect: true),
                AxisJudgement(axis: .voice, picked: [.voice(.malum)], isCorrect: true),
                AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false),
            ]),
            isCorrect: false,
            answeredAt: try date())
        let given = #"{"parse":{"rows":["#
            + #"{"axis":"form","isCorrect":true,"picked":[{"form":"I"}]},"#
            + #"{"axis":"tense","isCorrect":true,"picked":[{"tense":"mudari"}]},"#
            + #"{"axis":"mood","isCorrect":true,"picked":[{"irabState":"raf"}]},"#
            + #"{"axis":"voice","isCorrect":true,"picked":[{"voice":"malum"}]},"#
            + #"{"axis":"doer","isCorrect":false,"picked":[{"pronounSlot":"3fs"}]}"#
            + #"]}}"#
        #expect(try SavedJSON.encode(answer) ==
            answerJSON(given: given, isCorrect: false, question: Samples.parseCardJSON))
    }

    /// One ḥaraka off, at the last letter.
    @Test func aWrongTypedAnswerIsSavedLikeThis() throws {
        let answer = Answer(question: try Samples.produce(),
                            given: .typed(text: "يَنْصُرُ", divergeAt: 3),
                            isCorrect: false, answeredAt: try date())
        #expect(try SavedJSON.encode(answer) == answerJSON(
            given: #"{"typed":{"divergeAt":3,"text":"يَنْصُرُ"}}"#, isCorrect: false, question: Samples.produceJSON))
    }

    /// A word that matched has no place it diverged: the field is absent, never 0 or -1.
    @Test func aRightTypedAnswerHasNoDivergence() throws {
        let answer = Answer(question: try Samples.produce(),
                            given: .typed(text: "يَنْصُرَ", divergeAt: nil),
                            isCorrect: true, answeredAt: try date())
        #expect(try SavedJSON.encode(answer) == answerJSON(
            given: #"{"typed":{"text":"يَنْصُرَ"}}"#, isCorrect: true, question: Samples.produceJSON))
    }

    /// The bare verb picked, not the phrase shown.
    @Test func aWrongChoiceAnswerIsSavedLikeThis() throws {
        let answer = Answer(question: try Samples.fromMeaning(),
                            given: .choice(picked: [.word("تُنْصَرُ")]),
                            isCorrect: false, answeredAt: try date())
        #expect(try SavedJSON.encode(answer) == answerJSON(
            given: #"{"choice":{"picked":[{"word":"تُنْصَرُ"}]}}"#, isCorrect: false, question: Samples.fromMeaningJSON))
    }

    /// Which distractor was picked reads off the saved answer alone: تُنْصَرُ is
    /// the drawn cell with only its iʿrāb changed, the near miss.
    @Test func aPickedWordSaysWhichCellItWas() throws {
        let saved = answerJSON(given: #"{"choice":{"picked":[{"word":"تُنْصَرُ"}]}}"#,
                               isCorrect: false, question: Samples.fromMeaningJSON)
        let answer = try SavedJSON.decode(Answer.self, from: saved)
        guard case .choice(let picked) = answer.given, case .choice(_, let options) = answer.question.response else {
            Issue.record("a meaning answer is a choice"); return
        }
        let pickedOption = try #require(options.first { $0.key == picked.first })
        let drawn = answer.question.wordSpec
        #expect(pickedOption.wordSpec?.mood == .raf)
        #expect(pickedOption.wordSpec?.voice == drawn.voice)
        #expect(pickedOption.wordSpec?.slot == drawn.slot)
        #expect(options.first(where: \.isCorrect)?.wordSpec == drawn)
    }

    @Test func aRightChoiceAnswerIsSavedLikeThis() throws {
        let answer = Answer(question: try Samples.derivedKind(),
                            given: .choice(picked: [.derivedNounType(.ismFail)]),
                            isCorrect: true, answeredAt: try date())
        #expect(try SavedJSON.encode(answer) == answerJSON(
            given: #"{"choice":{"picked":[{"derivedNounType":"ismFail"}]}}"#, isCorrect: true, question: Samples.derivedKindJSON))
    }

    /// Saved and read back, each is the same answer, its question included.
    @Test func everyAnswerReadsBackEqual() throws {
        let answers = [
            Answer(question: try Samples.parseCard(),
                   given: .parse(rows: [AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)], isCorrect: true)]),
                   isCorrect: true, answeredAt: try date()),
            Answer(question: try Samples.produce(), given: .typed(text: "يَنْصُرُ", divergeAt: 3),
                   isCorrect: false, answeredAt: try date()),
            Answer(question: try Samples.produce(), given: .typed(text: "يَنْصُرَ", divergeAt: nil),
                   isCorrect: true, answeredAt: try date()),
            Answer(question: try Samples.derivedPick(), given: .choice(picked: [.word("مُسْتَخْرِج")]),
                   isCorrect: false, answeredAt: try date()),
        ]
        for answer in answers {
            #expect(try SavedJSON.decode(Answer.self, from: try SavedJSON.encode(answer)) == answer)
        }
    }

    /// An answer that leaves out its verdict or its time can't be read; neither
    /// is filled in.
    @Test func anAnswerMissingAFieldIsRefused() throws {
        let saved = answerJSON(given: #"{"choice":{"picked":[{"derivedNounType":"ismFail"}]}}"#,
                               isCorrect: true, question: Samples.derivedKindJSON)
        let noVerdict = saved.replacingOccurrences(of: #""isCorrect":true,"question""#, with: #""question""#)
        let noTime = saved.replacingOccurrences(of: #""answeredAt":""# + answeredAt + #"","#, with: "")
        #expect(noVerdict != saved)
        #expect(noTime != saved)
        for broken in [noVerdict, noTime] {
            #expect(throws: DecodingError.self) { try SavedJSON.decode(Answer.self, from: broken) }
        }
    }
}
