// One Arabic word on one line, with the differing clusters in the sign colour on its tint.

import SwiftUI

/// A word drawn as a single right-to-left text line, so its letters still join. The
/// differing clusters are runs of that line, coloured `sign` on `signSoft` as AnswerDiff
/// marks a typed miss. The line never wraps: it shrinks to the width it is offered.
///
/// Used by: ComparisonTable, for each side that has a word; ComparisonWordTextTests.
struct ComparisonWordText: View {
    private let word: ComparedWord

    init(_ word: ComparedWord) { self.word = word }

    var body: some View {
        Text(Self.attributed(word))
            .typeStyle(.arabicCell)
            .lineLimit(1)
            // Low enough that the layout, not this floor, decides how small a word gets.
            .minimumScaleFactor(0.1)
    }

    /// The word as one string: each run its own attributed piece, the differing ones coloured,
    /// the whole line isolated right to left.
    ///
    /// Used by: the body; ComparisonWordTextTests.
    nonisolated static func attributed(_ word: ComparedWord) -> AttributedString {
        // Right-to-left isolate and its closing mark: invisible, and they keep the line's
        // direction whatever surrounds it.
        var whole = AttributedString("\u{2067}")
        for run in word.runs {
            var piece = AttributedString(run.text)
            if run.isSign {
                piece.swiftUI.foregroundColor = Midad.sign
                piece.swiftUI.backgroundColor = Midad.signSoft
            }
            whole += piece
        }
        whole += AttributedString("\u{2069}")
        return whole
    }
}
