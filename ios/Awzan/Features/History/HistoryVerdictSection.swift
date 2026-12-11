// A saved question's verdict, as the answer sheet's head gave it: ✓ or ✕, the rows missed, the readings, and Full table.

import SwiftUI

// ACCEPTED TRADE-OFF, the sheet's head drawn twice: AnswerSheet keeps its head
// private and always docks it over Continue, so this draws the same marks, words and
// styles inline. FUTURE FIX, one sheet head: a public head in the design system,
// read by the sheet and by this.
/// What the answer sheet said once the question was checked, inline: the verdict
/// and its word in its colour; on a wrong parse card which rows were missed; the
/// readings; and Full table beside them when the word's chart can be drawn, or a
/// line saying this version can't draw it.
///
///     ✕ Not quite                                          [▦ Full table]
///     Four rows right · **Pronoun** missed.
///     “she helps / will help” · “you (m) help / will help”
///
/// Used by: HistoryQuestionContent, under the answers.
struct HistoryVerdictSection: View {
    let model: HistoryQuestionModel
    /// What Full table does with the chart: open the peek.
    let openFullTable: (QuizModel.FullTableChart) -> Void

    @ScaledMetric(relativeTo: .title3) private var verdictMarkSize: CGFloat = 20

    var body: some View {
        HStack(alignment: .top, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: Midad.space2) {
                    model.verdict.answerSheetImage(size: verdictMarkSize)
                    Text(model.verdictWord)
                        .typeStyle(.verdict)
                        .foregroundStyle(model.verdict.answerSheetColor)
                }
                .accessibilityElement(children: .combine)
                if let verdictNote = model.verdictNote {
                    AnswerSheet.noteText(verdictNote)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let readingLine = AnswerSheet.readingLine(model.readings) {
                    Text(readingLine)
                        .typeStyle(.reading)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if case .notDrawableNow = model.fullTable {
                    Hint(HistoryCopy.fullTableNotDrawable)
                        .padding(.top, Midad.space1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if case .drawable(let chart) = model.fullTable {
                // The sheet's own small button, as it draws Full table.
                Button { openFullTable(chart) } label: {
                    Label(QuizCopy.fullTable, systemImage: "square.grid.2x2")
                }
                .buttonStyle(.midadSmall)
                .fixedSize()
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}
