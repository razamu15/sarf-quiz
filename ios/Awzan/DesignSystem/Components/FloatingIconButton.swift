// A round raised button with one icon, as tall as Start, for the floating Start row.

import SwiftUI

/// How a floating round button looks: plain, or gold to call the eye.
///
///     plain     raised ground, strong hairline
///     calling   Start's gold, while Start is off and this button says why
///
/// Used by: FloatingIconButton, FloatingStartRow (picks one for its leading button).
public enum FloatingIconButtonLook: Sendable {
    case plain
    case calling
}

/// A round icon button on the raised ground with a strong hairline, floating as the
/// length capsule does: `(i)`; in gold while it calls the eye. Its label is spoken, not shown.
///
/// Used by: FloatingStartRow, at the row's start.
struct FloatingIconButton: View {
    private let iconAction: IconAction
    private let size: CGFloat
    private let look: FloatingIconButtonLook

    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 20

    /// - Parameter size: the circle's width and height, Start's height, so the row lines up.
    init(_ iconAction: IconAction, size: CGFloat, look: FloatingIconButtonLook) {
        self.iconAction = iconAction
        self.size = size
        self.look = look
    }

    var body: some View {
        Button(action: iconAction.action) {
            Image(systemName: iconAction.systemImage)
                .font(.system(size: iconSize))
                .foregroundStyle(ink)
                .frame(width: size, height: size)
                .background(fill, in: Circle())
                .overlay { Circle().strokeBorder(border, lineWidth: 1) }
                .midadShadow(.sheet, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(iconAction.label)
    }

    // CHOICE: the gold is Start's own, so the eye moves from the Start that is off to the ?.
    private var fill: Color {
        switch look {
        case .plain:   return Midad.raised
        case .calling: return MidadButtonStyle.Kind.primary.fill(isEnabled: true)
        }
    }

    private var ink: Color {
        switch look {
        case .plain:   return Midad.ink
        case .calling: return MidadButtonStyle.Kind.primary.labelInk(isEnabled: true)
        }
    }

    private var border: Color {
        switch look {
        case .plain:   return Midad.lineStrong
        case .calling: return MidadButtonStyle.Kind.primary.fill(isEnabled: true)
        }
    }
}
