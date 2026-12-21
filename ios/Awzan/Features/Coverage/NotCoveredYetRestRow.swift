// The row that counts the topics after the next one, and unfolds them.

import SwiftUI

/// `5 more tables`, with a line saying what a tap does and a chevron. The whole row takes the tap.
///
/// Used by: NotCoveredYetSheet, above the cards it unfolds.
struct NotCoveredYetRestRow: View {
    let rest: [NotCoveredYetItem]
    let isUnfolded: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: Midad.space3) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(NotCoveredYetWording.more(rest).bidiIsolated)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                    Text(NotCoveredYetWording.tapLine(isUnfolded: isUnfolded))
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: isUnfolded ? "chevron.up" : "chevron.down")
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .outlinedCardSurface(isPicked: false)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(NotCoveredYetWording.more(rest))
        .accessibilityValue(NotCoveredYetWording.disclosure.state(isExpanded: isUnfolded))
        .accessibilityHint(NotCoveredYetWording.disclosure.hint)
    }
}
