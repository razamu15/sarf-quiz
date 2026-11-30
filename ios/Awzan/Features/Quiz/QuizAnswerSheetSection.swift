// The answer sheet once a question is checked: the model's verdict, readings, typed diff, explanation and tips, with Full table, Continue and the handle between its two heights.

import SwiftUI

/// The answer sheet, as the model words it: the verdict and the line under it,
/// the readings, Full table when the word sits in a chart, a typed miss's diff,
/// the explanation, the tips, and Continue; short or tall, as the student left it.
///
///     ✕ Not quite · Four rows right · **Who the doer can be** missed.     [Full table]
///     “she helps / will help” · “you (m) help / will help”
///     تَنْصُرُ — Form I · فِعْل مُضَارِع · …
///     [ Continue ]
///
/// Used by: the Quiz screen's bottom inset, once the question is checked.
struct QuizAnswerSheetSection: View {
    let sheet: QuizModel.AnswerSheetContent
    /// Whether the student has opened the sheet to its tall height; a drag on the sheet
    /// or its handle sets it.
    @Binding var isTall: Bool
    /// The most a short sheet may take and still draw every block; nil until the
    /// screen is measured.
    let shortRoom: CGFloat?
    /// What Full table does with the sheet's chart: open the peek.
    let openFullTable: (QuizModel.FullTableChart) -> Void
    /// What Continue does: the next question, or Results.
    let continueOn: () -> Void

    var body: some View {
        AnswerSheet(
            verdict: sheet.verdict,
            verdictWord: sheet.verdictWord,
            verdictNote: sheet.verdictNote,
            readings: sheet.readings,
            fullTable: sheet.fullTable.map { chart in
                AnswerSheetButton(QuizCopy.fullTable) { openFullTable(chart) }
            },
            diff: sheet.typedMiss.map { miss in
                AnswerDiff(typed: miss.typed, typedLabel: QuizCopy.typedLabel,
                           expected: miss.expected, expectedLabel: QuizCopy.expectedLabel,
                           divergeAt: miss.divergeAt, note: miss.note)
            },
            explanation: sheet.explanation,
            tips: sheet.tips,
            continueButton: AnswerSheetButton(sheet.continueLabel, action: continueOn),
            height: isTall
                ? .tall(close: AnswerSheetButton(QuizCopy.hideTheExplanation) { isTall = false })
                : .short(room: shortRoom, open: AnswerSheetButton(QuizCopy.showTheExplanation) { isTall = true }))
    }
}
