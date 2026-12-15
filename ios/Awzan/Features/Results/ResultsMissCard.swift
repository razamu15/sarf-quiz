// One miss card: the word and its reading, then what was said beside what was right, each line opening its pop-up.

import SwiftUI

/// One wrong answer as a short card: the word, large, at left, and its reading at
/// right; then what you said beside what it is, a line per row missed on a parse card,
/// or the word as you wrote it, the letter that differs marked in it and in the right
/// word. Each line is a button that opens its pop-up; the first carries the word with it.
///
///     يَضْمَنَانِ                 “they two (m) are or become responsible”
///     Form — you said Form II; it is Form I.                              ›
///     Pronoun — you said he; it is they two (m).                          ›
///
/// Used by: ResultsMissesSection, for each miss.
struct ResultsMissCard: View {
    let miss: ResultsModel.Miss
    /// What a line does: open its pop-up, by the line's place on the card.
    let openLine: (Int) -> Void

    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 12

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<miss.lineCount, id: \.self) { index in
                Button { openLine(index) } label: {
                    VStack(alignment: .leading, spacing: Midad.space1) {
                        if index == 0 { wordAndReading }
                        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                            line(index)
                            Image(systemName: "chevron.right")
                                .font(.system(size: chevronSize, weight: .semibold))
                                .foregroundStyle(Midad.inkFaint)
                                .accessibilityHidden(true)
                        }
                    }
                    .padding(.vertical, Midad.space1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, Midad.space2)
        .padding(.horizontal, Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
    }

    /// The word at left and its reading at right, whichever way the page reads.
    ///
    /// Used by: the body, over the first line.
    private var wordAndReading: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            word
                .foregroundStyle(Midad.ink)
                .fixedSize()
            Spacer(minLength: 0)
            if let readingLine = miss.readingLine {
                Text(readingLine.bidiIsolated)
                    .typeStyle(.gloss)
                    .foregroundStyle(Midad.inkMuted)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The word, large. A typed miss marks the letters where what was written
    /// differs, as the quiz's diff marks them on the right word's line.
    ///
    ///     يَنْصُرُ, يَنْصُ typed   →   رُ marked
    ///     يَنْصُرَ, يَنْصِرُ typed  →   صُ and رَ marked
    ///
    /// Used by: wordAndReading.
    @ViewBuilder
    private var word: some View {
        switch miss.whatWasSaid {
        case .typed(_, let differingClusters):
            SignText(miss.word, marking: differingClusters, style: .arabicTitle, signStyle: .lettersOnTint)
        case .choice, .parse:
            Text(miss.word.bidiIsolated)
                .typeStyle(.arabicTitle)
        }
    }

    // CHOICE: a typed miss says "You wrote" and the word, marked as the quiz's diff
    // marks it; its pop-up shows the two words side by side.
    /// One line: the typed word with its differing letters marked, as the quiz marked
    /// it; otherwise the miss's sentence at that place.
    ///
    /// Used by: the body, for each line.
    @ViewBuilder
    private func line(_ index: Int) -> some View {
        switch miss.whatWasSaid {
        case .typed(let text, let differingClusters):
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(ResultsCopy.youWrote)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                // A word typed shorter than the differing letter shows no mark here; the
                // right word above marks it.
                SignText(text, marking: differingClusters, style: .arabicBody, signStyle: .lettersOnTint)
                    .foregroundStyle(Midad.ink)
                Spacer(minLength: 0)
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityElement(children: .combine)
        case .choice, .parse:
            SaidSentence(phrases: miss.saidSentences[index])
        }
    }
}
