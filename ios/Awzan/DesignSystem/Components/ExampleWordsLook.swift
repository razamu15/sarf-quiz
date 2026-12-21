// How a row of example words is drawn: in boxes, in boxes on a tinted card, or bare.

import SwiftUI

/// What sits behind each word of an ExampleWordsRow.
///
/// Used by: ExampleWordsRow; TopicCard, which picks one by whether it is ticked.
public enum ExampleWordsLook: CaseIterable, Sendable {
    /// Each word in a `fill` box, on a raised card.
    case boxes
    /// Each word in a `raised` box, on a picked card's tint.
    case boxesOnTint
    /// The words alone.
    case plain

    /// The box's colour; nil draws no box.
    ///
    /// Used by: ExampleWordsRow; ExampleWordsRowTests.
    var boxFill: Color? {
        switch self {
        case .boxes: Midad.fill
        case .boxesOnTint: Midad.raised
        case .plain: nil
        }
    }
}
