// How a Quiz screen gets its callouts: from what the student has seen, in this launch.

import SarfQuiz

extension AppModel {
    /// The callouts for a quiz of `quizType`, or nil when they have ended before, the
    /// type has none, or a debug launch switch holds them back.
    ///
    /// Used by: RootView, which hands it to the quiz cover for each run's Quiz screen.
    func startQuizGuide(for quizType: QuizType) -> QuizGuide? {
        QuizGuide.starting(for: quizType, seen: guidesSeen, inThisLaunch: guidesInThisLaunch)
    }
}
