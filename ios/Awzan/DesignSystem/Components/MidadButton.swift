// The button styles. Use one primary button per screen.
//
// Used by: Tables' "View the table" button, the answer sheet, the quiz bar, the
// full-table peek, Practice's floating Start and its Arabic keyboard sheet, Home's drill
// card, and Results' buttons; later every screen.
// The label text is written where the button is used.

import SwiftUI

public extension ButtonStyle where Self == MidadButtonStyle {
    /// The screen's main action, filled with the `action` colour (gold).
    static var midadPrimary: MidadButtonStyle { MidadButtonStyle(kind: .primary) }

    /// A second action: outlined, with the same height as the primary.
    static var midadSecondary: MidadButtonStyle { MidadButtonStyle(kind: .secondary) }

    /// The secondary look at the primary's height, sized to its label, for an action
    /// beside the primary in one row: `Quit` beside `Check`.
    static var midadSecondaryNarrow: MidadButtonStyle { MidadButtonStyle(kind: .secondaryNarrow) }

    /// No box, for a minor action.
    static var midadQuiet: MidadButtonStyle { MidadButtonStyle(kind: .quiet) }

    /// An outlined button 36pt high, sized to its label, for an action beside
    /// other content: `Edit`.
    static var midadSmall: MidadButtonStyle { MidadButtonStyle(kind: .small) }

    /// Ink text with an underline and no box, for a way to another place:
    /// `See the table`. Only the gallery shows it today.
    static var midadLink: MidadButtonStyle { MidadButtonStyle(kind: .link) }
}

public struct MidadButtonStyle: ButtonStyle {
    /// The six looks, and each one's size and colours.
    ///
    /// CHOICE: the colours are functions here, beside the sizes, so tests read them
    /// without drawing a button.
    ///
    /// CHOICE: small is a look of its own (the outlined button, 36pt high), not a
    /// size every look can take.
    ///
    /// CHOICE: the narrow secondary is a look of its own, with the secondary's colours
    /// and border, so a row of Quit and Check keeps one height and the secondary stays
    /// full width everywhere else.
    ///
    /// Used by: MidadButtonStyle, and MidadButtonStyleTests.
    public enum Kind: CaseIterable, Sendable {
        case primary, secondary, quiet, small, link, secondaryNarrow

        var minHeight: CGFloat {
            switch self {
            case .primary, .secondaryNarrow: 52
            case .secondary, .quiet: Midad.tapTarget
            case .small: 36
            // CHOICE: the link draws no box, but still takes a full-size tap.
            case .link: Midad.tapTarget
            }
        }

        var sidePadding: CGFloat {
            switch self {
            // FUTURE FIX, quiet button padding: the design pads a quiet button
            // 12pt a side, not 20.
            case .primary, .secondary, .quiet, .secondaryNarrow: Midad.space5
            case .small: Midad.space3
            case .link: 0
            }
        }

        /// The corner radius of the box. A quiet button and a link draw no box.
        var cornerRadius: CGFloat {
            switch self {
            case .primary, .secondary, .quiet, .link, .secondaryNarrow: Midad.radiusMd
            case .small: Midad.radiusSm
            }
        }

        var fillsWidth: Bool {
            switch self {
            case .primary, .secondary: true
            case .quiet, .small, .link, .secondaryNarrow: false
            }
        }

        var isUnderlined: Bool { self == .link }

        /// A boxed button moves down 1pt while pressed; a link does not.
        var movesWhenPressed: Bool { self != .link }

        /// The label's colour.
        func labelInk(isEnabled: Bool) -> Color {
            switch (self, isEnabled) {
            case (.primary, true): Midad.onAction
            // A disabled primary keeps a readable label on its grey fill.
            case (.primary, false): Midad.inkMuted
            case (.secondary, true), (.small, true), (.link, true), (.secondaryNarrow, true): Midad.ink
            case (.quiet, true): Midad.inkMuted
            case (.secondary, false), (.quiet, false), (.small, false), (.link, false),
                 (.secondaryNarrow, false): Midad.inkFaint
            }
        }

        /// The box's fill: clear for a look with no box, and for a disabled
        /// outlined button.
        func fill(isEnabled: Bool) -> Color {
            switch (self, isEnabled) {
            case (.primary, true): Midad.action
            // A disabled primary keeps its shape but loses its fill.
            case (.primary, false): Midad.fill
            case (.secondary, true), (.small, true), (.secondaryNarrow, true): Midad.raised
            case (.secondary, false), (.small, false), (.secondaryNarrow, false), (.quiet, _), (.link, _): .clear
            }
        }

        /// The box's border, or nil for a quiet button or a link, which draw no box.
        func border(isEnabled: Bool) -> (color: Color, style: StrokeStyle)? {
            switch (self, isEnabled) {
            case (.quiet, _), (.link, _): nil
            case (.primary, true): (Midad.action, StrokeStyle(lineWidth: 1))
            case (.primary, false): (Midad.fill, StrokeStyle(lineWidth: 1))
            case (.secondary, true), (.small, true), (.secondaryNarrow, true):
                (Midad.lineStrong, StrokeStyle(lineWidth: 1))
            // A dashed border (not a faded button) reads as "not available".
            case (.secondary, false), (.small, false), (.secondaryNarrow, false):
                (Midad.lineStrong, StrokeStyle(lineWidth: 1, dash: [4, 3]))
            }
        }
    }

    let kind: Kind
    /// A ButtonStyle can't see whether its button is disabled, so read it from the
    /// environment.
    @Environment(\.isEnabled) private var isEnabled

    public func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: kind.cornerRadius, style: .continuous)
        return configuration.label
            // CHOICE: the small button and the link use `headline`, the style for
            // button labels. The design sets them at 15pt, which no type style holds.
            .typeStyle(.headline)
            .multilineTextAlignment(.center)
            .underline(kind.isUnderlined, color: Midad.lineStrong)
            .padding(.horizontal, kind.sidePadding)
            .frame(minHeight: kind.minHeight)
            .frame(maxWidth: kind.fillsWidth ? .infinity : nil)
            .foregroundStyle(kind.labelInk(isEnabled: isEnabled))
            .background(kind.fill(isEnabled: isEnabled), in: shape)
            .overlay {
                if let border = kind.border(isEnabled: isEnabled) {
                    shape.strokeBorder(border.color, style: border.style)
                }
            }
            // CHOICE: every button takes the tap across its whole box, a quiet one
            // and a link included, not only on its text.
            .contentShape(shape)
            // Pressing moves the button down 1pt, quickly.
            .offset(y: configuration.isPressed && kind.movesWhenPressed ? 1 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

// MARK: - Previews

@MainActor private func buttonSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        Button("View the table") {}.buttonStyle(.midadPrimary)
        Button("Check") {}.buttonStyle(.midadPrimary).disabled(true)
        Button("Compare charts") {}.buttonStyle(.midadSecondary)
        Button("Compare charts") {}.buttonStyle(.midadSecondary).disabled(true)
        HStack(spacing: Midad.space3) {
            Button("Quit") {}.buttonStyle(.midadSecondaryNarrow)
            Button("Check") {}.buttonStyle(.midadPrimary)
        }
        Button("Not now") {}.buttonStyle(.midadQuiet)
        HStack(spacing: Midad.space3) {
            Button("Edit") {}.buttonStyle(.midadSmall)
            Button("Edit") {}.buttonStyle(.midadSmall).disabled(true)
        }
        HStack(spacing: Midad.space3) {
            Button("See the table") {}.buttonStyle(.midadLink)
            Button("See the table") {}.buttonStyle(.midadLink).disabled(true)
        }
    }
    .frame(width: 340)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Buttons · every style", traits: .sizeThatFitsLayout) { buttonSamples() }

#Preview("Buttons · Night", traits: .sizeThatFitsLayout) {
    buttonSamples().preferredColorScheme(.dark)
}

#Preview("Buttons · largest text", traits: .sizeThatFitsLayout) {
    buttonSamples().environment(\.dynamicTypeSize, .accessibility5)
}
