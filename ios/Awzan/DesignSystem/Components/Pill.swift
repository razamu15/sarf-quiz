// A read-only capsule naming one fact: a step of a recipe, a question kind, a count.

import SwiftUI

/// A label in a capsule, never tappable. English first, then an optional Arabic
/// half in its own isolated slot: `present مُضَارِع`, `Form I`, `5 words`. A mark may
/// come first: `✓ Tense`, `✕ Voice`.
///
/// Used by: PromptCard, for its recipe; SetupAsksBlockChips, for the kinds asked;
/// AnswerSheetWrongRows, for the rows answered wrong; DisclosureCard, for a card's
/// answer (faint while the card is unavailable); the gallery's SharedPiecesBench; and PillTests.
public struct Pill: View {
    private let english: String
    private let arabic: String?
    private let mark: VerdictMark?
    private let isEnabled: Bool

    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 11
    // CHOICE: the design's own numbers (30pt high, 10pt sides, a 6pt gap), not
    // rounded to the spacing scale.
    @ScaledMetric(relativeTo: .footnote) private var height: CGFloat = 30

    /// - Parameters:
    ///   - english: the English half, or the whole label: `Form I`.
    ///   - arabic: the Arabic half, if the fact has one: `مُضَارِع`.
    ///   - mark: drawn before the English: ✓ for a fact that is in, ✕ for a row answered
    ///     wrong; nil draws none.
    ///   - isEnabled: false draws the words faint, for a fact that is kept but does not apply.
    public init(_ english: String, arabic: String? = nil, mark: VerdictMark? = nil, isEnabled: Bool = true) {
        self.english = english
        self.arabic = arabic
        self.mark = mark
        self.isEnabled = isEnabled
    }

    /// A pill from its words worked out ahead: `PillLabel("Sound", arabic: "سَالِم")`.
    public init(_ label: PillLabel, isEnabled: Bool = true) {
        self.init(label.english, arabic: label.arabic, isEnabled: isEnabled)
    }

    public var body: some View {
        // CHOICE: a pill too wide for its line, as at the accessibility text sizes, puts
        // its Arabic under its English and wraps its words, rather than run past the edge.
        ViewThatFits(in: .horizontal) {
            capsule(halves: AnyLayout(HStackLayout(spacing: 6)), wraps: false)
            capsule(halves: AnyLayout(VStackLayout(alignment: .leading, spacing: 2)), wraps: true)
        }
        // The halves always run English first, Arabic second.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
        .accessibilityValue(mark == .cross ? VerdictMark.cross.accessibilityName : "")
        // The tick says the fact is in, not that an answer was right.
        .accessibilityAddTraits(mark == .tick ? .isSelected : [])
    }

    /// The pill with its halves side by side on one line, or stacked and free to wrap.
    private func capsule(halves: AnyLayout, wraps: Bool) -> some View {
        halves {
            HStack(spacing: 6) {
                if let mark {
                    // CHOICE: the tick is the verdict tick, in `correct`, as the design
                    // ticks the kinds a setup asks; the cross is the one a wrong row shows.
                    mark.image(size: markSize)
                        .accessibilityHidden(true)
                }
                Text(english.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(isEnabled ? Midad.ink : Midad.inkFaint)
            }
            if let arabic {
                Text(arabic.bidiIsolated)
                    // CHOICE: `arabicLabel` (19/30), the style for a pill's Arabic.
                    // The design's pill sets it at 18/28.
                    .typeStyle(.arabicLabel)
                    .foregroundStyle(isEnabled ? Midad.inkMuted : Midad.inkFaint)
            }
        }
        .lineLimit(wraps ? nil : 1)
        .multilineTextAlignment(.leading)
        .padding(.horizontal, wraps ? Midad.space3 : 10)
        .padding(.vertical, wraps ? Midad.space1 : 0)
        // CHOICE: every pill is 30pt high, with Arabic or without, so a row of them is
        // even. The Arabic's own line is taller (39pt in this font) and is centred on
        // the pill; a low mark, as under مَاضٍ, can reach just past the edge.
        .fixedSize(horizontal: false, vertical: true)
        .frame(minHeight: height, maxHeight: wraps ? nil : height)
        // A stacked pill has rounded corners, not round ends, so its second line is not
        // cut by the curve.
        .background(Midad.fill, in: wraps ? AnyShape(RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous))
                                          : AnyShape(Capsule()))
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
        Pill("Tense", mark: .tick)
        Pill("doer noun", arabic: "اسْم فَاعِل", mark: .tick)
        Pill("Voice", mark: .cross)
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
