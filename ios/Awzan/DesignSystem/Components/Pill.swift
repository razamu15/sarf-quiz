// A read-only capsule naming one fact: a step of a recipe, a question kind, a count.

import SwiftUI

/// A label in a capsule, never tappable. English first, then an optional Arabic
/// half in its own isolated slot: `present مُضَارِع`, `Form I`, `5 words`.
///
/// Used by: PromptCard, for its recipe; DrillCard, for the drill's facts; SetupBar,
/// for the live kinds; the gallery's SharedPiecesBench; and PillTests.
public struct Pill: View {
    private let english: String
    private let arabic: String?
    private let isTicked: Bool

    @ScaledMetric(relativeTo: .footnote) private var tickSize: CGFloat = 11
    // CHOICE: the design's own numbers (30pt high, 10pt sides, a 6pt gap), not
    // rounded to the spacing scale.
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 30

    /// - Parameters:
    ///   - english: the English half, or the whole label: `Form I`.
    ///   - arabic: the Arabic half, if the fact has one: `مُضَارِع`.
    ///   - isTicked: draws a ✓ before the English, for a fact that is in.
    public init(_ english: String, arabic: String? = nil, isTicked: Bool = false) {
        self.english = english
        self.arabic = arabic
        self.isTicked = isTicked
    }

    public var body: some View {
        HStack(spacing: 6) {
            if isTicked {
                // CHOICE: the tick is the verdict tick, in `correct`, as the design
                // ticks the kinds a setup asks.
                VerdictMark.tick.image(size: tickSize)
                    .accessibilityHidden(true)
            }
            Text(english.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.ink)
            if let arabic {
                Text(arabic.bidiIsolated)
                    // CHOICE: `arabicLabel` (19/30), the style for a pill's Arabic.
                    // The design's pill sets it at 18/28.
                    .typeStyle(.arabicLabel)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 10)
        // CHOICE: every pill is 30pt high, with Arabic or without, so a row of them is
        // even. The Arabic's own line is taller (39pt in this font) and is centred on
        // the pill; a low mark, as under مَاضٍ, can reach just past the edge.
        .fixedSize(horizontal: false, vertical: true)
        .frame(height: height)
        .background(Midad.fill, in: Capsule())
        // The halves always run English first, Arabic second.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
        // The tick says the fact is in, not that an answer was right.
        .accessibilityAddTraits(isTicked ? .isSelected : [])
    }
}

// MARK: - Previews

@MainActor private func pillSamples() -> some View {
    FlowLayout {
        Pill("Form I")
        Pill("present", arabic: "مُضَارِع")
        Pill("maʿrūf", arabic: "مَعْلُوم")
        Pill("he", arabic: "هُوَ")
        Pill("5 words")
        Pill("Tense", isTicked: true)
        Pill("doer noun", arabic: "اسْم فَاعِل", isTicked: true)
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Pill · every look", traits: .sizeThatFitsLayout) { pillSamples() }

#Preview("Pill · Night", traits: .sizeThatFitsLayout) {
    pillSamples().preferredColorScheme(.dark)
}

#Preview("Pill · largest text", traits: .sizeThatFitsLayout) {
    pillSamples().environment(\.dynamicTypeSize, .accessibility5)
}
