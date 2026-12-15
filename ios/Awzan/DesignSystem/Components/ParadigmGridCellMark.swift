// How a cell of the paradigm grid is marked: not at all, as a cell the word met, or as a pick the grading judged.

import SwiftUI

/// How the grid marks one cell. The marks of a pick come from the graded answer; the
/// grid only draws them, and the caller words their captions.
///
///     plain                          no mark
///     met                            gold outline on a gold tint: a cell the word could be
///     pickedRight("you picked")      green outline, filled green, ✓ you picked
///     missedRight("also right")      green outline, hatched green, ✓ also right
///     pickedWrong("you picked")      the wrong ink's outline, filled wrong-soft, ✕ you picked
///
/// Used by: ParadigmGridCell, which carries one; ParadigmGrid, which draws it; QuizPeekModel,
/// which picks it from the chart and the row's picks.
public enum ParadigmGridCellMark: Equatable, Sendable {
    case plain
    case met
    case pickedRight(caption: String)
    case missedRight(caption: String)
    case pickedWrong(caption: String)

    /// The colour of the cell's outline; nil for an unmarked cell, which has none.
    ///
    /// Used by: ParadigmGrid, for the outline layer; ParadigmGridTests.
    var outlineInk: Color? {
        switch self {
        case .plain:                      nil
        case .met:                        Midad.selectLine
        case .pickedRight, .missedRight:  Midad.correct
        case .pickedWrong:                Midad.wrong
        }
    }

    /// The line under the word: ✓ or ✕ and the caption; nil with no caption.
    ///
    /// Used by: ParadigmGrid, under each marked cell's word.
    var caption: (sign: String, words: String, ink: Color)? {
        switch self {
        case .plain, .met:                  nil
        case .pickedRight(let words):       ("✓", words, Midad.correct)
        case .missedRight(let words):       ("✓", words, Midad.correct)
        case .pickedWrong(let words):       ("✕", words, Midad.wrong)
        }
    }

    /// Whether the cell is hatched: a right answer that was left out.
    ///
    /// Used by: ParadigmGrid, over the cell's fill.
    var isHatched: Bool {
        if case .missedRight = self { return true }
        return false
    }
}
