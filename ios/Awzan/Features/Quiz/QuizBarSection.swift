// The bar over the quiz: the way out, where the session stands, and a line for each parse row it stopped asking.

import SwiftUI

/// The quiz's top bar, ✕ then the ticks and the count, or an endless run's score
/// and End quiz; under it, one line for each parse row the session stopped asking.
///
///     ✕  ━━ ━━ ── ── ──  3 of 5
///     Voice — no word fits every row
///
/// Used by: the Quiz screen, at its top.
struct QuizBarSection: View {
    let progress: QuizModel.BarProgress
    let droppedRows: [QuizModel.DroppedRow]
    /// What ✕ does: ask first, or leave.
    let quit: () -> Void
    /// What an endless run's End quiz does: the quiz cover's finish.
    let endQuiz: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            QuizBar(barProgress, quitLabel: QuizCopy.quit, onQuit: quit)
            ForEach(droppedRows) { row in
                // The row's name in the heavier weight, as the setup bar names a retired kind.
                Text("\(Text(row.label.bidiIsolated).fontWeight(.semibold)) — \(row.reason.bidiIsolated)")
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
    }

    /// The design system's bar for the model's, End quiz added to an endless one.
    ///
    /// Used by: the body.
    private var barProgress: QuizBarProgress {
        switch progress {
        case .fixedLength(let now, let total, let count):
            return .fixedLength(now: now, total: total, count: count)
        case .endless(let right, let wrong):
            return .endless(right: right, wrong: wrong, endLabel: QuizCopy.endQuiz, onEnd: endQuiz)
        }
    }
}
