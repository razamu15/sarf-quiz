// Two charts lined up by pronoun, with which rows differ.

import SarfCore

/// The rows of two charts side by side: every pronoun either chart has, in chart
/// order. A pronoun only one chart has is a row with a word on that side only.
///
///     māḍī beside amr   →   14 rows; the 8 the amr lacks have no right word
///
/// Used by: the comparison's table, its summary and its differing-rows filter.
struct ChartAlignment: Equatable {
    let rows: [AlignedChartRow]

    /// Lines up two charts, each as the engine gives it (one word per pronoun).
    init(left: [PronounSlot: String], right: [PronounSlot: String]) {
        rows = PronounSlot.allCases.compactMap { slot in
            let row = AlignedChartRow(slot: slot, left: left[slot], right: right[slot])
            return row.left == nil && row.right == nil ? nil : row
        }
    }

    /// How many rows differ.
    var differingCount: Int { rows.filter(\.differs).count }

    /// No row differs: the two charts spell every word alike.
    var isIdentical: Bool { differingCount == 0 }
}

/// One pronoun's word in each chart, and whether they differ.
///
///     she   كَتَبَتْ   كُتِبَتْ   differs, the first two letters
///
/// Used by: ChartAlignment, and the comparison's table.
struct AlignedChartRow: Identifiable, Equatable {
    let slot: PronounSlot
    /// Nil when the left chart has no word for this pronoun.
    let left: String?
    /// Nil when the right chart has no word for this pronoun.
    let right: String?

    var id: PronounSlot { slot }

    /// The words differ, or only one chart has a word here.
    var differs: Bool { left != right }

    /// The letters that differ in each word, or nil when the words are the same
    /// or one is missing.
    var difference: ClusterDifference? {
        guard let left, let right else { return nil }
        return ClusterDifference.between(left, right)
    }
}
