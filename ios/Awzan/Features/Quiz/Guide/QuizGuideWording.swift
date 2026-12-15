// The callouts each quiz type's first question shows, as a table, and the words on the callout's buttons.

import SarfQuiz

// CHOICE: the table lives in the wording file, each step's target beside its two
// lines, so a step reads as one row and the words are tested without drawing.
/// Every quiz type's callouts, written out step by step, and the callout's own words.
///
///     identify   1 the first row   2 Check       3 after Check: an Explain row, or the answer card  4 the answer card
///     produce    1 the prompt card 2 the field   3 after Check: the answer card                     4 the answer card
///
/// Used by: QuizGuide (reads a type's plan), QuizGuideCard (the buttons and the count);
/// QuizGuideWordingTests.
enum QuizGuideWording {
    /// The callouts a quiz type's first question shows, in order, or none and why.
    ///
    /// Used by: QuizGuide.starting(for:seen:inThisLaunch:); QuizGuideWordingTests.
    static func plan(for quizType: QuizType) -> QuizGuidePlan {
        switch quizType {
        case .identify:
            return .callouts([
                .whileAsked(QuizGuideCallout(
                    target: .firstParseRow, title: "Answer every row",
                    line: "Each row is one fact about the word. Some take more than one answer.")),
                .whileAsked(QuizGuideCallout(
                    target: .checkButton, title: "Then tap Check",
                    line: "You can change your answers until you are ready.")),
                .onceChecked(
                    right: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root letters and other facts."),
                    missed: QuizGuideCallout(
                        target: .answerSheet, title: "The card shows your mistakes",
                        line: "Each incorrect answer has a tip inside."),
                    missedWithWhyButtons: QuizGuideCallout(
                        target: .firstWhyRow, title: "Tap Explain to see the mistake",
                        line: "It lets you compare words side by side.")),
                .onceChecked(
                    right: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root letters and other facts."),
                    missed: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root, its facts and a tip for what you missed."),
                    missedWithWhyButtons: nil),
            ])
        case .produce:
            return .callouts([
                .whileAsked(QuizGuideCallout(
                    target: .promptCard, title: "These facts describe one word",
                    line: "Your answer must match all of them.")),
                .whileAsked(QuizGuideCallout(
                    target: .typedField, title: "Type it with every ḥaraka",
                    line: "Then tap Check.")),
                // A written word is graded whole, so it never has Explain buttons.
                .onceChecked(
                    right: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root letters and other facts."),
                    missed: QuizGuideCallout(
                        target: .answerSheet, title: "See where it went wrong",
                        line: "The card marks the letters that differ."),
                    missedWithWhyButtons: nil),
                .onceChecked(
                    right: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root letters and other facts."),
                    missed: QuizGuideCallout(
                        target: .answerSheet, title: "Swipe up on the card for more details.",
                        line: "It shows the word's root, its facts and a tip for what you missed."),
                    missedWithWhyButtons: nil),
            ])
        case .derived:
            return .noCallouts(.oneTapAnswersIt)
        case .fromMeaning:
            return .noCallouts(.oneTapAnswersIt)
        }
    }

    static let next = "Next"
    /// The last step's Next.
    static let done = "Done"
    static let skip = "Skip"

    /// Which step this is, of how many: `1 of 4`.
    ///
    /// Used by: QuizGuideCard.
    static func stepCount(_ number: Int, of count: Int) -> String {
        "\(number) of \(count)"
    }
}
