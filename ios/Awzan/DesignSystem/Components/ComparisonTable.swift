// Two conjugation charts side by side, with the letters that differ marked.

import SwiftUI

/// A pronoun column and two word columns, one row for each pronoun. A row that differs
/// is tinted and drawn in full ink; a row that is the same is dimmed. In a differing
/// word, the clusters that differ are `sign` on `signSoft`, as in AnswerDiff. A word is
/// one line and scales down with its partner rather than wrap; a side with no word shows
/// `absentWords`.
///
///     يَكْتُبُ  |  يُكْتَبُ     he        (يَ and بُ differ: marked)
///
/// The columns run left to right: pronoun, left chart, right chart. The words read
/// right to left inside their cells.
///
/// Used by: the Tables screen's compare view; the gallery's CompareComponentsBench;
/// ComparisonTableTests.
public struct ComparisonTable: View {
    private let leftHeading: String
    private let rightHeading: String
    private let rows: [ComparisonRow]
    private let absentWords: String
    private let differLabel: String
    private let sameLabel: String

    @Environment(\.comparisonDifferingRowTint) private var differingTint

    /// - Parameters:
    ///   - leftHeading: the left chart's short name, over its column; wraps if long.
    ///   - rightHeading: the right chart's short name.
    ///   - rows: one for each pronoun, in chart order.
    ///   - absentWords: what a side with no word shows: "no word".
    ///   - differLabel: what VoiceOver ends a differing row with.
    ///   - sameLabel: what VoiceOver ends a row that is the same with.
    public init(
        leftHeading: String, rightHeading: String, rows: [ComparisonRow], absentWords: String,
        differLabel: String = "differ", sameLabel: String = "the same"
    ) {
        self.leftHeading = leftHeading
        self.rightHeading = rightHeading
        self.rows = rows
        self.absentWords = absentWords
        self.differLabel = differLabel
        self.sameLabel = sameLabel
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        ComparisonColumns {
            headingCells
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                rowCells(row, isLast: index == rows.count - 1)
            }
        }
        .background(Midad.raised)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .clipShape(shape)
        // Pronoun, left chart, right chart, whatever the language of the screen.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Cells

    @ViewBuilder private var headingCells: some View {
        ComparisonRowDecor(tint: nil, hasRule: true, spokenLabel: nil).comparisonCell(.rowDecor)
        Color.clear.frame(width: 0, height: 0).accessibilityHidden(true).comparisonCell(.pronoun)
        heading(leftHeading)
        heading(rightHeading)
    }

    private func heading(_ text: String) -> some View {
        Text(text.bidiIsolated)
            .typeStyle(.label)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
            .comparisonCell(.heading)
    }

    @ViewBuilder private func rowCells(_ row: ComparisonRow, isLast: Bool) -> some View {
        let isDimmed = !row.showsAsDiffering
        ComparisonRowDecor(
            tint: isDimmed ? nil : differingTint,
            hasRule: !isLast,
            spokenLabel: row.spokenLabel(absentWords: absentWords, differLabel: differLabel, sameLabel: sameLabel)
        )
        .comparisonCell(.rowDecor)
        ComparisonPronounCell(pronoun: row.pronoun, hint: row.pronounHint, isDimmed: isDimmed)
            .accessibilityHidden(true)
            .comparisonCell(.pronoun)
        wordCell(row.left, isDimmed: isDimmed)
        wordCell(row.right, isDimmed: isDimmed)
    }

    @ViewBuilder private func wordCell(_ word: ComparedWord?, isDimmed: Bool) -> some View {
        if let word {
            ComparisonWordText(word)
                .foregroundStyle(isDimmed ? Midad.inkMuted : Midad.ink)
                .accessibilityHidden(true)
                .comparisonCell(.word)
        } else {
            Text(absentWords.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .multilineTextAlignment(.center)
                .accessibilityHidden(true)
                .comparisonCell(.absentWord)
        }
    }
}
