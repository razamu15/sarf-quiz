// The stats segment with no history: one worded card, and no tile of zeros.

import SwiftUI

/// What the segment shows before the first answer is stored.
///
///     No quizzes yet
///     Your accuracy, your streak, your weak spots and your most common mistakes show up here after your first quiz.
///
/// Used by: StatsSegment.
struct StatsNoHistorySection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            Text(StatsWording.noHistoryTitle)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            Text(StatsWording.noHistoryExplanation)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
        .accessibilityElement(children: .combine)
    }
}
