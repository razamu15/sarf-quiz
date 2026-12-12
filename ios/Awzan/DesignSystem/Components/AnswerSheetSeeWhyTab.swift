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
    @ViewBuilder private var chevron: some View {
        let image = Image(systemName: "chevron.up")
            .font(.system(size: chevronSize, weight: .semibold))
            .accessibilityHidden(true)
        if reduceMotion || holdsStill {
            image
        } else {
            image.phaseAnimator(Bounce.allCases) { chevron, bounce in
                chevron.offset(y: bounce.offset)
            } animation: { bounce in
                bounce.motion
            }
        }
    }

    /// The chevron's bounce, one step at a time: up quickly, down with a small spring,
    /// then a rest before the next.
    private enum Bounce: CaseIterable {
        case resting, lifted, landed

        /// How far up the chevron stands, in points.
        var offset: CGFloat {
            switch self {
            case .resting, .landed: 0
            case .lifted: -Midad.space1
            }
        }

        /// The motion into this step.
        var motion: Animation {
            switch self {
            case .lifted: .easeOut(duration: 0.25)
            case .landed: .spring(duration: 0.45, bounce: 0.5)
            // Landed and resting stand at the same place, so this is the pause.
            case .resting: .linear(duration: 0.9)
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
