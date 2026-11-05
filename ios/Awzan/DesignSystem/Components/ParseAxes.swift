// The parse card's answer area: one labelled row of answer chips per axis, before Check.

import SwiftUI

/// The five rows of a parse card (Form, Tense, Iʿrāb under it, Voice, Who the doer
/// can be) in the chart scope's stack, each chip an answer. A `many` row shows its
/// tick boxes from the first draw. It draws the card before Check: picked or
/// untouched.
///
///     ParseAxes([
///         ParseRow("Tense", note: nil, level: .top, picking: .one, chips: […]),
///         ParseRow("Iʿrāb", note: "select all that apply", level: .under, picking: .many, chips: […]),
///     ])
///
/// FUTURE FIX, the graded parse card: once checked, the right rows collapse and a
/// row with a miss stays open (the spec), or they share one Arabic line (the
/// design). Which waits for the owner; until then this draws only the card before
/// Check.
///
/// Used by: the gallery's AnswerBench, and ParseAxesTests. Built for the quiz's
/// parse question.
public struct ParseAxes: View {
    private let rows: [ParseRow]

    /// - Parameter rows: the rows top to bottom, as the question orders them.
    public init(_ rows: [ParseRow]) {
        self.rows = rows
    }

    public var body: some View {
        AxisStack {
            // Rows and chips are drawn in the order given; a tap is the chip's own.
            ForEach(rows.indices, id: \.self) { rowIndex in
                let row = rows[rowIndex]
                AxisGroup(row.label, note: row.note, level: row.level) {
                    ForEach(row.chips.indices, id: \.self) { chipIndex in
                        let chip = row.chips[chipIndex]
                        Chip(chip.label, answer: chip.state, picking: row.picking, action: chip.action)
                    }
                }
            }
        }
    }
}

// MARK: - Previews

@MainActor private func parseSample(picks: Set<String>) -> some View {
    ParseAxes(AnswerBench.parseRows(picks: picks))
        .frame(width: 370)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("ParseAxes · at rest", traits: .sizeThatFitsLayout) { parseSample(picks: []) }

#Preview("ParseAxes · picked, before Check", traits: .sizeThatFitsLayout) {
    parseSample(picks: ["I", "present", "marfu", "she", "you-m"])
}

#Preview("ParseAxes · Night", traits: .sizeThatFitsLayout) {
    parseSample(picks: ["I", "present", "marfu", "she", "you-m"]).preferredColorScheme(.dark)
}

#Preview("ParseAxes · largest text", traits: .sizeThatFitsLayout) {
    parseSample(picks: ["I", "present", "marfu", "she"]).environment(\.dynamicTypeSize, .accessibility5)
}
