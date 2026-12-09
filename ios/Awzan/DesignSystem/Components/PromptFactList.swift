// The facts of the word a prompt card asks for, one row each: the fact's name on the left, its value on the right.

import SwiftUI

/// A list of named facts with a hairline above and between the rows. Each row has the
/// fact's name in muted label text on the left, and its value on the right, English
/// in ink then Arabic in muted ink.
///
///     Form    I
///     Tense   present  مُضَارِع
///     Pronoun he  هُوَ
///
/// Used by: PromptCard, for its `spec` layout; PromptFactListTests.
struct PromptFactList: View {
    private let facts: [PromptFact]
    private let size: PromptCardSize

    init(_ facts: [PromptFact], size: PromptCardSize) {
        self.facts = facts
        self.size = size
    }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Midad.line).frame(height: 1)
            ForEach(Array(facts.enumerated()), id: \.offset) { index, fact in
                if index > 0 {
                    Rectangle().fill(Midad.line).frame(height: 1)
                }
                row(fact)
            }
        }
        .frame(maxWidth: .infinity)
        // The name stays on the left and the value runs English first, Arabic second.
        .environment(\.layoutDirection, .leftToRight)
    }

    // CHOICE: a row too wide for the card, as at the accessibility text sizes, puts its
    // value under its name and its Arabic under its English, as a Pill stacks its halves.
    /// One fact: side by side when it fits, stacked when it doesn't.
    ///
    /// Used by: the body, for each fact.
    private func row(_ fact: PromptFact) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Midad.space3) {
                name(fact)
                Spacer(minLength: 0)
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    english(fact)
                    arabic(fact)
                }
            }
            .lineLimit(1)
            VStack(alignment: .leading, spacing: 0) {
                name(fact)
                english(fact)
                arabic(fact)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: size.factRowMinHeight)
        .accessibilityElement(children: .combine)
    }

    private func name(_ fact: PromptFact) -> some View {
        Text(fact.label.bidiIsolated)
            // CHOICE: `label` (13/18, 600); the design sets the name at 13/18 medium,
            // which no style holds.
            .typeStyle(.label)
            .foregroundStyle(Midad.inkMuted)
    }

    private func english(_ fact: PromptFact) -> some View {
        Text(fact.english.bidiIsolated)
            // CHOICE: `headline` (17/24, 600), the list-row title's style; the design sets
            // the value at 15/20 semibold, which no style holds.
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
    }

    @ViewBuilder
    private func arabic(_ fact: PromptFact) -> some View {
        if let arabic = fact.arabic {
            Text(arabic.bidiIsolated)
                // CHOICE: `arabicLabel` (19/30), as a Pill's Arabic half; the design sets it at 20/28.
                .typeStyle(.arabicLabel)
                .foregroundStyle(Midad.inkMuted)
        }
    }
}
