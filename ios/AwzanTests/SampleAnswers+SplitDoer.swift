// The تَنْصُرُ parse card with its doer asked as gender, person and number: seven rows, three of them the split doer.

import Foundation
import SarfCore
@testable import SarfQuiz

extension SampleAnswers {
    /// A chip of a parse row.
    ///
    /// Used by: splitDoerParseCard.
    private static func chip(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, wordSpec: nil, isCorrect: isCorrect, governingParticle: nil)
    }

    /// تَنْصُرُ with its doer asked in three rows: she or you (m), so feminine or
    /// masculine, third or second person, singular.
    ///
    /// Used by: splitDoerParseAnswer.
    static func splitDoerParseCard() throws -> Question {
        Question(
            category: .parse,
            wordSpec: try HistoryContainer.presentActiveShe(),
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .form, selectionRule: .one, options: [chip(.form(.i), true), chip(.form(.iii), false)]),
                AxisRow(axis: .tense, selectionRule: .one, options: [
                    chip(.tense(.madi), false), chip(.tense(.mudari), true),
                ]),
                AxisRow(axis: .mood, selectionRule: .many, options: [
                    chip(.irabState(.raf), true), chip(.irabState(.nasb), false),
                ]),
                AxisRow(axis: .voice, selectionRule: .many, options: [
                    chip(.voice(.malum), true), chip(.voice(.majhul), false),
                ]),
                AxisRow(axis: .gender, selectionRule: .many, options: [
                    chip(.grammaticalGender(.masculine), true), chip(.grammaticalGender(.feminine), true),
                ]),
                AxisRow(axis: .person, selectionRule: .many, options: [
                    chip(.grammaticalPerson(.first), false), chip(.grammaticalPerson(.second), true),
                    chip(.grammaticalPerson(.third), true),
                ]),
                AxisRow(axis: .number, selectionRule: .many, options: [
                    chip(.grammaticalNumber(.singular), true), chip(.grammaticalNumber(.dual), false),
                    chip(.grammaticalNumber(.plural), false),
                ]),
            ]),
            feedback: Feedback(readings: ["she helps / will help", "you (m) help / will help"],
                               word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .present, .maruf, .marfu, .she, .fathaDamma], notes: []))
    }

    /// The split-doer card answered with the rows in `wrong` wrong. A right row
    /// picked its right chips. A wrong gender row picked feminine alone, a wrong
    /// person row third alone, any other wrong row its first wrong chip.
    ///
    /// Used by: the confusion pair, breakdown and session summary tests.
    static func splitDoerParseAnswer(wrong: Set<ParseAxis>, at answeredAt: Date) throws -> Answer {
        let question = try splitDoerParseCard()
        guard case .parse(let rows) = question.response else { preconditionFailure("the parse card has rows") }
        let judged = rows.map { row in
            let isCorrect = !wrong.contains(row.axis)
            let picked: [OptionKey]
            switch (isCorrect, row.axis) {
            case (true, _):        picked = row.correctKeys
            case (false, .gender): picked = [.grammaticalGender(.feminine)]
            case (false, .person): picked = [.grammaticalPerson(.third)]
            case (false, _):       picked = [row.options.first { !$0.isCorrect }!.key]
            }
            return AxisJudgement(axis: row.axis, picked: picked, isCorrect: isCorrect)
        }
        return Answer(question: question, given: .parse(rows: judged), isCorrect: wrong.isEmpty,
                      answeredAt: answeredAt)
    }
}
