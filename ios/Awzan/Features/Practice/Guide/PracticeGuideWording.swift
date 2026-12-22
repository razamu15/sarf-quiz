// The Practice tour's steps, written out in order, for the setup the tour starts on.

import SarfQuiz

// CHOICE: the steps are fixed when the tour starts. The tour takes every tap on the
// page but its box's, so the quiz type and the ? setting cannot change under it.
/// The Practice tour, step by step. The third card has two steps while it holds the
/// charts, and one while it holds the derived nouns. The ? step is there only while
/// the ? is on the floating row.
///
///     Break down the word, ? on    1 middle  2 first card  3 verbs  4 charts  5 charts opened  6 ?  7 length and Start
///     Derived nouns, ? on          1 middle  2 first card  3 verbs  4 derived nouns  5 ?  6 length and Start
///     ? off                        as above, without the ? step
///     Which charts is short        as above, without the opened step: it has nothing to tick
///
/// Used by: PracticeGuide.starting(seen:inThisLaunch:draft:infoButtonShown:shortCards:);
/// PracticeGuideWordingTests.
enum PracticeGuideWording {
    /// The tour's steps for the draft and the ? setting as they are when it starts. A short
    /// card, with nothing to choose on it, says what it holds and how to add to it.
    ///
    /// Used by: PracticeGuide.starting(seen:inThisLaunch:draft:infoButtonShown:shortCards:); PracticeGuideWordingTests.
    static func steps(for draft: PlanDraft, infoButtonShown: Bool,
                      shortCards: Set<PracticeCard> = []) -> [PracticeGuideStep] {
        var steps = [
            PracticeGuideStep(
                place: .middle, title: "Build your own quiz",
                line: "Each section allows you to change what you are tested on."),
            PracticeGuideStep(
                place: .pointsAt(.card(.quizType)), title: "What kind of question",
                line: "Select between multiple choice, writing out a word and others."),
            PracticeGuideStep(
                place: .pointsAt(.card(.verbs)), title: "Which verbs",
                line: shortCards.contains(.verbs)
                    ? "These are the verbs you've covered. When you've been taught more, add them here."
                    : "Then narrow down which type of verbs the quiz should include."),
        ]
        // Derived nouns sit in no chart, so their card is one step, with nothing to tick for a wider mix.
        if draft.chartAxesApply, shortCards.contains(.charts) {
            steps.append(PracticeGuideStep(
                place: .pointsAt(.card(.charts)), title: "Which charts",
                line: "This is the table you've covered. When you've been taught the next one, add it here."))
        } else if draft.chartAxesApply {
            steps.append(PracticeGuideStep(
                place: .pointsAt(.card(.charts)), title: "Which charts",
                line: "Now select which parts of a verb you want to test yourself on."))
            steps.append(PracticeGuideStep(
                place: .opens(.charts), title: "Tick more for a wider mix",
                line: "Each row narrows the quiz. The more you tick, the more kinds of words you'll be asked about."))
        } else {
            steps.append(PracticeGuideStep(
                place: .pointsAt(.card(.charts)), title: "Which derived nouns",
                line: "Now select which derived nouns of a verb you want to test yourself on."))
        }
        if infoButtonShown {
            steps.append(PracticeGuideStep(
                place: .pointsAt(.infoButton), title: "What this setup asks",
                line: "Tap ? to see which parts of the word you'll be asked, and which stay fixed."))
        }
        steps.append(PracticeGuideStep(
            place: .pointsAt(.lengthAndStart), title: "Then press start",
            line: "Pick the quiz length and tap Start."))
        return steps
    }
}
