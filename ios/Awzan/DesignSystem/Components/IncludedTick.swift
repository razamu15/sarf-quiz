// The muted tick of something that is always in and cannot be unticked.

import SwiftUI

/// A tick on a grey box, as big as an answer option's TickBox, for a row that takes no tap.
///
/// Used by: TickRow's fixed row.
struct IncludedTick: View {
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = TickBox.side(on: .option)
    @ScaledMetric(relativeTo: .footnote) private var tickSize: CGFloat = TickBox.tickSize(on: .option)

    var body: some View {
        Image(systemName: "checkmark")
            .font(.system(size: tickSize, weight: .bold))
            .foregroundStyle(Midad.inkMuted)
            .frame(width: side, height: side)
            .background(Midad.fill, in: RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous))
            // The row's own words say it is included.
            .accessibilityHidden(true)
    }
}
