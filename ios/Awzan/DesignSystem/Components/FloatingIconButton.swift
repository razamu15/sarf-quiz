// A round raised button with one icon, as tall as Start, for the floating Start row.

import SwiftUI

/// A round icon button on the raised ground with a strong hairline, floating as the
/// length capsule does: `(i)`. Its label is spoken, not shown.
///
/// Used by: FloatingStartRow, at the row's start.
struct FloatingIconButton: View {
    private let iconAction: IconAction
    private let size: CGFloat

    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 20

    /// - Parameter size: the circle's width and height, Start's height, so the row lines up.
    init(_ iconAction: IconAction, size: CGFloat) {
        self.iconAction = iconAction
        self.size = size
    }

    var body: some View {
        Button(action: iconAction.action) {
            Image(systemName: iconAction.systemImage)
                .font(.system(size: iconSize))
                .foregroundStyle(Midad.ink)
                .frame(width: size, height: size)
                .background(Midad.raised, in: Circle())
                .overlay { Circle().strokeBorder(Midad.lineStrong, lineWidth: 1) }
                .midadShadow(.sheet, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(iconAction.label)
    }
}
