// What a drawn word must have so that a parse row can be asked of it.

// CHOICE: a requirement is a named value the draw checks, not a closure the
// draw is handed.
/// A fact a drawn word must have before a live parse row can be asked of it.
/// The draw keeps trying until a word has every one it was given.
///
///     oppositeVoiceExists            نَصَرَ has نُصِرَ, so Voice can be asked
///                                    خَرَجَ has no passive, so it can't
///     anotherSlotIsSpeltDifferently  تَنْصُرُ is she and you (m), and يَنْصُرُ is he
///
/// Used by: the parse rows (each names the one it needs), the draw (checks
/// them), the quiz run (draws again with one left out).
public enum DrawRequirement: Hashable, Sendable {
    /// The same cell in the other voice exists. Without it the chart gives the
    /// Voice row away.
    case oppositeVoiceExists
    /// Some other slot of the same chart is spelt differently. Without it the
    /// doer row has nothing to tell apart.
    case anotherSlotIsSpeltDifferently
}
