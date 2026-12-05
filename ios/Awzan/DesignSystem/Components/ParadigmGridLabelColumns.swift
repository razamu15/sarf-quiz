// Which label columns the paradigm grid draws beside its words, on which side, and how wide.

import CoreGraphics

/// The label columns a labelling asks for, worked out once so the grid and its tests
/// read the same answer: the person labels and the m / f marks, on the right or the left
/// of the words.
///
///     right + text   →   columnsBeforeWords [person labels, gender marks], none after
///     left + text    →   none before, columnsAfterWords [gender marks, person labels]
///     off + stripe   →   no columns; the stripe goes on the right
///
/// CHOICE: with person labels off, `side` is `.right`, so the m / f column and the
/// stripe stand on the right, where an Arabic row starts.
///
/// CHOICE: the gender marks always stand between the person labels and the words.
///
/// Used by: ParadigmGrid, for its columns, widths and stripe; ParadigmGridRow, which
/// says which of its cells touch a side; ParadigmGridLabelColumnsTests.
struct ParadigmGridLabelColumns: Equatable, Sendable {
    /// One column of labels beside the words.
    enum Column: Equatable, Hashable, Sendable {
        /// غَائِب / 3rd, one over each person's rows.
        case personLabels
        /// `m` or `f`, one to a row.
        case genderMarks
    }

    /// The side of the words the label columns, the m / f marks and the stripe are on.
    enum Side: Equatable, Sendable {
        case right
        case left
    }

    let side: Side
    /// The columns to the right of the words, right to left. Empty unless `side` is `.right`.
    let columnsBeforeWords: [Column]
    /// The columns to the left of the words, right to left. Empty unless `side` is `.left`.
    let columnsAfterWords: [Column]

    /// The person label column's width: room for `مُتَكَلِّم` at the default size.
    static let personLabelsWidth: CGFloat = 56
    /// The m / f column's width.
    static let genderMarksWidth: CGFloat = 24

    init(_ labelling: ParadigmGridLabelling) {
        switch labelling.personLabels {
        case .right, .off: side = .right
        case .left: side = .left
        }
        var outsideIn: [Column] = []
        if labelling.personLabels != .off { outsideIn.append(.personLabels) }
        if labelling.genderMark == .text { outsideIn.append(.genderMarks) }
        switch side {
        case .right:
            columnsBeforeWords = outsideIn
            columnsAfterWords = []
        case .left:
            columnsBeforeWords = []
            columnsAfterWords = outsideIn.reversed()
        }
    }

    /// A column's width.
    ///
    /// Used by: ParadigmGrid, for each label column.
    static func width(of column: Column) -> CGFloat {
        switch column {
        case .personLabels: personLabelsWidth
        case .genderMarks: genderMarksWidth
        }
    }
}
