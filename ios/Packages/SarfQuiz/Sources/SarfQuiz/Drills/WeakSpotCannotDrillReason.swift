// Why a weak spot gives no drill: no other form to set beside it, no word in its form, or its words don't ask it.

/// Why a weak spot gives no drill.
///
///     form · VII, only VII played    needsAnotherForm
///     tense · IX                     noWordInForm: Form IX has no words
///     voice · VII                    categoryRetired: Voice — only one voice reachable
///
/// Used by: WeakSpotDrillPlan, WeakSpotDrill, the stats (why Drill these now is off).
public enum WeakSpotCannotDrillReason: Hashable, Sendable {
    /// The category asks which form a word is, and no form was played beside the
    /// spot's to ask it against.
    case needsAnotherForm
    /// The playable verb types give no word in the spot's form.
    case noWordInForm
    /// The drill's words don't ask the category: the pool's own retired line.
    case categoryRetired(RetiredRule)
}
