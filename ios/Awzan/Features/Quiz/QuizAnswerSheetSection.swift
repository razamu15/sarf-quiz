// The answer sheet once a question is checked: the model's verdict, typed diff, facts and tips, with Full table, Report a problem, Quit, Continue and the handle between its two heights.

import SwiftUI

/// The answer sheet, as the model words it: the verdict and the line under it, the
/// pull bar's words (See why, or See the word), Full table when the word sits in a chart, a typed miss's diff,
/// the word's facts, the tips, Report a problem after them, and Quit and Continue; short or
/// tall, as the student left it.
///
///     ✕ Not quite · Four rows right · **Pronoun** missed.     [Full table]
///     تَنْصُرُ   from نَصَرَ يَنْصُرُ · Form I   ·   مُضَارِع present · …
///     [ Quit ][ Continue ]
///
/// Used by: the Quiz screen's bottom inset, once the question is checked.
struct QuizAnswerSheetSection: View {
    let sheet: QuizModel.AnswerSheetContent
    /// Whether the student has opened the sheet to its tall height; a drag on the sheet
    /// or a tap on its pull bar sets it.
    @Binding var isTall: Bool
    /// How much of the screen the sheet may take, as the screen measures it.
    let room: AnswerSheetRoom
    /// What Full table does with the sheet's chart: open the peek.
    let openFullTable: (QuizModel.FullTableChart) -> Void
    /// What Report a problem, the open sheet's last button, does: opens the report form.
    let report: () -> Void
    /// What Continue does: the next question, or Results.
    let continueOn: () -> Void
    /// What Quit, left of Continue, does: what the bar's ✕ does.
    let quit: () -> Void

    var body: some View {
        AnswerSheet(
            verdict: sheet.verdict,
            verdictWord: sheet.verdictWord,
            verdictNote: sheet.verdictNote,
            incorrectRows: sheet.incorrectRows,
            fullTable: sheet.fullTable.map { chart in
                AnswerSheetButton(QuizCopy.fullTable) { openFullTable(chart) }
            },
            diff: sheet.typedMiss.map { miss in
                AnswerDiff(typed: miss.typed, typedLabel: QuizCopy.typedLabel,
                           expected: miss.expected, expectedLabel: QuizCopy.expectedLabel,
                           marking: miss.differingClusters, note: miss.note)
            },
            facts: sheet.facts,
            tips: sheet.tips,
            endButton: IconAction(ReportWording.questionButton, systemImage: ReportWording.questionIcon, action: report),
            continueButton: AnswerSheetButton(sheet.continueLabel, action: continueOn),
            quitButton: AnswerSheetButton(QuizCopy.quit, action: quit),
            height: isTall
                ? .tall(close: AnswerSheetButton(QuizCopy.hideTheExplanation) { isTall = false })
                : .short(open: AnswerSheetButton(sheet.seeMore) { isTall = true }),
            room: room)
    }
}
