// The gender a row of the paradigm grid is in, and the colours that show it.

import SwiftUI

/// The gender of a row's forms: هُوَ and أَنْتَ are masculine, هِيَ and أَنْتِ feminine.
///
/// CHOICE: the first-person row has no gender, so a row holds this as an optional and
/// nil there; the grid draws nothing for it.
///
/// Used by: ParadigmGridRow, which declares one; ParadigmGrid, for a row's tint, stripe
/// and m / f mark; ParadigmGridRowHeads, which words each.
public enum ParadigmGridGender: CaseIterable, Equatable, Hashable, Sendable {
    case masculine
    case feminine

    /// The tint of the row's cells when gender is shown as colour.
    ///
    /// Used by: ParadigmGrid.fill(of:rowGender:genderMark:).
    var softColour: Color {
        switch self {
        case .masculine: Midad.genderMasculineSoft
        case .feminine: Midad.genderFeminineSoft
        }
    }

    /// The colour of the row's stripe when gender is shown as a stripe.
    ///
    /// Used by: ParadigmGrid.stripeColour(rowGender:genderMark:).
    var lineColour: Color {
        switch self {
        case .masculine: Midad.genderMasculineLine
        case .feminine: Midad.genderFeminineLine
        }
    }
}
