// The answer sheet's head: the verdict, the note and the readings, with Full table beside them, or under the note at the accessibility text sizes.

import SwiftUI

/// The answer sheet's head. Full table stands beside the column, level with the
/// verdict's top:
///
///     ✕ Not quite                              [▦ Full table]
///     Four rows right · **Who the doer can be** missed.
///     “she helps / will help” · “you (m) help / will help”
///
/// At the accessibility text sizes it goes under the note, so neither it nor the
/// verdict is squeezed:
///
///     ✕ Not quite
///     Four rows right · **Who the doer can be** missed.
///     [▦ Full table]
///     “she helps / will help” · …
///
/// On a short sheet that has more to show, a line that opens it may stand in for the
/// note:
///
///     ✕ Not quite                              [▦ Full table]
///     ⌃ Drag up to see what went wrong
///
/// Stacked, Full table stands above the readings, since a short sheet's head has no
/// readings and a button under them would fall below the short window's foot. A tall
/// sheet then scrolls the readings with the details (AnswerSheet), so what stays put
/// is the short head.
///
/// Used by: AnswerSheet, for its blocks, the short head it measures, and its measured
/// copy.
struct AnswerSheetHead: View {
    let verdict: VerdictMark
    let verdictWord: String
    let verdictNote: [AnswerSheetNotePart]?
    /// The line that opens the sheet, drawn in place of the note; nil draws the note.
    let openLine: AnswerSheetButton?
    /// The readings on one line; nil draws no line, as on the short head.
    let readingLine: String?
    /// How far the readings have faded in, from 0 on a short sheet to 1 on a tall one.
    let readingsOpacity: CGFloat
    /// Whether VoiceOver skips the readings, as it does while they are out of sight.
    let readingsHiddenFromVoiceOver: Bool
    let fullTable: AnswerSheetButton?

    @ScaledMetric(relativeTo: .title3) private var verdictMarkSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 13
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Whether Full table goes under the note rather than beside the column, and the
    /// readings scroll with the details: at the accessibility sizes only.
    ///
    ///     .large, .xxxLarge                  beside
    ///     .accessibility1 … .accessibility5  under the note
    ///
    /// Used by: body; AnswerSheet, for where its readings go; AnswerSheetHeadTests.
    nonisolated static func stacksFullTable(at size: DynamicTypeSize) -> Bool {
        size.isAccessibilitySize
    }

    var body: some View {
        let stacked = Self.stacksFullTable(at: dynamicTypeSize)
        HStack(alignment: .top, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: Midad.space2) {
                    verdict.image(size: verdictMarkSize)
                    Text(verdictWord)
                        .typeStyle(.verdict)
                        .foregroundStyle(verdict.color)
                }
                .accessibilityElement(children: .combine)
                if let openLine {
                    openLineButton(openLine)
                } else if let verdictNote {
                    AnswerSheet.noteText(verdictNote)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if stacked {
                    fullTableButton
                        .padding(.top, Midad.space2)
                }
                if let readingLine {
                    Self.readingText(readingLine)
                        .opacity(readingsOpacity)
                        .accessibilityHidden(readingsHiddenFromVoiceOver)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !stacked {
                fullTableButton
            }
        }
    }

    /// The readings' one line, as the head or the details' scroll view draws it.
    ///
    /// Used by: body; AnswerSheet, when the readings scroll with the details.
    static func readingText(_ readingLine: String) -> some View {
        Text(readingLine)
            .typeStyle(.reading)
            .foregroundStyle(Midad.inkMuted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The line that opens the sheet: an up chevron and its words, set as the note is.
    ///
    /// Used by: body, in place of the note.
    private func openLineButton(_ openLine: AnswerSheetButton) -> some View {
        Button(action: openLine.action) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Image(systemName: "chevron.up")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .accessibilityHidden(true)
                Text(openLine.label.bidiIsolated)
                    .typeStyle(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Midad.inkMuted)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Full table, or nothing when the question names no chart.
    ///
    /// Used by: body, beside the column or under the note.
    @ViewBuilder private var fullTableButton: some View {
        if let fullTable {
            // CHOICE: the small outlined button, the one small-button look. The
            // design draws this one as a capsule, a shape it keeps for read-only pills.
            Button(action: fullTable.action) {
                Label(fullTable.label, systemImage: "square.grid.2x2")
            }
            .buttonStyle(.midadSmall)
            .fixedSize()
        }
    }
}
