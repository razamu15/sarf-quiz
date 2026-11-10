// The words Results' screen and sections print that the glossary doesn't have: its title, its section labels, its links and its counts in words.

import Foundation

// CHOICE: where Results shows what the quiz showed, it reads the quiz's own words,
// not a copy: a reading's quotation marks and a tip's line (QuizCopy.quotedReading,
// QuizCopy.tipLine), and the peek's column heads (QuizCopy.peekColumnHeads).
/// Results' own words, in one table, so every word it prints that the glossary
/// lacks can be read in one place.
///
///     title                 Done
///     inWords(5)            five
///     backToResults         Back to results
///
/// Used by: the Results screen and its sections; ResultsWording (the misses
/// heading, the streak line), whose tests read the counts in words.
enum ResultsCopy {
    /// The screen's title.
    ///
    /// Used by: the Results screen.
    static let title = "Done"

    /// The label over the rows of accuracy per question kind.
    ///
    /// Used by: ResultsByQuestionSection.
    static let byQuestion = "By question"

    /// The label over the words the session asked about.
    ///
    /// Used by: ResultsVocabularySection.
    static let vocabulary = "Vocabulary from this session"

    /// The link on a miss card that opens its word's chart.
    ///
    /// Used by: ResultsMissCard.
    static let seeTheTable = "See the table"

    /// The peek's one button, which closes it back to Results.
    ///
    /// Used by: the Results screen's peek.
    static let backToResults = "Back to results"

    /// What a typed miss says before the word as it was typed.
    ///
    /// Used by: ResultsMissCard.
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
