// The raised, bordered card the stats pieces sit on.

import SwiftUI

extension View {
    /// Puts the view on a raised card with a hairline border and padding all round, `space4` unless given.
    ///
    ///     TrendChart(days: days, accessibilitySummary: summary).statsCardSurface()
    ///
    /// Used by: StatTileGrid, for each tile; AccuracyBarGroup; and the gallery's StatsComponentsBench,
    /// for the trend chart and the week bars.
    func statsCardSurface(padding: CGFloat = Midad.space4, radius: CGFloat = Midad.radiusMd) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return self
            .padding(padding)
            .background(Midad.raised, in: shape)
            .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
    }
}
