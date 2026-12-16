// The length capsule and the gold Start capsule that float over Practice, above the tab bar, with a fade behind them.

import SwiftUI

/// Whether Start can run, and if not, the line that says why.
///
///     .ready
///     .blocked(reason: "Nothing — widen the selection")
///
/// Used by: FloatingStartRow; PracticeStartRowSection, which decides it from the count.
public enum StartAvailability: Equatable, Sendable {
    case ready
    case blocked(reason: String)
}

/// A part of the floating row, which a guide can light or blur.
///
///     leadingButton     the round button at the row's start
///     lengthAndStart    the length capsule and Start, together
///     blockedReason     the line above the row saying why Start is off
///
/// Used by: FloatingStartRow (reports where the first two are, blurs any), PracticeStartRowSection
/// (hands them to the Practice tour).
public enum FloatingStartRowPart: Hashable, Sendable {
    case leadingButton
    case lengthAndStart
    case blockedReason
}

/// How many to play and Start, floating over the page: an optional round icon button,
/// a raised capsule of lengths and a gold Start capsule filling the rest of the row. No band sits behind them,
/// only a fade from clear to the page's ground, so the page reads up to the row.
/// While Start can't run, one muted line on a small capsule above the row says why,
/// and Start is off.
///
///                    ( Nothing — widen the selection )
///     (i) ( 5 | 15 | ∞ )  (          Start           )
///
/// Used by: PracticeStartRowSection, which Practice floats above the tab bar; the
/// gallery's PracticeHomeBench; and FloatingStartRowTests.
public struct FloatingStartRow<Length: Hashable>: View {
    private let availability: StartAvailability
    private let leadingButton: IconAction?
    private let leadingButtonLook: FloatingIconButtonLook
    private let lengthLabel: String
    private let lengths: [Segment<Length>]
    @Binding private var length: Length
    private let startLabel: String
    private let start: () -> Void
    private let reportFrame: @MainActor (FloatingStartRowPart, CGRect?) -> Void
    private let blurredParts: Set<FloatingStartRowPart>

    /// - Parameters:
    ///   - leadingButton: a round button as tall as Start at the row's start, its label
    ///     spoken only; nil draws none.
    ///   - leadingButtonLook: plain, or gold while it is the place to look.
    ///   - lengthLabel: what a screen reader calls the lengths: `How many`.
    ///   - startLabel: Start's only words: `Start`.
    ///   - reportFrame: told where the leading button and the length and Start are on
    ///     screen as they move, and nil when one goes.
    ///   - blurredParts: blurred, as behind a guide's box.
    public init(availability: StartAvailability, leadingButton: IconAction? = nil,
                leadingButtonLook: FloatingIconButtonLook = .plain, lengthLabel: String,
                lengths: [Segment<Length>], length: Binding<Length>, startLabel: String,
                start: @escaping () -> Void,
                reportFrame: @escaping @MainActor (FloatingStartRowPart, CGRect?) -> Void = { _, _ in },
                blurredParts: Set<FloatingStartRowPart> = []) {
        self.availability = availability
        self.leadingButton = leadingButton
        self.leadingButtonLook = leadingButtonLook
        self.lengthLabel = lengthLabel
        self.lengths = lengths
        self._length = length
        self.startLabel = startLabel
        self.start = start
        self.reportFrame = reportFrame
        self.blurredParts = blurredParts
    }

    /// The row's height above the fade: Start's, which the length capsule matches.
    static var rowHeight: CGFloat { MidadButtonStyle.Kind.primary.minHeight }

    /// How tall the fade behind the row is, from the tab bar up.
    static var fadeHeight: CGFloat { 96 }

    public var body: some View {
        VStack(spacing: Midad.space2) {
            if case .blocked(let reason) = availability {
                blockedLine(reason)
                    .blurred(blurredParts.contains(.blockedReason))
            }
            HStack(spacing: Midad.space3) {
                if let leadingButton {
                    FloatingIconButton(leadingButton, size: Self.rowHeight, look: leadingButtonLook)
                        .reportingFrame(.leadingButton, to: reportFrame)
                        .blurred(blurredParts.contains(.leadingButton))
                }
                HStack(spacing: Midad.space3) {
                    FloatingLengthCapsule(lengths, selection: $length, height: Self.rowHeight)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel(lengthLabel)
                    Button(startLabel, action: start)
                        .buttonStyle(FloatingStartStyle())
                        .disabled(availability != .ready)
                }
                .reportingFrame(.lengthAndStart, to: reportFrame)
                .blurred(blurredParts.contains(.lengthAndStart))
            }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.bottom, Midad.space3)
        .frame(maxWidth: .infinity)
        .background(alignment: .bottom) {
            // CHOICE: the fade reaches past the row's top, so a line scrolling under
            // the row has already faded before it meets a button.
            LinearGradient(stops: [.init(color: Midad.ground.opacity(0), location: 0),
                                   .init(color: Midad.ground, location: 0.78)],
                           startPoint: .top, endPoint: .bottom)
                .frame(minHeight: Self.fadeHeight)
                .padding(.top, -Midad.space8)
                .allowsHitTesting(false)
        }
        // The lengths always run left to right, as on every segmented row.
        .environment(\.layoutDirection, .leftToRight)
    }

    // CHOICE: muted, not `wrong`: an empty setup is a state to widen, not a mistake.
    /// The line saying why Start is off, on a small raised capsule so it reads over
    /// the page.
    private func blockedLine(_ reason: String) -> some View {
        Text(reason)
            .typeStyle(.label)
            .foregroundStyle(Midad.inkMuted)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Midad.space3)
            .padding(.vertical, Midad.space1)
            .background(Midad.raised, in: Capsule())
            .overlay { Capsule().strokeBorder(Midad.line, lineWidth: 1) }
            .midadShadow(.raised, in: Capsule())
    }
}

private extension View {
    /// Tells `report` where this part is on screen as it moves, and nil when it goes.
    func reportingFrame(_ part: FloatingStartRowPart,
                        to report: @escaping @MainActor (FloatingStartRowPart, CGRect?) -> Void) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { report(part, $0) }
            .onDisappear { report(part, nil) }
    }

    /// Blurred by the pop-ups' blur while `isBlurred`.
    func blurred(_ isBlurred: Bool) -> some View {
        blur(radius: isBlurred ? Midad.popUpBlur : 0)
    }
}

/// Start as a capsule: the primary button's colours, height and enabled and disabled
/// looks, in a capsule's shape so it floats as the length capsule does.
///
/// Used by: FloatingStartRow.
private struct FloatingStartStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let kind = MidadButtonStyle.Kind.primary
        return configuration.label
            .typeStyle(.headline)
            .padding(.horizontal, kind.sidePadding)
            .frame(maxWidth: .infinity, minHeight: kind.minHeight)
            .foregroundStyle(kind.labelInk(isEnabled: isEnabled))
            .background(kind.fill(isEnabled: isEnabled), in: Capsule())
            .overlay {
                if let border = kind.border(isEnabled: isEnabled) {
                    Capsule().strokeBorder(border.color, style: border.style)
                }
            }
            .midadShadow(.sheet, in: Capsule())
            .contentShape(Capsule())
            .offset(y: configuration.isPressed ? 1 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

// MARK: - Previews

#Preview("FloatingStartRow · ready, and blocked", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.startRowPage.frame(width: 390).background(Midad.ground)
}

#Preview("FloatingStartRow · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.startRowPage.frame(width: 390).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("FloatingStartRow · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.startRowPage.frame(width: 390).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
