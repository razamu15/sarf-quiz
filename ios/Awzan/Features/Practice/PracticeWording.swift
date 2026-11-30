// The words the Practice sections write that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfCore
import SarfQuiz

/// Practice's own words: its section and axis labels, the chart scope's notes,
/// hint and count, the verb-type row's sentence, the setup bar's words, and the
/// Arabic keyboard sheet's. The names of grammar ideas (māḍī, Hollow, Parse the
/// word) are the glossary's.
///
/// Used by: the Practice sections, the Practice screen's title, the Arabic keyboard sheet.
enum PracticeWording {
    // MARK: The sections

    static let screenTitle = "Practice"
    static let quizTypeLabel = "What kind of question"
    static let verbTypeLabel = "Verb type"
    static let formLabel = "Form"

    // CHOICE: built from the groups held back, not one fixed sentence, so a group
    // released drops out of it.
    /// The sentence under the verb-type chips, naming the groups v1 can't play.
    /// Nil when every group can be played.
    ///
    ///     mahmuz, lafif   Hamzated and lafīf verbs arrive in a later version.
    ///     lafif           Lafīf verbs arrive in a later version.
    ///
    /// Used by: the Practice verb-type section.
    static func arriveLater(_ heldBackGroups: [VerbTypeGroup]) -> String? {
        guard let first = heldBackGroups.first else { return nil }
        // Only the first name starts the sentence; the rest are in lower case.
        let rest = heldBackGroups.dropFirst().map { $0.term.english.lowercased() }
        var names = first.term.english
        if let last = rest.last {
            names += rest.dropLast().map { ", " + $0 }.joined() + " and " + last
        }
        return "\(names) verbs arrive in a later version."
    }

    // MARK: The chart scope

    static let tenseLabel = "Tense"
    static let moodLabel = "Iʿrāb"
    static let voiceLabel = "Voice"

    /// After the Iʿrāb label while the muḍāriʿ is ticked.
    static let moodOfTheMudari = "of the muḍāriʿ"
    /// After the Iʿrāb label while it can't apply.
    static let moodNeedsTheMudari = "needs the muḍāriʿ"
    // CHOICE: Voice says what it needs when no tense is ticked, as Iʿrāb does
    // without the muḍāriʿ, so a disabled row always says why.
    /// After the Voice label while no tense is ticked.
    static let voiceNeedsATense = "needs the māḍī or the muḍāriʿ"
    /// Under the Voice chips when the amr is the only tense.
    static let amrIsOneChart = "The amr has neither voice nor iʿrāb — it is one chart on its own."

    /// The charts in scope out of all there are.
    ///
    ///     2   →   2 of 9
    ///
    /// Used by: the Practice chart scope's count.
    static func chartCount(_ chartsInScope: Int) -> String {
        "\(chartsInScope) of \(ChartShape.all.count)"
    }

    static let chartCountLabel = "charts in scope"

    // MARK: The setup bar

    static let setupBarHeading = "This setup asks"
    static let lengthLabel = "How many"
    static let startLabel = "Start"

    // CHOICE: the count is the number of kinds, so "1 not asked" is the same words.
    /// The collapsed line's note for the kinds the setup does not ask. Nil when none
    /// is retired.
    ///
    ///     2   →   2 not asked
    ///     0   →   nil
    ///
    /// Used by: the Practice setup bar.
    static func notAsked(_ retiredCount: Int) -> String? {
        retiredCount == 0 ? nil : "\(retiredCount) not asked"
    }

    /// What a screen reader says for the setup bar's first line being open or closed.
    ///
    /// Used by: the Practice setup bar.
    static let setupBarDisclosure = SetupBarDisclosureWords(
        expanded: "Expanded", collapsed: "Collapsed",
        hint: "Shows or hides each kind, and why some are not asked")

    /// In place of the live kinds when the setup gives no question.
    static let widenTheSelection = "Nothing — widen the selection"
    // CHOICE: "Nothing in scope", as the design draws an empty setup, not "≈ 0 words".
    /// The count of a setup that gives no question, and the words after it.
    static let nothingInScope = (figure: "Nothing", unit: "in scope")

    // CHOICE: one is singular: ≈ 1 word.
    /// A count that is not zero, as the setup bar says it: about how many, and of what.
    ///
    ///     words(1400)       ≈ 1,400   words
    ///     questions(423)    ≈ 423     questions
    ///     words(1)          ≈ 1       word
    ///
    /// Used by: the Practice setup bar, when the setup gives a question.
    static func count(_ questionCount: QuestionCount) -> (figure: String, unit: String) {
        switch questionCount {
        case .words(let count):
            return (approximately(count), count == 1 ? "word" : "words")
        case .questions(let count):
            return (approximately(count), count == 1 ? "question" : "questions")
        }
    }

    // CHOICE: grouped as English writes it (1,400), whatever the phone's region,
    // because every word around the number is English.
    /// A count as the setup bar writes it: `≈ 1,400`.
    ///
    /// Used by: count(_:).
    private static func approximately(_ count: Int) -> String {
        "≈ " + count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    // MARK: Start

    // CHOICE: in place of the live kinds, as the empty setup's line is, so the bar
    // says why in one line and Start turns off, never an alert.
    /// In place of the live kinds after a Start drew no question from the draft as it is.
    static let noQuestionDrawn = "No question could be drawn — widen the selection"
}
