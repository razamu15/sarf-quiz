// One answer to "which of these is you": a name, a word that shows it, and a sentence.

import SwiftUI

/// A card in a set where one is picked. The picked card is tinted and outlined in gold.
///
///     Beginner                                   كَتَبَ
///     I’m new to ṣarf, or still learning my first verb tables.
///
///     LevelCard("Beginner", arabic: "كَتَبَ", sentence: "I’m new to ṣarf…", isPicked: true) { … }
///
/// Used by: the level question (StartingPointLevelQuestion); the gallery's
/// CoverageComponentsBench; LevelCardTests.
public struct LevelCard: View {
    private let name: String
    private let arabic: String?
    private let sentence: String
    private let isPicked: Bool
    private let pick: () -> Void

    /// - Parameter arabic: the word that shows it; nil draws none.
    public init(_ name: String, arabic: String?, sentence: String, isPicked: Bool, pick: @escaping () -> Void) {
        self.name = name
        self.arabic = arabic
        self.sentence = sentence
        self.isPicked = isPicked
        self.pick = pick
    }

    public var body: some View {
        Button(action: pick) {
            VStack(alignment: .leading, spacing: 0) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Midad.space3) {
                        nameText
                        Spacer(minLength: 0)
                        arabicText
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        nameText
                        arabicText.frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                Text(sentence.leftToRightLine)
                    .typeStyle(.body)
                    .foregroundStyle(isPicked ? Midad.ink : Midad.inkMuted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding([.horizontal, .bottom], Midad.space4)
            // The Arabic's tall line already leaves room above it.
            .padding(.top, Midad.space2)
            .outlinedCardSurface(isPicked: isPicked)
            .environment(\.layoutDirection, .leftToRight)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    private var nameText: some View {
        Text(name.bidiIsolated)
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder private var arabicText: some View {
        if let arabic {
            Text(arabic.bidiIsolated)
                .typeStyle(.arabicTitle)
                .foregroundStyle(isPicked ? Midad.ink : Midad.inkMuted)
                .fixedSize()
        }
    }
}

// MARK: - Previews

#Preview("LevelCard", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.levelCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("LevelCard · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.levelCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("LevelCard · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.levelCards.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
