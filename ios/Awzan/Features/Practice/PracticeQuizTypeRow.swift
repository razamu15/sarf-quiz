// One kind of quiz as a row of Practice's question card: a round mark, its name with its Arabic, and, when chosen, one line on what it asks.

import SwiftUI

// CHOICE: drawn here, in the Practice folder, from plain words: the design system
// has no single-choice row, and only this card draws one.
/// A row the student taps to choose the kind of quiz. The chosen row fills its mark
/// and says what a question of that kind asks.
///
///     ◉  Parse the word  تَحْلِيل صَرْفِي
///        You see a word — name its form, tense, iʿrāb, voice and doer.
///     ○  Write the word  صِيَاغَة
///
/// Used by: PracticeQuizTypeSection, which makes four of them from the draft; its tests.
struct PracticeQuizTypeRow: View {
    /// The type's name: `Parse the word`.
    let name: String
    /// Its Arabic: `تَحْلِيل صَرْفِي`.
    let arabic: String
    /// One line on what a question of the type asks, shown while it is chosen.
    let summary: String
    /// The draft's quiz type.
    let isSelected: Bool
    let action: () -> Void

    // CHOICE: the design's 22pt mark and 8pt dot, not spacing tokens.
    @ScaledMetric(relativeTo: .body) private var markSize: CGFloat = 22
    @ScaledMetric(relativeTo: .body) private var dotSize: CGFloat = 8

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At the accessibility text sizes the Arabic goes under the name, so neither is
        // squeezed into a column beside the other.
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let words = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Midad.space2))
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: isLarge ? .top : .center, spacing: Midad.space3) {
                    mark
                    words {
                        Text(name.bidiIsolated)
                            // CHOICE: `body` in semibold, the nearest style; the design
                            // sets the name at 15.5/22 · 600.
                            .typeStyle(.body)
                            .fontWeight(.semibold)
                            .foregroundStyle(Midad.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(arabic.bidiIsolated)
                            .typeStyle(.arabicLabel)
                            .foregroundStyle(Midad.inkMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                if isSelected {
                    Text(summary.bidiIsolated)
                        // CHOICE: `caption`, as a hint is set; the design sets it at 13/18.
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        // Under the name, past the mark.
                        .padding(.leading, markSize + Midad.space3)
                }
            }
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // The mark leads, and the Arabic follows the name, whatever the phone's language.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// An empty ring, or a filled one with a dot while chosen.
    private var mark: some View {
        ZStack {
            Circle()
                .fill(isSelected ? Midad.select : Color.clear)
            Circle()
                .strokeBorder(isSelected ? Midad.selectLine : Midad.lineStrong, lineWidth: 1.5)
            if isSelected {
                Circle()
                    .fill(Midad.onSelect)
                    .frame(width: dotSize, height: dotSize)
            }
        }
        .frame(width: markSize, height: markSize)
        .accessibilityHidden(true)
    }
}

#if DEBUG
/// Two rows, the first chosen.
///
/// Used by: the two previews below.
@MainActor private func rowSamples() -> some View {
    VStack(spacing: 0) {
        PracticeQuizTypeRow(
            name: "Parse the word", arabic: "تَحْلِيل صَرْفِي",
            summary: "You see a word — name its form, tense, iʿrāb, voice and doer.",
            isSelected: true) {}
        PracticeQuizTypeRow(
            name: "Match the meaning", arabic: "مِنَ المَعْنَى",
            summary: "You read an English meaning — choose the Arabic word that says it.",
            isSelected: false) {}
    }
    .frame(width: 318)
    .padding(Midad.space5)
    .background(Midad.raised)
}

#Preview("PracticeQuizTypeRow · chosen and not, Paper", traits: .sizeThatFitsLayout) { rowSamples() }

#Preview("PracticeQuizTypeRow · chosen and not, Night", traits: .sizeThatFitsLayout) {
    rowSamples().preferredColorScheme(.dark)
}
#endif
