// The words the Practice screen writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfCore
import SarfQuiz

/// Practice's own words: the line under the title, the cards' titles and lines, the
/// answers' words, the group labels and the sentence under each, the lines saying how
/// to bring a row back, the setup pop-up's, and the floating row's words. Every
/// sentence here is about the app: what a tap does, what Start does. The names of
/// grammar ideas (māḍī, Hollow, Break down the word) are the glossary's.
///
/// Used by: the Practice screen, its sections and its floating row; PracticeCardAnswers.
enum PracticeWording {
    static let screenTitle = "Practice"
    /// The one line under the title, saying what the tab is for.
    static let screenLine = "Build a quiz on exactly the ṣarf you want to practise."

    // MARK: The cards

    /// A card's title. The third card holds the chart axes, or the derived noun kinds
    /// while the question kind is derived nouns.
    ///
    ///     charts card, identify        Which charts
    ///     charts card, derived nouns   Which derived nouns
    ///
    /// Used by: the Practice screen.
    static func title(of card: PracticeCard, for draft: PlanDraft) -> String {
        switch card {
        case .quizType: return "What kind of question"
        case .verbs:    return "Which verbs"
        case .charts:   return draft.chartAxesApply ? "Which charts" : "Which derived nouns"
        }
    }

    // CHOICE: each line opens with a different word, so three cards don't read
    // "Tick … to include" three times.
    /// The line under a closed card's title: what to do on the card.
    ///
    /// For a student who has not covered everything, it names only the rows the card draws:
    ///
    ///     covered past, present, manṣūb and majzūm   Choose which tenses and iʿrāb to include.
    ///
    /// Used by: the Practice screen, for a card that opens.
    static func line(of card: PracticeCard, for draft: PlanDraft, partial: PracticePartialCoverage? = nil) -> String {
        switch card {
        case .quizType:
            return "Pick how each word is asked."
        case .verbs:
            if let partial, !partial.drawsForms { return "Tick one or more verb types." }
            if let partial, !partial.drawsVerbTypes { return "Tick one or more forms." }
            return "Tick one or more verb types and forms."
        case .charts:
            guard draft.chartAxesApply else { return "Choose which derived nouns to include." }
            guard let partial else { return "Choose which tenses, voices and iʿrāb to include." }
            let rows = [partial.drawsTenses ? "tenses" : nil, partial.drawsVoices ? "voices" : nil,
                        partial.drawsMoods ? "iʿrāb" : nil].compactMap { $0 }
            let named = rows.count < 2 ? rows.joined()
                                       : rows.dropLast().joined(separator: ", ") + " and " + rows[rows.count - 1]
            return "Choose which \(named) to include."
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
    static let noDerivedNounTicked = "No derived noun ticked"
    static let allForms = "All forms"
    /// Before three of them, for a student who has covered the common verbs alone.
    static let commonVerbs = "Common verbs"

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

    /// In the Iʿrāb row's sentence's place, while its chips are off: no muḍāriʿ ticked.
    static let tickMudariForMood = "Tick muḍāriʿ to choose iʿrāb."
    static let tickMadiOrMudariForVoice = "Tick māḍī or muḍāriʿ to choose a voice."
    /// In the Voice row's sentence's place, while its chips are off: the amr alone, or no
    /// tense. It names only the tenses the student has covered.
    ///
    /// Used by: PracticeChartScopeSection.voiceAxis(_:partial:toggle:).
    static func tickATenseForVoice(partial: PracticePartialCoverage?) -> String {
        if let partial, !partial.choices.tenses.contains(.mudari) { return "Tick māḍī to choose a voice." }
        if let partial, !partial.choices.tenses.contains(.madi) { return "Tick muḍāriʿ to choose a voice." }
        return tickMadiOrMudariForVoice
    }

    // MARK: The derived nouns card

    static let derivedNounTypeLabel = "Derived noun"
    static let derivedNounTypeSentence = "Select which derived nouns you want to include."

    // MARK: The floating row

    /// What a screen reader calls the lengths.
    static let lengthLabel = "How many"
    static let startLabel = "Start"

    /// Above the floating row, with Start off, when the setup gives no question and no
    /// row is empty: every row has a tick, but no word fits them all.
    static let widenTheSelection = "Nothing — widen the selection"

    /// Above the floating row, with Start off, naming the first empty row to tick.
    ///
    ///     .verbType   Select a verb type
    ///     .mood       Select an iʿrāb
    ///
    /// Used by: PracticeStartRowSection.availability(_:emptyRow:startGaveNoQuestion:).
    static func select(_ row: PracticeEmptyRow) -> String {
        "Select \(PracticeSetupAsksWording.aRow(row))"
    }

    // MARK: Start

    // CHOICE: where the empty setup's line goes, so the row says why in one line and
    // Start turns off, never an alert.
    /// Above the floating row, with Start off, after a Start drew no question from the
    /// draft as it is.
    static let noQuestionDrawn = "No question could be drawn — widen the selection"
}
