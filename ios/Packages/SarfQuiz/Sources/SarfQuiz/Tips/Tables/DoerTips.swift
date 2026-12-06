// The tips of the Who the doer can be row (doer): none is worded yet, so every mistake on it shows none.

/// The Who the doer can be row's tips and its lookup. No tip is worded for this row yet, so
/// every mistake on it lands on a cell of none.
///
/// Used by: Tip.cell(for:).
enum DoerTips {
    /// The cell a mistake on this row lands on: none, for every mistake.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        .noTip
    }
}
