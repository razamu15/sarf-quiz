// One step of a quiz type's callouts: shown while the question is asked, or once it is checked.

/// One step of the callouts: a callout shown while the question waits for an answer,
/// or, once checked, the callout for how the answer went. A step for the other stage
/// waits until the screen reaches its own.
///
///     whileAsked(Check)                               before Check
///     onceChecked(right: card, missed: card,
///                 missedWithWhyButtons: an Explain row)  after Check
///
/// Two checked steps in a row both show on the same checked question, one after the other.
///
/// Used by: QuizGuidePlan (a type's ordered steps), QuizGuide (walks them);
/// QuizGuideWordingTests.
enum QuizGuideStep: Equatable, Sendable {
    case whileAsked(QuizGuideCallout)
    /// `missedWithWhyButtons` is nil when a miss reads the same with or without Explain
    /// buttons, as for a type that never has them; a miss then gets `missed`.
    case onceChecked(right: QuizGuideCallout, missed: QuizGuideCallout, missedWithWhyButtons: QuizGuideCallout?)

    /// The callout this step shows at `stage`; nil when the step is for the other stage.
    ///
    ///     whileAsked, .asked                 its callout
    ///     whileAsked, .checkedRight          nil
    ///     onceChecked, .checkedMissed        missed
    ///
    /// Used by: QuizGuide.shownStep(at:); QuizGuideTests.
    func callout(at stage: QuizGuideStage) -> QuizGuideCallout? {
        switch (self, stage) {
        case (.whileAsked(let callout), .asked):
            return callout
        case (.whileAsked, .checkedRight), (.whileAsked, .checkedMissed), (.whileAsked, .checkedMissedWithWhyButtons):
            return nil
        case (.onceChecked, .asked):
            return nil
        case (.onceChecked(let right, _, _), .checkedRight):
            return right
        case (.onceChecked(_, let missed, _), .checkedMissed):
            return missed
        case (.onceChecked(_, let missed, let missedWithWhyButtons), .checkedMissedWithWhyButtons):
            return missedWithWhyButtons ?? missed
        }
    }

    /// Whether the step shows once the question is checked.
    ///
    /// Used by: QuizGuide.questionLeft(at:), to pass every checked step of the question left.
    var showsOnceChecked: Bool {
        switch self {
        case .whileAsked:  return false
        case .onceChecked: return true
        }
    }
}
