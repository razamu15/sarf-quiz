// The words the Practice screen writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfCore
import SarfQuiz

/// Practice's own words: the line under the title, the cards' titles and lines, the
/// answers' words, the group labels and the sentence under each, the lines saying how
/// to bring a row back, and the floating row's words. Every
/// sentence here is about the app: what a tap does, what Start does. The names of
/// grammar ideas (māḍī, Hollow, Break down the word) are the glossary's.
///
/// Used by: the Practice screen, its sections and its floating row; PracticeCardAnswers.
enum PracticeWording {
    static let screenTitle = "Practice"
    /// The one line under the title, saying what the tab is for.
    static let screenLine = "Build a quiz on exactly the ṣarf you want to practise."

    // MARK: The cards

    /// A card's title.
    ///
    /// Used by: the Practice screen.
    static func title(of card: PracticeCard) -> String {
        switch card {
        case .quizType: return "What kind of question"
        case .verbs:    return "Which verbs"
        case .charts:   return "Which charts"
        }
    }

    // CHOICE: each line opens with a different word, so three cards don't read
    // "Tick … to include" three times.
    /// The line under a closed card's title: what to do on the card.
    ///
    /// Used by: the Practice screen.
    static func line(of card: PracticeCard) -> String {
        switch card {
        case .quizType: return "Pick how each word is asked."
        case .verbs:    return "Tick one or more verb types and forms."
        case .charts:   return "Choose which tenses, voices and iʿrāb to include."
        }
    }

    /// What a screen reader says for a card being open or closed.
    ///
    /// Used by: the Practice screen's cards.
    static let cardDisclosure = DisclosureWords(
        expanded: "Expanded", collapsed: "Collapsed", hint: "Shows or hides this card's choices")

    // MARK: The answers

    /// A row with nothing ticked, said on its card's answer, since that is why Start
    /// gives nothing.
    static let noVerbTypeTicked = "No verb type ticked"
    static let noFormTicked = "No form ticked"
    static let noTenseTicked = "No tense ticked"
    static let noVoiceTicked = "No voice ticked"
    static let noMoodTicked = "No iʿrāb ticked"
    static let allForms = "All forms"

    // CHOICE: the number spelled out, as the design writes it, since every word
    // around it is English.
    /// Every verb type the app offers, ticked.
    ///
    ///     5   →   All five verb types
    ///
    /// Used by: PracticeCardAnswers.verbs(_:playableTypes:).
    static func allVerbTypes(_ offeredCount: Int) -> String {
        let english = NumberFormatter()
        english.locale = Locale(identifier: "en_US")
        english.numberStyle = .spellOut
        // A formatter that can't spell it leaves the figure, which says the same.
        return "All \(english.string(from: offeredCount as NSNumber) ?? String(offeredCount)) verb types"
    }

    // CHOICE: a run of three or more forms is shortened (I–IV); two side by side are
    // listed (I, II), as the design writes them. Form IX gets no chip, so VIII and X
    // are not a run.
    /// The ticked forms, in form order, with runs shortened.
    ///
    ///     I, II, X          Forms I, II, X
    ///     I, II, III, IV    Forms I–IV
    ///     VII               Form VII
    ///
    /// Used by: PracticeCardAnswers.verbs(_:playableTypes:).
    static func forms(_ ticked: Set<VerbForm>) -> String {
        let positions = VerbForm.allCases.indices.filter { ticked.contains(VerbForm.allCases[$0]) }
        var runs: [[Int]] = []
        for position in positions {
            if let last = runs.last?.last, last == position - 1 {
                runs[runs.count - 1].append(position)
            } else {
                runs.append([position])
            }
        }
        let numeral = { (position: Int) in VerbForm.allCases[position].term.english }
        let parts = runs.flatMap { run -> [String] in
            guard let first = run.first, let last = run.last, run.count >= 3 else { return run.map(numeral) }
            return [numeral(first) + "–" + numeral(last)]
        }
        return (positions.count == 1 ? "Form " : "Forms ") + parts.joined(separator: ", ")
    }

    // MARK: The question card

    /// At the top of the open question card, over its rows.
    static let quizTypeSentence = "Choose one kind of question for the quiz."

    // MARK: The verbs card

    static let verbTypeLabel = "Verb type"
    static let verbTypeSentence = "Select verb types you want to include."
    static let formLabel = "Form"
    static let formSentence = "Select which forms you want to include."

    // MARK: The charts card

    static let tenseLabel = "Tense"
    static let tenseSentence = "Select the tenses you want to practice."
    static let moodLabel = "Iʿrāb"
    static let moodSentence = "Select which endings of the muḍāriʿ you want to include."
    static let voiceLabel = "Voice"
    static let voiceSentence = "Select which voices you want."

    /// In the charts card's line, while the question kind is derived nouns, which sit in no chart.
    static let chartsDoNotApplyToDerivedNouns = "Charts do not apply to derived nouns."

    /// Under the Tense chips while the Iʿrāb row is hidden.
    static let tickMudariForMood = "Tick muḍāriʿ to choose iʿrāb."
    /// Under the Voice chips while they are off: the amr alone, or no tense.
    static let tickMadiOrMudariForVoice = "Tick māḍī or muḍāriʿ to choose a voice."

    // MARK: The floating row

    /// What a screen reader calls the lengths.
    static let lengthLabel = "How many"
    static let startLabel = "Start"

    /// Above the floating row, with Start off, when the setup gives no question.
    static let widenTheSelection = "Nothing — widen the selection"
    // CHOICE: "Nothing in scope", as the design draws an empty setup, not "≈ 0 words".
    /// The count of a setup that gives no question, and the words after it.
    static let nothingInScope = (figure: "Nothing", unit: "in scope")

    // CHOICE: one is singular: ≈ 1 word.
    /// A count that is not zero: about how many, and of what.
    ///
    ///     words(1400)       ≈ 1,400   words
    ///     questions(423)    ≈ 423     questions
    ///     words(1)          ≈ 1       word
    ///
    /// Used by: the "This setup asks" block, when the setup gives a question.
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
    /// A count as Practice writes it: `≈ 1,400`.
    ///
    /// Used by: count(_:).
    private static func approximately(_ count: Int) -> String {
        "≈ " + count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    // MARK: Start

    // CHOICE: where the empty setup's line goes, so the row says why in one line and
    // Start turns off, never an alert.
    /// Above the floating row, with Start off, after a Start drew no question from the
    /// draft as it is.
    static let noQuestionDrawn = "No question could be drawn — widen the selection"
}
