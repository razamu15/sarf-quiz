// Answers made by SarfQuiz's own inits, one per way of answering, for the tests that save them through HistoryService.
//
// The words are real cells and derived nouns of نصر and خرج. The options and the
// feedback are written by hand: these stand in for what grade() will make.

import Foundation
import SarfCore
import Testing
// CHOICE: SarfQuiz's internal inits, reached through @testable import, so each answer
// is a typed value rather than hand-written JSON.
@testable import SarfQuiz

/// Three answered questions: a parse card, a which-noun choice and a written word.
///
/// Used by: HistoryServiceTests, SavedAnswerReadTests, HistoryRoundTripTests.
enum SampleAnswers {
    /// A chip on a parse row, a noun type or a form: an option with no word of its own.
    ///
    /// Used by: the questions below.
    private static func option(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, wordSpec: nil, isCorrect: isCorrect, governingParticle: nil)
    }

    /// تَنْصُرُ on a parse card: Form I · present · marfūʿ · active · she, or you (m).
    /// Its five rows in card order; the doer row has two right chips.
    ///
    /// Used by: `parseAnswer`.
    static func parseCard() throws -> Question {
        Question(
            category: .parse,
            wordSpec: try HistoryContainer.presentActiveShe(),
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .form, selectionRule: .one, options: [
                    option(.form(.i), true), option(.form(.iii), false), option(.form(.viii), false),
                ]),
                AxisRow(axis: .tense, selectionRule: .one, options: [
                    option(.tense(.madi), false), option(.tense(.mudari), true), option(.tense(.amr), false),
                ]),
                AxisRow(axis: .mood, selectionRule: .many, options: [
                    option(.irabState(.raf), true), option(.irabState(.nasb), false),
                    option(.irabState(.jazm), false), option(.irabState(.mabni), false),
                ]),
                AxisRow(axis: .voice, selectionRule: .many, options: [
                    option(.voice(.malum), true), option(.voice(.majhul), false),
                ]),
                AxisRow(axis: .doer, selectionRule: .many, options: [
                    option(.pronounSlot(.p3ms), false), option(.pronounSlot(.p3fs), true),
                    option(.pronounSlot(.p2ms), true), option(.pronounSlot(.p2fs), false),
                ]),
            ]),
            feedback: Feedback(readings: ["she helps / will help", "you (m) help / will help"],
                               word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .present, .maruf, .marfu, .she, .fathaDamma], notes: []))
    }

    /// The parse card answered with the rows in `wrong` wrong. A right row picked
    /// its right chips; a wrong one its first wrong chip, or on the doer row only
    /// one of its two right chips.
    ///
    /// Used by: HistoryServiceTests, SavedAnswerReadTests, HistoryRoundTripTests.
    static func parseAnswer(wrong: Set<ParseAxis> = [.doer], at answeredAt: Date) throws -> Answer {
        let question = try parseCard()
        guard case .parse(let rows) = question.response else { preconditionFailure("the parse card has rows") }
        let judged = rows.map { row in
            let isCorrect = !wrong.contains(row.axis)
            let picked: [OptionKey]
            switch (isCorrect, row.axis) {
            case (true, _):      picked = row.correctKeys
            case (false, .doer): picked = [.pronounSlot(.p3fs)]
            case (false, _):     picked = [row.options.first { !$0.isCorrect }!.key]
            }
            return AxisJudgement(axis: row.axis, picked: picked, isCorrect: isCorrect)
        }
        return Answer(question: question, given: .parse(rows: judged), isCorrect: wrong.isEmpty,
                      answeredAt: answeredAt)
    }

    /// مُسْتَخْرَج, which noun it is: ism mafʿūl, picked right or as ism fāʿil.
    ///
    /// Used by: HistoryServiceTests.
    static func whichNounAnswer(isCorrect: Bool, at answeredAt: Date) throws -> Answer {
        let question = Question(
            category: .derivedKind,
            wordSpec: try HistoryContainer.passiveParticipleX(),
            prompt: .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                option(.derivedNounType(.ismFail), false), option(.derivedNounType(.ismMaful), true),
                option(.derivedNounType(.masdar), false),
            ]),
            feedback: Feedback(readings: ["extracted"], word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
        let picked: OptionKey = isCorrect ? .derivedNounType(.ismMaful) : .derivedNounType(.ismFail)
        return Answer(question: question, given: .choice(picked: [picked]), isCorrect: isCorrect,
                      answeredAt: answeredAt)
    }

    /// Write يَنْصُرَ: Form I, present active manṣūb, he. Typed right, or with the
    /// last letter's vowel wrong.
    ///
    /// Used by: HistoryServiceTests.
    static func produceAnswer(isCorrect: Bool, at answeredAt: Date) throws -> Answer {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
        let question = Question(
            category: .produce,
            wordSpec: try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: shape, slot: .p3ms)),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "يَنْصُرَ"),
            feedback: Feedback(readings: ["he will not help"], word: "يَنْصُرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .meaning("to help")], notes: []))
        let given: GivenAnswer = isCorrect ? .typed(text: "يَنْصُرَ", divergeAt: nil) : .typed(text: "يَنْصُرُ", divergeAt: 3)
        return Answer(question: question, given: given, isCorrect: isCorrect, answeredAt: answeredAt)
    }
}
