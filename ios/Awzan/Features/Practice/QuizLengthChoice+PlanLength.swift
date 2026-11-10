// The quiz length a Settings choice stands for, as a plan holds it.

import SarfQuiz

// CHOICE: here, beside the Practice model, and not in the settings files: its
// one reader is the Practice draft's first-open length.
extension QuizLengthChoice {
    /// How long a quiz of this choice runs, as a plan says it.
    ///
    ///     .twenty    →   .fixed(20)
    ///     .endless   →   .endless
    ///
    /// Used by: AppModel (the Practice draft's length on first open).
    var planLength: QuizPlan.Length {
        switch self {
        case .five:    return .fixed(5)
        case .ten:     return .fixed(10)
        case .twenty:  return .fixed(20)
        case .endless: return .endless
        }
    }
}
