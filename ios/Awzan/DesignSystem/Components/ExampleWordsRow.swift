// A few Arabic words in a row, read right to left, each in a light box or bare.

import SwiftUI

/// The first words of a table, so a student knows it by sight. The first word is the
/// rightmost, and a word that does not fit goes to the next line whole.
///
///     ExampleWordsRow(["كَتَبَ", "كَتَبَا", "كَتَبُوا"], look: .boxes)
///
/// Used by: TopicCard; TopicsStartCard; the gallery's CoverageComponentsBench; ExampleWordsRowTests.
public struct ExampleWordsRow: View {
    private let words: [String]
    private let look: ExampleWordsLook

    /// - Parameter words: in reading order, first word first.
    public init(_ words: [String], look: ExampleWordsLook) {
        self.words = words
        self.look = look
    }

    public var body: some View {
        FlowLayout(spacing: look == .plain ? Midad.space4 : Midad.space2, isRightToLeft: true) {
            ForEach(words.indices, id: \.self) { index in
                word(words[index])
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func word(_ arabic: String) -> some View {
        let text = Text(arabic.bidiIsolated)
            .typeStyle(.arabicCell)
            .foregroundStyle(Midad.ink)
            .fixedSize()
        if let boxFill = look.boxFill {
            text
                .padding(.horizontal, Midad.space3)
                .background(boxFill, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
        } else {
            text
        }
    }
}

// MARK: - Previews

#Preview("ExampleWordsRow", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.exampleWords.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ExampleWordsRow · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.exampleWords.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ExampleWordsRow · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.exampleWords.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
