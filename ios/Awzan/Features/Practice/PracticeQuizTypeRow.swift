// One kind of quiz as a row of Practice's question card: a round mark, its name with its Arabic, and, when chosen, one line on what it asks.

import SwiftUI

// CHOICE: drawn here, in the Practice folder, from plain words: the design system
// has no single-choice row, and only this card draws one.
/// A row the student taps to choose the kind of quiz. The chosen row fills its mark
/// and says what a question of that kind asks.
///
///     ◉  Break down the word  تَحْلِيل صَرْفِي
///        You see a word — name its form, tense, iʿrāb, voice and doer.
///     ○  Write the word  صِيَاغَة
///
/// Used by: PracticeQuizTypeSection, which makes four of them from the draft; its tests.
struct PracticeQuizTypeRow: View {
    /// The type's name: `Break down the word`.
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // At the accessibility text sizes the Arabic goes under the name, so neither is
        // squeezed into a column beside the other.
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let words = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Midad.space2))
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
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
                Text(summary.bidiIsolated)
                    // CHOICE: `caption`, as a hint is set; the design sets it at 13/18.
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    // Under the name, past the mark.
                    .padding(.leading, markSize + Midad.space3)
                    .padding(.top, 2)
                    // Always laid out, and folded to no height while not chosen, so it
                    // opens and closes with its row instead of appearing in place.
                    .frame(height: isSelected ? nil : 0, alignment: .top)
                    .clipped()
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(!isSelected)
            }
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            // The tapped row moves with the others, not with the button's press.
            .animation(Self.motion(reduceMotion: reduceMotion), value: isSelected)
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
            // Always drawn, so it grows in and shrinks out inside its ring as the row moves.
            Circle()
                .fill(Midad.onSelect)
                .frame(width: dotSize, height: dotSize)
                .scaleEffect(isSelected ? 1 : 0)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: markSize, height: markSize)
        .accessibilityHidden(true)
    }

    // CHOICE: the app's 0.2 s ease, as a Practice card opens; none with Reduce Motion.
    /// How the choice moves from one row to another: the rows shift, one line leaves
    /// and one arrives, one dot shrinks out and one grows in, all together.
    ///
    /// Used by: the row's own label; PracticeQuizTypeSection, around the tap;
    /// PracticeQuizTypeRowTests.
    nonisolated static func motion(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.2)
    }
}

#if DEBUG
/// Two rows, the first chosen.
///
/// Used by: the two previews below.
@MainActor private func rowSamples() -> some View {
    VStack(spacing: 0) {
        PracticeQuizTypeRow(
            name: "Break down the word", arabic: "تَحْلِيل صَرْفِي",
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
