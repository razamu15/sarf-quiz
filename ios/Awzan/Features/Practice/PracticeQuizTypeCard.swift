// One kind of quiz as a Practice card: its name with its Arabic beside it, one line on what it asks, and whether it is chosen.

import SwiftUI

// CHOICE: drawn here, in the Practice folder, from plain words: the design system
// has no quiz-type card, and only this screen draws one.
/// A card the student taps to choose the kind of quiz. The chosen card is filled.
///
///     Parse the word                 تَحْلِيل صَرْفِي
///     You see a word — name its form, tense, iʿrāb, voice and doer.
///
/// Used by: PracticeQuizTypeSection, which makes four of them from the draft; its tests.
struct PracticeQuizTypeCard: View {
    /// The type's name: `Parse the word`.
    let name: String
    /// Its Arabic: `تَحْلِيل صَرْفِي`.
    let arabic: String
    /// One line on what a question of the type looks like.
    let summary: String
    /// The draft's quiz type.
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        Button(action: action) {
            // CHOICE: the design's own 2pt and 6pt inside the card, not spacing tokens.
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(name.bidiIsolated)
                        // CHOICE: `label` (13/600), the nearest style; the design sets the
                        // name at 14/18 · 600.
                        .typeStyle(.label)
                        .foregroundStyle(isSelected ? Midad.onSelect : Midad.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Text(arabic.bidiIsolated)
                        // CHOICE: `arabicLabel` (19/30), the nearest style; the design sets
                        // the Arabic at 17/26.
                        .typeStyle(.arabicLabel)
                        .foregroundStyle(isSelected ? Midad.onSelect : Midad.inkMuted)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(summary.bidiIsolated)
                    // CHOICE: `caption` (12/16 · 500), the nearest style; the design sets the
                    // line at 11/15 · 400.
                    .typeStyle(.caption)
                    // The design's on-select ink at 78% under a chosen card's name.
                    .foregroundStyle(isSelected ? Midad.onSelect.opacity(0.78) : Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, Midad.space3)
            // Fills its cell, so the two cards of a row are one height.
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(isSelected ? Midad.select : Midad.raised)
            .overlay(shape.strokeBorder(isSelected ? Midad.selectLine : Midad.lineStrong, lineWidth: 1))
            .clipShape(shape)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // The name leads, and the Arabic sits at the far end, whatever the phone's language.
        .environment(\.layoutDirection, .leftToRight)
    }
}

#if DEBUG
/// Two cards side by side, the first chosen.
///
/// Used by: the two previews below.
@MainActor private func cardSamples() -> some View {
    HStack(spacing: Midad.space2) {
        PracticeQuizTypeCard(
            name: "Parse the word", arabic: "تَحْلِيل صَرْفِي",
            summary: "You see a word — name its form, tense, iʿrāb, voice and doer.",
            isSelected: true) {}
        PracticeQuizTypeCard(
            name: "Match the meaning", arabic: "مِنَ المَعْنَى",
            summary: "You read an English meaning — choose the Arabic word that says it.",
            isSelected: false) {}
    }
    .fixedSize(horizontal: false, vertical: true)
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("PracticeQuizTypeCard · chosen and not, Paper", traits: .sizeThatFitsLayout) { cardSamples() }

#Preview("PracticeQuizTypeCard · chosen and not, Night", traits: .sizeThatFitsLayout) {
    cardSamples().preferredColorScheme(.dark)
}
#endif
