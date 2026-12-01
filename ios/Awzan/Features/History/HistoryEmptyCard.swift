// The History list with nothing saved: one worded card, never a zero.

import SwiftUI

/// What the History segment shows when no session is saved: a title and one
/// line saying what will be kept here.
///
///     No sessions yet
///     Every quiz you play is kept here from its first answer, question by question.
///
/// Used by: HistorySegment, when there is no history.
struct HistoryEmptyCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            Text(HistoryCopy.noHistoryTitle)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            Text(HistoryCopy.noHistoryLine)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
        .accessibilityElement(children: .combine)
    }
}
