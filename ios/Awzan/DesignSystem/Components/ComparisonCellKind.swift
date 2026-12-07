// What each cell of the comparison table is, so its layout can size each kind its own way.

import SwiftUI

/// The kinds of cell ComparisonColumns places. Each row is four cells, in this order:
/// decoration, pronoun, left, right.
///
/// Used by: ComparisonColumns, which reads it from every cell; ComparisonTable, which
/// tags each cell with `.comparisonCell(_:)`.
enum ComparisonCellKind: Equatable {
    /// The row's full-width tint, hairline and accessibility element.
    case rowDecor
    /// The pronoun: a narrow column that may wrap.
    case pronoun
    /// A chart's name over its word column: wraps to the column's width.
    case heading
    /// A word: one line, scaled down together with the other side's word to fit.
    case word
    /// The words standing in for a side with no word: wraps like a heading.
    case absentWord
}

/// Carries a cell's kind to the layout. Nil until a cell is tagged; the layout stops on an
/// untagged cell rather than guess its kind.
private struct ComparisonCellKindKey: LayoutValueKey {
    static let defaultValue: ComparisonCellKind? = nil
}

extension LayoutSubview {
    /// The kind the cell was tagged with.
    ///
    /// Used by: ComparisonColumns.
    var comparisonCellKind: ComparisonCellKind {
        guard let kind = self[ComparisonCellKindKey.self] else {
            preconditionFailure("A cell of a ComparisonColumns has no kind: tag it with .comparisonCell(_:)")
        }
        return kind
    }
}

extension View {
    /// Tags the view as one kind of comparison-table cell.
    ///
    /// Used by: ComparisonTable.
    func comparisonCell(_ kind: ComparisonCellKind) -> some View {
        layoutValue(key: ComparisonCellKindKey.self, value: kind)
    }
}
