// How much room the paradigm grid's rows keep around their pronoun and word.

import SwiftUI

/// The room in each of the grid's rows. The text is the same size in both.
///
///     standard   4pt over the pronoun, 6pt under the word
///     tight      about 13pt less a row, so five rows fit with a note above them
///
/// Used by: ParadigmGrid; FullTablePeek, which takes `tight` where `standard` doesn't fit.
public enum ParadigmGridRowRoom: Sendable {
    case standard, tight

    /// Over the pronoun.
    var top: CGFloat {
        switch self {
        case .standard: Midad.space1
        case .tight:    0
        }
    }

    /// Between the pronoun and the word. The Arabic face leaves about 10pt of its own there.
    var between: CGFloat {
        switch self {
        case .standard: 0
        case .tight:    -5
        }
    }

    /// Under the word.
    var bottom: CGFloat {
        switch self {
        case .standard: 6
        case .tight:    2
        }
    }
}
