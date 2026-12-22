// The square before an answer on a set that takes several picks: empty, or ticked once picked.

import SwiftUI

/// The tick box drawn before every answer of a `many` set from the first draw, so
/// the student sees before tapping that several may be right. Empty until picked,
/// then ticked. On a chip the colours swap, because a picked chip is already filled
/// with `select`.
///
///     TickBox(isTicked: true, surface: .option)   // a filled box with a tick
///
/// Used by: Chip's answer role and AnswerOptionButton, which draw it; TickBoxTests.
public struct TickBox: View {
    private let isTicked: Bool
    private let surface: AnswerSurface
    private let gradedInk: Color?

    @ScaledMetric private var side: CGFloat
    @ScaledMetric private var tickSize: CGFloat

    /// - Parameter gradedInk: the colour of a graded box's edge and tick, over no fill of
    ///   its own; nil, as when left out, draws the box as it is before grading.
    public init(isTicked: Bool, surface: AnswerSurface, gradedInk: Color? = nil) {
        self.isTicked = isTicked
        self.surface = surface
        self.gradedInk = gradedInk
        _side = ScaledMetric(wrappedValue: Self.side(on: surface), relativeTo: .footnote)
        _tickSize = ScaledMetric(wrappedValue: Self.tickSize(on: surface), relativeTo: .footnote)
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous)
        shape.fill(gradedInk == nil ? Self.fill(isTicked: isTicked, on: surface) : .clear)
            .overlay(shape.strokeBorder(gradedInk ?? Self.border(isTicked: isTicked, on: surface), lineWidth: 1.5))
            .overlay {
                if isTicked {
                    Image(systemName: "checkmark")
                        .font(.system(size: tickSize, weight: .bold))
                        .foregroundStyle(gradedInk ?? Self.tickInk(on: surface))
                }
            }
            .frame(width: side, height: side)
            // The answer's own traits say whether it is ticked.
            .accessibilityHidden(true)
    }

    /// Whether an answer's box is ticked: once it is picked, and still once graded.
    ///
    ///     TickBox.isTicked(for: .picked)   // true
    ///
    /// CHOICE: one function decides the tick, and the chip and the option both ask
    /// it, so the two can't tick different answers.
    ///
    /// Used by: ChipRole and AnswerOptionButton, which draw the box; TickBoxTests.
    nonisolated static func isTicked(for state: AnswerState) -> Bool {
        state.wasPicked
    }

    // MARK: - The look

    /// The box's side: 22pt beside an option's Arabic, 18pt in a chip.
    ///
    /// Used by: the init, for the scaled side; TickBoxTests.
    static func side(on surface: AnswerSurface) -> CGFloat {
        switch surface {
        case .option: 22
        case .chip: 18
        }
    }

    // CHOICE: the tick's point size is picked by eye to fill the box as the design's
    // drawn tick does (14pt in 22, 12pt in 18); an SF Symbol is a little wider than
    // its point size.
    /// The tick's point size, before Dynamic Type.
    ///
    /// Used by: the init, for the scaled size.
    static func tickSize(on surface: AnswerSurface) -> CGFloat {
        switch surface {
        case .option: 13
        case .chip: 11
        }
    }

    /// The box's fill: `raised` while empty; once ticked, `select` on an option and
    /// `onSelect` on a chip, so it shows against the chip's own `select` fill.
    ///
    /// Used by: the body, and TickBoxTests.
    static func fill(isTicked: Bool, on surface: AnswerSurface) -> Color {
        switch (isTicked, surface) {
        case (false, _): Midad.raised
        case (true, .option): Midad.select
        case (true, .chip): Midad.onSelect
        }
    }

    /// The box's border once ticked: `selectLine` round the gold box on an option, so
    /// its edge shows on the picked option's tint; `onSelect` on a chip, like its fill.
    ///
    /// Used by: the body, and TickBoxTests.
    static func border(isTicked: Bool, on surface: AnswerSurface) -> Color {
        switch (isTicked, surface) {
        case (false, _): Midad.lineStrong
        case (true, .option): Midad.selectLine
        case (true, .chip): Midad.onSelect
        }
    }

    /// The tick's colour: the opposite of the ticked fill.
    ///
    /// Used by: the body, and TickBoxTests.
    static func tickInk(on surface: AnswerSurface) -> Color {
        switch surface {
        case .option: Midad.onSelect
        case .chip: Midad.select
        }
    }
}

// MARK: - Previews

@MainActor private func tickBoxSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        HStack(spacing: Midad.space3) {
            TickBox(isTicked: false, surface: .option)
            TickBox(isTicked: true, surface: .option)
        }
        // A chip's box sits on the chip's fill: raised while empty, select once picked.
        HStack(spacing: Midad.space3) {
            TickBox(isTicked: false, surface: .chip)
                .padding(Midad.space2)
                .background(Midad.raised)
            TickBox(isTicked: true, surface: .chip)
                .padding(Midad.space2)
                .background(Midad.select)
        }
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("TickBox · empty and ticked, both surfaces", traits: .sizeThatFitsLayout) { tickBoxSamples() }

#Preview("TickBox · Night", traits: .sizeThatFitsLayout) {
    tickBoxSamples().preferredColorScheme(.dark)
}

#Preview("TickBox · largest text", traits: .sizeThatFitsLayout) {
    tickBoxSamples().environment(\.dynamicTypeSize, .accessibility5)
}
