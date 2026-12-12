// Where the question on screen stands, as the callouts read it.

extension QuizModel {
    /// The question's stage for the callouts: asked until checked, then right or
    /// missed, and missed with Explain buttons when the screen draws any.
    ///
    ///     not checked                    asked
    ///     تَنْصُرُ, the doer row missed   checkedMissedWithWhyButtons (the setting on)
    ///
    /// Used by: the Quiz screen, for its callouts and at Continue; QuizGuideTests.
    func guideStage(hasWhyButtons: Bool) -> QuizGuideStage {
        guard let answer = run.currentAnswer else { return .asked }
        if answer.isCorrect { return .checkedRight }
        return hasWhyButtons ? .checkedMissedWithWhyButtons : .checkedMissed
    }
}
