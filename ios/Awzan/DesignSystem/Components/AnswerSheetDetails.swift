// The answer sheet's middle: a typed miss's diff, the word beside where it comes from, its facts, the wrong rows as pills, its notes, each tip under its row's name, and an optional button last.

import SwiftUI

/// The blocks between the answer sheet's head and Continue: a typed miss's diff, the
/// word beside its root and verb, its facts in a grid, a parse card's wrong rows as
/// crossed pills, its notes, then the tips, each under its row's name in semibold with a
/// lightbulb beside it, and last an optional small outlined button the width of the sheet.
///
///     (a typed answer's diff, on a miss)
///     [ق] [د] [م]                يُقَدِّمَانِ
///     قَدَّمَ يُقَدِّمُ                  masculine
///     Form II             dual · 3rd person
///     ─────────────────────────────────────
///     Tense      Voice      Iʿrāb
///     مُضَارِع     مَعْرُوف     مَرْفُوع
///     present    maʿrūf     marfūʿ
///     ─────────────────────────────────────
///     ✕ Pronoun
///     💡 **Pronoun**
///        The ending ـَانِ … is هُمَا. يُقَدِّمَانِ
///     [        (!) Report a problem        ]
///
/// CHOICE: a view of its own, so the sheet can scroll it between the head and
/// Continue, and a test can draw it outside the scroll view, which an offscreen
/// drawing leaves blank.
///
/// Used by: AnswerSheet, inside its scroll view and in the unseen copy it measures;
/// AnswerSheetTests.
struct AnswerSheetDetails: View {
    let diff: AnswerDiff?
    /// The names of the parse rows that were wrong, in card order; nil for none.
    let incorrectRows: [String]?
    let facts: AnswerSheetFacts
    /// One for each missed row that has one, in card order.
    let tips: [AnswerSheetTip]
    /// The button after everything else; nil for none.
    var endButton: IconAction? = nil

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let diff { diff }
            AnswerSheetWordBlock(facts: facts)
            if !facts.grid.isEmpty { AnswerSheetFactGrid(facts: facts.grid) }
            if let incorrectRows { AnswerSheetWrongRows(rowNames: incorrectRows) }
            if !facts.notes.isEmpty { notes }
            if !tips.isEmpty { tipList }
            if let endButton {
                Button(action: endButton.action) {
                    Label(endButton.label, systemImage: endButton.systemImage)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.midadSmall)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            ForEach(Array(facts.notes.enumerated()), id: \.offset) { _, note in
                // CHOICE: a note is set like a tip's text, `body` muted, as the design's is 14/20.
                RunningText(note, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
    }

    // A lightbulb beside every tip's row name, so each tip reads as its own note.
    private var tipList: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        if let rowName = tip.rowName {
                            Text(verbatim: rowName)
                                .fontWeight(.semibold)
                                .typeStyle(.body)
                                .foregroundStyle(Midad.inkMuted)
                        }
                        TipLineText(tip.line)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
