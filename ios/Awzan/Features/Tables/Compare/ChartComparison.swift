// An open comparison worked out: both sides named, and the rows, or why there are none.

import SarfCore

/// What the comparison shows for the left chart and the delta: the two sides'
/// axes, and the two charts lined up, or the reason one is missing.
///
///     كتب Form I māḍī, ChartDelta(voice: .majhul)
///         left   كتب · I · māḍī · maʿrūf      right   كتب · I · māḍī · majhūl
///         rows   14, of which 14 differ
///
/// Used by: TablesModel.chartComparison, and the comparison's sections.
struct ChartComparison: Equatable {
    let left: ChartAxes
    /// The right side as asked for, which may not make a chart.
    let right: ChartAxes
    /// Each side's verb named by its past, in that side's form. Nil when the
    /// engine has none.
    let leftPastWord: String?
    let rightPastWord: String?
    let outcome: Outcome

    /// The two charts, or which one is missing.
    enum Outcome: Equatable {
        /// The Tables pickers name no chart, so there is nothing to compare with.
        case noLeftChart
        case noRightChart(RightChartGap)
        case charts(ChartAlignment)
    }

    /// No axis differs: the right is the left chart again.
    var isSameChart: Bool { left == right }

    /// The lined-up rows, or nil when a chart is missing.
    var alignment: ChartAlignment? {
        if case .charts(let alignment) = outcome { return alignment }
        return nil
    }

    /// The rows the table draws: all of them, or only those that differ. Empty
    /// when a chart is missing.
    ///
    /// Used by: the comparison's table.
    func shownRows(differingOnly: Bool) -> [AlignedChartRow] {
        guard let rows = alignment?.rows else { return [] }
        return differingOnly ? rows.filter(\.differs) : rows
    }
}
