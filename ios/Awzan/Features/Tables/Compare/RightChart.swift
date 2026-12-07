// The right-hand chart of a comparison: its words, or why it has none.

import SarfCore

/// The chart the right side asks for, as the engine gives it, or the reason it
/// doesn't exist.
///
///     كتب Form I māḍī majhūl   →   .words([.p3ms: "كُتِبَ", ...])
///     خرج Form I māḍī majhūl   →   .missing(.noMajhul(...))
///
/// Used by: TablesModel.rightChart, for the comparison and its presets.
enum RightChart: Equatable {
    /// One word per pronoun, as `ConjugationService.fullTable` gives them.
    case words([PronounSlot: String])
    case missing(RightChartGap)
}
