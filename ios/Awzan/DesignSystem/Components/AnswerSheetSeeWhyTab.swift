// The small tab on a short answer sheet's top edge after a miss: an up chevron that bounces, and See why.

import SwiftUI

/// A small capsule with an up chevron and its words, outlined and lettered in
/// `selectLine`, that opens the sheet. It has the Explain button's look, so the two read
/// as one idea: there is more on why it was missed.
///
///       ( ⌃ See why )
///     ───────────────────────── the sheet's top edge
///
/// The chevron bounces gently while the tab is drawn, and stands still under Reduce
/// Motion or where `seeWhyChevronHoldsStill` is set.
///
/// CHOICE: the Explain button's look is written out again here, not shared: that button
/// belongs to the parse rows and carries a lightbulb.
///
/// Used by: AnswerSheet, on its top edge.
struct AnswerSheetSeeWhyTab: View {
    let button: AnswerSheetButton

    @ScaledMetric(relativeTo: .footnote) private var chevronSize: CGFloat = 13
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 28
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.seeWhyChevronHoldsStill) private var holdsStill

    var body: some View {
        Button(action: button.action) {
            HStack(spacing: Midad.space1) {
                chevron
                Text(button.label.bidiIsolated)
                    .typeStyle(.label)
            }
            .foregroundStyle(Midad.selectLine)
            .padding(.leading, Midad.space2)
            .padding(.trailing, Midad.space3)
            .frame(minHeight: height)
            .background(Midad.raised, in: Capsule())
            .overlay(Capsule().strokeBorder(Midad.selectLine, lineWidth: 1.5))
            .contentShape(Rectangle().inset(by: -Midad.space2))
        }
        .buttonStyle(.plain)
        .fixedSize()
    }

    /// The up chevron: bouncing, or still under Reduce Motion or when asked to.
    ///
    /// A keyframe animator moves only the chevron's offset, frame by frame, so the chevron
    /// travels with the sheet when it opens or closes, never behind it.
    @ViewBuilder private var chevron: some View {
        let image = Image(systemName: "chevron.up")
            .font(.system(size: chevronSize, weight: .semibold))
            .accessibilityHidden(true)
        if reduceMotion || holdsStill {
            image
        } else {
            image.keyframeAnimator(initialValue: CGFloat(0), repeating: true) { chevron, lift in
                chevron.offset(y: lift)
            } keyframes: { _ in
                // Up quickly, down with a small spring, then a rest before the next bounce.
                CubicKeyframe(-Midad.space1, duration: 0.25)
                SpringKeyframe(0, duration: 0.45, spring: .init(duration: 0.45, bounce: 0.5))
                LinearKeyframe(0, duration: 0.9)
            }
        }
    }
}

extension EnvironmentValues {
    /// Whether the See why tab's chevron stands still, as under Reduce Motion, which a
    /// view cannot set.
    ///
    /// Used by: AnswerSheetSeeWhyTab; AnswerSheetBench's short page, so its screenshot
    /// settles.
    @Entry var seeWhyChevronHoldsStill = false
}
