// The raised, bordered card the stats pieces sit on.

import SwiftUI

extension View {
    /// Puts the view on a raised card with a hairline border and padding all round, `space4` unless given.
    ///
    ///     AccuracyMap(columns: columns, rows: rows, key: key)   drawn on one
    ///
    /// Used by: StatTileGrid, for each tile; MistakeCard, AccuracyMap and PronounChart;
    /// the stats segment's no-history card; History's empty card and session header; ComparisonBar.
    func statsCardSurface(padding: CGFloat = Midad.space4, radius: CGFloat = Midad.radiusMd) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return self
            .padding(padding)
            .background(Midad.raised, in: shape)
            .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
    }
}
