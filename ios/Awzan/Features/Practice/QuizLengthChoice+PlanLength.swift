// The quiz length a Settings choice stands for, as a plan holds it.

import SarfQuiz

// CHOICE: here, beside the Practice model, and not in the settings files: its
// readers are the Practice draft's first-open length and the length row.
extension QuizLengthChoice {
    /// How long a quiz of this choice runs, as a plan says it.
    ///
    ///     .fifteen   →   .fixed(15)
    ///     .endless   →   .endless
    ///
    /// Used by: AppModel (the Practice draft's length on first open); the setup
    /// bar's length row.
    var planLength: QuizPlan.Length {
        switch self {
        case .five:    return .fixed(5)
        case .fifteen: return .fixed(15)
        case .endless: return .endless
        }
    }
}
