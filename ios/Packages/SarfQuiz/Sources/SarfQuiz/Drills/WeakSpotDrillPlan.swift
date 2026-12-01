// A weak spot's plan, or why it has none before any word is looked at.

/// A weak spot's plan, or why it has none, decided before any word is looked at.
///
///     voice · VII                  plan: identify · every tense, voice and mood · VII · 10
///     form · VII, only VII played  cannotDrill(.needsAnotherForm)
///
/// Used by: JudgementCategoryInForm.drillPlan (makes one), JudgementCategoryInForm.drill
/// (walks its plan).
public enum WeakSpotDrillPlan: Hashable, Sendable {
    case plan(QuizPlan)
    case cannotDrill(WeakSpotCannotDrillReason)
}
