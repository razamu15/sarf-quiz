// One quiz type's callouts as they go on one Quiz screen: which step the student is on, and how they ended.

import Observation
import SarfQuiz

// CHOICE: a step for the other stage is never shown early or late. Once the question
// is checked, the first checked step from the student's place shows, passing over the
// asked steps they answered without; before Check, a checked step waits.
// CHOICE: moving on to the next question passes the checked step shown on the last
// one and the checked steps right after it, so no checked callout comes back on a
// later answer.
/// The callouts of one quiz type on one Quiz screen. It shows one step at a time, the
/// one for the screen's stage, and ends, for good, at the last step's Next or at Skip.
///
///     guide.shownStep(at: .asked)          1 of 4, the first row
///     guide.next(at: .asked)               2 of 4, Check
///     guide.next(at: .asked)               nothing until Check
///     guide.shownStep(at: .checkedRight)   3 of 4, the answer card
///     guide.next(at: .checkedRight)        4 of 4, the answer card, on the same question
///     guide.next(at: .checkedRight)        finished, saved; nothing more
///
/// Used by: AppModel.startQuizGuide(for:) (makes one), the Quiz screen (holds it in its
/// state), QuizGuideLayer (draws its step); QuizGuideTests.
@MainActor @Observable
final class QuizGuide {
    let quizType: QuizType
    let steps: [QuizGuideStep]
    /// The first step not yet passed.
    private(set) var stepIndex = 0
    /// How the callouts ended on this screen; nil while they go on.
    private(set) var ending: GuideEnding?

    @ObservationIgnored private let seen: GuidesSeen

    /// Used by: starting(for:seen:inThisLaunch:); QuizGuideTests.
    init(quizType: QuizType, steps: [QuizGuideStep], seen: GuidesSeen) {
        precondition(!steps.isEmpty, "a quiz type with no callouts has no guide")
        self.quizType = quizType
        self.steps = steps
        self.seen = seen
    }

    /// The guide for a quiz type's first question; nil when its callouts have ended
    /// before, when the type has none, or when this launch holds the guides back.
    ///
    ///     identify, never seen          a guide
    ///     identify, skipped before      nil
    ///     fromMeaning                   nil: one tap answers it
    ///
    /// Used by: AppModel.startQuizGuide(for:); QuizGuideTests.
    static func starting(for quizType: QuizType, seen: GuidesSeen,
                         inThisLaunch: GuidesInThisLaunch) -> QuizGuide? {
        switch inThisLaunch {
        case .heldBack:       return nil
        case .shownUntilSeen: break
        }
        guard seen.quizGuideEnding(for: quizType) == nil else { return nil }
        switch QuizGuideWording.plan(for: quizType) {
        case .callouts(let steps): return QuizGuide(quizType: quizType, steps: steps, seen: seen)
        case .noCallouts:          return nil
        }
    }

    /// The step to show at the screen's stage; nil when the callouts have ended, or
    /// when the next one is for the other stage.
    ///
    /// Used by: QuizGuideLayer; the Quiz screen, which keeps the keyboard down while an
    /// asked step shows; QuizGuideTests.
    func shownStep(at stage: QuizGuideStage) -> QuizGuideShownStep? {
        guard let index = shownIndex(at: stage), let callout = steps[index].callout(at: stage) else { return nil }
        return QuizGuideShownStep(callout: callout, number: index + 1, count: steps.count)
    }

    /// Next: passes the step shown; past the last one, the callouts end as finished.
    ///
    /// Used by: QuizGuideLayer, at its card's Next; QuizGuideTests.
    func next(at stage: QuizGuideStage) {
        guard let index = shownIndex(at: stage) else { return }
        pass(through: index)
    }

    /// Skip: the callouts end now, for good.
    ///
    /// Used by: QuizGuideLayer, at its card's Skip; QuizGuideTests.
    func skip() {
        end(.skipped)
    }

    /// The student moved on from a question at `stage`: a checked step shown there,
    /// and the checked steps right after it, count as passed. Past the last, the
    /// callouts end as finished.
    ///
    ///     Continue on 3 of 4    3 and 4 passed, finished
    ///
    /// Used by: the Quiz screen, at Continue; QuizGuideTests.
    func questionLeft(at stage: QuizGuideStage) {
        guard stage != .asked, let index = shownIndex(at: stage) else { return }
        // The checked steps after it belong to the question left, and never wait for the next one.
        var lastOfQuestion = index
        while lastOfQuestion + 1 < steps.count, steps[lastOfQuestion + 1].showsOnceChecked {
            lastOfQuestion += 1
        }
        pass(through: lastOfQuestion)
    }

    /// The step the screen's stage shows: before Check, the current step if it is an
    /// asked one; once checked, the first checked step from the current one.
    private func shownIndex(at stage: QuizGuideStage) -> Int? {
        guard ending == nil else { return nil }
        switch stage {
        case .asked:
            guard stepIndex < steps.count, steps[stepIndex].callout(at: .asked) != nil else { return nil }
            return stepIndex
        case .checkedRight, .checkedMissed, .checkedMissedWithWhyButtons:
            return steps.indices.first { $0 >= stepIndex && steps[$0].callout(at: stage) != nil }
        }
    }

    /// Passes every step up to and including `index`; past the last, ends as finished.
    private func pass(through index: Int) {
        stepIndex = index + 1
        if stepIndex == steps.count { end(.finished) }
    }

    /// Ends the callouts on this screen and saves how, so they never show again.
    private func end(_ ending: GuideEnding) {
        guard self.ending == nil else { return }
        self.ending = ending
        seen.endQuizGuide(for: quizType, ending)
    }
}
