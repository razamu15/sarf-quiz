// A weak spot's drill with its words found, or why it can't be drilled.

/// A weak spot's drill with its words found, or why it can't be drilled.
///
///     voice · II    ready: Form II words in every chart, Voice asked
///     voice · VII   cannotDrill: Voice — only one voice reachable
///
/// Used by: JudgementCategoryInForm.drill (makes one), the stats' Drill these now (starts the
/// pool as `drillTheWeakSpot`, or says why not).
public enum WeakSpotDrill: Sendable {
    /// The words to draw from. The drill's plan is `pool.plan`.
    case ready(WordPool)
    case cannotDrill(WeakSpotCannotDrillReason)
}
