// Where each row's cell in the person label column falls, so one label can be centred over a person's rows.

import SwiftUI

/// The places of the person label column's cells, by row. A label spans rows, which
/// SwiftUI's Grid cannot do, so each row has its own empty cell there and the grid draws
/// the label over the cells of its rows once it knows where they fell.
///
/// Used by: ParadigmGrid, which reads it to place the labels; the label column's cells,
/// which write it.
struct ParadigmGridPersonLabelRows: PreferenceKey {
    static let defaultValue: [Int: Anchor<CGRect>] = [:]

    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}
