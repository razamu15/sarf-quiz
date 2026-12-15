// The words Results' screen and sections print that the glossary doesn't have: its title, its section labels, its links and its counts in words.

import Foundation

// CHOICE: where Results shows what the quiz showed, it reads the quiz's own words,
// not a copy: the Explain card's heads and buttons (QuizCopy.whyYouPicked,
// QuizCopy.gotIt) and the peek's column heads (QuizCopy.peekColumnHeads).
/// Results' own words, in one table, so every word it prints that the glossary
/// lacks can be read in one place.
///
///     finishedTitle         Done
///     stoppedTitle          Stopped
///     inWords(5)            five
///
/// Used by: the Results screen and its sections; ResultsWording (the misses
/// heading, the streak line), whose tests read the counts in words.
enum ResultsCopy {
    /// The screen's title after a quiz finished, or an endless one ended.
    ///
    /// Used by: ResultsModel.title.
    static let finishedTitle = "Done"

    /// The screen's title after a quiz was quit before its last question.
    ///
    /// Used by: ResultsModel.title.
    static let stoppedTitle = "Stopped"

    /// The label over the rows of accuracy per question kind.
    ///
    /// Used by: ResultsByQuestionSection.
    static let byQuestion = "By question"

    /// What a typed miss says before the word as it was typed, on its card and as the
    /// head of its pop-up's column.
    ///
    /// Used by: ResultsMissCard; ResultsModel.explanations(of:lexicon:conjugation:).
    static let youWrote = "You wrote"

    // CHOICE: a fresh draw from the same pool that gives no question says so in one
    // line over the buttons, and Results stays up, so another tap can draw again.
    /// The line over the buttons when Same setup again drew no question.
    ///
    /// Used by: ResultsButtonsSection.
    static let sameSetupGaveNothing = "This setup gave no question this time."

    // CHOICE: spelled out in English whatever the phone's language, as the rest of
    // Results' words are.
    /// A count written out in English words, as the misses heading and the streak
    /// line say it.
    ///
    ///     2    two
    ///     21   twenty-one
    ///
    /// Used by: ResultsModel.missesHeading, ResultsModel.streakLine.
    static func inWords(_ count: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "en")
        guard let words = formatter.string(from: count as NSNumber) else {
            preconditionFailure("\(count) has no English words")
        }
        return words
    }
}
