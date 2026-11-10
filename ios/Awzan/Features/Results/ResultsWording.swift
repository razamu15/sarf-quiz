// The words Results writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import SarfQuiz

extension ResultsModel {
    /// The setup the score came from, written beside it: what started the
    /// session, then its quiz type.
    ///
    ///     preset(.salim) · identify   Sound verbs · Parse the word
    ///     custom · produce            Custom setup · Write the word
    ///     endless · identify          Endless · Parse the word
    ///
    /// Used by: the score line.
    var setupLabel: String { "\(sessionKind.setupName) · \(quizType.term.english)" }

    /// The score as a plain fraction, words right over words answered.
    ///
    ///     7 of 10   →   7 / 10
    ///
    /// Used by: the score line.
    var scoreFraction: String { "\(score.correct) / \(score.answered)" }
}

extension SessionKind {
    // CHOICE: a replay and a drill of the misses are named after the button that
    // started them; the docs name only a drill, custom and endless.
    /// What started a session, as the setup label names it.
    ///
    ///     replay           Same setup again
    ///     drillTheMisses   Your misses again
    ///
    /// Used by: ResultsModel.setupLabel.
    fileprivate var setupName: String {
        switch self {
        case .preset(let drill): return drill.setupName
        case .custom:            return "Custom setup"
        case .endless:           return "Endless"
        case .replay:            return "Same setup again"
        case .drillTheMisses:    return "Your misses again"
        }
    }
}

extension DrillPreset {
    // FUTURE FIX, one drill title: Home's drills own each drill's title. The
    // setup label should read it from there once Home's drill list exists.
    /// A Home drill, as the setup label names it.
    ///
    ///     salim   Sound verbs
    ///
    /// Used by: SessionKind.setupName.
    fileprivate var setupName: String {
        switch self {
        case .salim:  return "Sound verbs"
        case .mutall: return "Weak verbs"
        case .mazeed: return "Mazīd fīhi"
        }
    }
}

extension ResultsModel.Exit {
    // CHOICE: one miss reads "Drill this one again", not "Drill these 1 again".
    /// The button's text. Drill these again counts the questions it asks.
    ///
    ///     drillTheMisses, 3 questions   Drill these 3 again
    ///     drillTheMisses, 1 question    Drill this one again
    ///     sameSetupAgain                Same setup again
    ///     done                          Done
    ///
    /// Used by: the buttons.
    var label: String {
        switch self {
        case .drillTheMisses(let questions) where questions.count == 1:
            return "Drill this one again"
        case .drillTheMisses(let questions):
            return "Drill these \(questions.count) again"
        case .sameSetupAgain:
            return "Same setup again"
        case .done:
            return "Done"
        }
    }
}
