// How much of the lexicon a plan draws from: every verb of its types and forms, or the common ones alone.

/// How much of the lexicon a plan draws from.
///
///     everyVerb     every verb of the plan's types and forms
///     commonVerbs   of those, only the verbs the lexicon marks common (كَتَبَ, not كَتَّبَ)
///
/// The raw values are stored in a saved plan: never rename one.
///
/// Used by: QuizPlan.verbRange, PlanDraft.verbRange, CoveredChoices.verbRange, the word pool's
/// walk; QuizPlanVerbRangeTests.
public enum VerbRange: String, CaseIterable, Codable, Sendable {
    case everyVerb, commonVerbs
}
