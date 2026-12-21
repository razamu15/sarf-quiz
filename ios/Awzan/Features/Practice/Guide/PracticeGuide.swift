// The Practice tour as it goes: which step the student is on, and how it ended.

import Observation
import SarfQuiz

/// The Practice tour, shown the first time Practice opens. It shows one step at a
/// time and ends, for good, at the last step's Done or at Skip.
///
///     guide.shownStep   1 of 7, the box in the middle
///     guide.next()      2 of 7, the first card
///     guide.skip()      ended, saved; nothing more
///
/// Used by: AppModel.startPracticeGuide() (makes one), RootView (draws it over the
/// tabs), the Practice screen (opens a card for it); PracticeGuideTests.
@MainActor @Observable
final class PracticeGuide {
    let steps: [PracticeGuideStep]
    /// The step on screen while the tour goes on.
    private(set) var stepIndex = 0
    /// How the tour ended; nil while it goes on.
    private(set) var ending: GuideEnding?

    @ObservationIgnored private let seen: GuidesSeen

    /// Used by: starting(seen:inThisLaunch:draft:infoButtonShown:shortCards:); PracticeGuideTests.
    init(steps: [PracticeGuideStep], seen: GuidesSeen) {
        precondition(!steps.isEmpty, "a tour with no steps is no tour")
        self.steps = steps
        self.seen = seen
    }

    /// The tour for this visit to Practice; nil when it has ended before or this
    /// launch holds the guides back.
    ///
    /// Used by: AppModel.startPracticeGuide(); PracticeGuideTests.
    static func starting(seen: GuidesSeen, inThisLaunch: GuidesInThisLaunch,
                         draft: PlanDraft, infoButtonShown: Bool,
                         shortCards: Set<PracticeCard> = []) -> PracticeGuide? {
        switch inThisLaunch {
        case .heldBack:       return nil
        case .shownUntilSeen: break
        }
        guard seen.practiceGuideEnding == nil else { return nil }
        return PracticeGuide(
            steps: PracticeGuideWording.steps(for: draft, infoButtonShown: infoButtonShown, shortCards: shortCards),
            seen: seen)
    }

    /// The step to show; nil once the tour has ended.
    ///
    /// Used by: PracticeGuideLayer, the Practice screen, RootView; PracticeGuideTests.
    var shownStep: PracticeGuideShownStep? {
        guard ending == nil else { return nil }
        return PracticeGuideShownStep(step: steps[stepIndex], number: stepIndex + 1, count: steps.count)
    }

    /// Next: the next step; past the last, the tour ends as finished.
    ///
    /// Used by: PracticeGuideLayer, at its card's Next; PracticeGuideTests.
    func next() {
        guard ending == nil else { return }
        if stepIndex + 1 == steps.count {
            end(.finished)
        } else {
            stepIndex += 1
        }
    }

    /// Skip: the tour ends now, for good.
    ///
    /// Used by: PracticeGuideLayer, at its card's Skip; PracticeGuideTests.
    func skip() {
        end(.skipped)
    }

    /// Ends the tour and saves how, so it never shows again.
    private func end(_ ending: GuideEnding) {
        guard self.ending == nil else { return }
        self.ending = ending
        seen.endPracticeGuide(ending)
    }
}
