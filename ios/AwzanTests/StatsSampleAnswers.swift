// Answers of a parse card that asks only which form a word is, for the tests of a Form weak spot's drill.

import Foundation
import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

/// A Form VII word, اِنْفَتَحَ, on a parse card asking only its form, answered with
/// one form: right when it is VII.
///
///     formOnlyAnswer(picking: .viii, at: t)    form · VII, picked VIII where VII was right
///
/// Used by: StatsModelDrillTests.
enum StatsSampleAnswers {
    /// اِنْفَتَحَ: فتح, Form VII, past active, he.
    static func openedVII() throws -> WordSpec {
        try HistoryContainer.wordSpec("فتح", .vii, .chartCell(shape: .madiMalum, slot: .p3ms))
    }

    /// The card answered with `picked`.
    static func formOnlyAnswer(picking picked: VerbForm, at answeredAt: Date) throws -> Answer {
        let options = [VerbForm.vii, .viii, .x].map { form in
            AnswerOption(key: .form(form), wordSpec: nil, isCorrect: form == .vii, governingParticle: nil)
        }
        let question = Question(
            category: .parse,
            wordSpec: try openedVII(),
            prompt: .word(text: "اِنْفَتَحَ", gloss: "to be opened"),
            response: .parse(rows: [AxisRow(axis: .form, selectionRule: .one, options: options)]),
            feedback: Feedback(readings: ["it was opened"], word: "اِنْفَتَحَ", citation: "اِنْفَتَحَ يَنْفَتِحُ",
                               facts: [.formVII], notes: []))
        let isCorrect = picked == .vii
        return Answer(question: question,
                      given: .parse(rows: [AxisJudgement(axis: .form, picked: [.form(picked)], isCorrect: isCorrect)]),
                      isCorrect: isCorrect, answeredAt: answeredAt)
    }
}
