// The answer sheet's middle: a typed miss's diff, the word with where it comes from, its facts, the wrong rows as pills, its notes, and each tip under its row's name.

import SwiftUI

/// The blocks between the answer sheet's head and Continue: a typed miss's diff, the
/// word with the labelled lines of where it comes from, its facts in a grid, a parse
/// card's wrong rows as crossed pills, its notes, then the tips, each under its row's
/// name in semibold, the lightbulb beside the first.
///
///     (a typed answer's diff, on a miss)
///     يُقَدِّمَانِ
///     Root      ق د م
///     Verb      قَدَّمَ يُقَدِّمُ · Form II
///     ─────────────────────────────────────
///     Tense      Iʿrāb      Voice      Pronoun
///     مُضَارِع     مَرْفُوع     مَعْرُوف     هُمَا
///     present    marfūʿ     maʿrūf     they two (m)
///     ─────────────────────────────────────
///     ✕ Pronoun
///     💡 **Pronoun**
///        The ending ـَانِ … is هُمَا. يُقَدِّمَانِ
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

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let diff { diff }
            VStack(alignment: .leading, spacing: Midad.space2) {
                word
                AnswerSheetSourceList(lines: facts.sourceLines)
            }
            if !facts.grid.isEmpty { AnswerSheetFactGrid(facts: facts.grid) }
            if let incorrectRows { AnswerSheetWrongRows(rowNames: incorrectRows) }
            if !facts.notes.isEmpty { notes }
            if !tips.isEmpty { tipList }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var word: some View {
        Text(facts.word)
            .typeStyle(.arabicTitle)
            .foregroundStyle(Midad.ink)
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

    // CHOICE: one lightbulb for the whole list, beside the first tip, so several tips
    // read as one note; the others keep its column, so every row name lines up.
    private var tipList: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .opacity(index == 0 ? 1 : 0)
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
