// A quiz Home's Quick practice can start: one of the three drills, or the mix of what is covered.

import SarfQuiz

/// What Quick practice's Start starts.
///
///     drill(.mutall)   five words from the Weak drill
///     coveredMix       five words from what the student has covered
///
/// Used by: HomeModel (finds each one's words, starts it, and says why it can't),
/// HomeQuickPracticeCard.quizzes, the Home screen; HomeModelDrillTests, HomeModelCoverageTests.
enum HomeQuickQuiz: Hashable {
    case drill(DrillPreset)
    case coveredMix

    /// What the quiz is saved as.
    ///
    /// Used by: HomeModel.start(_:).
    var sessionKind: SessionKind {
        switch self {
        case .drill(let drill): .preset(drill)
        case .coveredMix:       .coveredMix
        }
    }
}
