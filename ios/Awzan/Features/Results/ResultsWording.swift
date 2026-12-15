// The words Results writes from its model that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import SarfQuiz

extension ResultsModel {
    /// The setup the score came from, written beside it: what started the
    /// session (SessionKind.setupName, shared with History), then its quiz type.
    ///
    ///     preset(.salim) · identify   Sound verbs · Break down the word
    ///     custom · produce            Custom setup · Write the word
    ///     endless · identify          Endless · Break down the word
    ///
    /// Used by: the Results screen's head, under the title.
    var setupLabel: String { "\(sessionKind.setupName) · \(quizType.term.english)" }

    /// The screen's title: *Stopped* for a quiz quit before its last question, which
    /// the line over it says; *Done* for one finished, and for an endless one.
    ///
    ///     finished, or endless   Done
    ///     quit after 3 of 5      Stopped
    ///
    /// Used by: the Results screen's head, beside the ring.
    var title: String {
        switch stoppedEarly {
        case .some: ResultsCopy.stoppedTitle
        case .none: ResultsCopy.finishedTitle
        }
    }

    /// The score as a plain fraction, words right over words answered.
    ///
    ///     7 of 10   →   7 / 10
    ///
    /// Used by: the ring, in its middle.
    var scoreFraction: String { "\(score.correct) / \(score.answered)" }

    /// The score as VoiceOver reads the ring.
    ///
    ///     7 of 10   →   7 of 10 words right
    ///
    /// Used by: the ring.
    var scoreSpoken: String { "\(score.correct) of \(score.answered) words right" }

    /// The line over the head for a quiz that was quit; nil for one that was finished.
    ///
    ///     answered 7 of 20   →   You stopped after 7 of 20.
    ///
    /// Used by: the Results screen's head, over the ring.
    var stoppedEarlyLine: String? {
        stoppedEarly.map { "You stopped after \($0.answered) of \($0.length)." }
    }

    /// A row of By question's count, right over answered, with no spaces.
    ///
    ///     1 of 1   →   1/1
    ///
    /// Used by: ResultsByQuestionSection, beside each row's meter.
    static func rowCount(_ accuracy: Accuracy) -> String { "\(accuracy.correct)/\(accuracy.answered)" }

    /// A By question row's name: the glossary's label for its category, the doer's
    /// with the word the setting gave when Results was made.
    ///
    ///     doer, .pronoun   Pronoun
    ///     doer, .subject   Subject
    ///     voice            Voice
    ///
    /// Used by: ResultsByQuestionSection, beside each row's meter.
    func rowName(of row: CategoryAccuracy) -> String {
        row.judgementCategory.label(doerRowName: doerRowName)
    }

    /// A word's readings as Results prints them beside it: each quoted, as the
    /// answer sheet quotes one, joined by a dot.
    ///
    ///     [she helps / will help, you (m) help / will help]   “she helps / will help” · “you (m) help / will help”
    ///
    /// Used by: Miss.readingLine.
    // CHOICE: every reading is shown, each quoted, joined by a dot.
    // Off the main actor, since a Miss, which isn't on it, reads it.
    nonisolated static func readingLine(of readings: [String]) -> String {
        readings.map(\.quotedAsMeaning).joined(separator: " · ")
    }

    /// The label over the miss cards, counting them in words.
    ///
    ///     2 misses   Two to look at again
    ///     1 miss     One to look at again
    ///
    /// Used by: ResultsMissesSection.
    var missesHeading: String {
        let count = ResultsCopy.inWords(misses.count)
        return "\(count.prefix(1).uppercased())\(count.dropFirst()) to look at again"
    }

    // CHOICE: a streak of 0 is left out too: the session's answers are saved as
    // they are given, so 0 means they weren't, and nothing was added.
    /// The streak in words, under the setup line. Nil when the streak couldn't be
    /// read, or is 0.
    ///
    ///     5     Added to your streak — five days.
    ///     1     Added to your streak — one day.
    ///     nil   no line
    ///
    /// Used by: ResultsHeadSection.
    var streakLine: String? {
        guard let dayStreak, dayStreak > 0 else { return nil }
        let days = dayStreak == 1 ? "day" : "days"
        return "Added to your streak — \(ResultsCopy.inWords(dayStreak)) \(days)."
    }
}

extension ResultsModel.Miss {
    /// The word's readings beside it on the card. Nil when it has none, as some
    /// derived nouns don't.
    ///
    /// Used by: ResultsMissCard.
    var readingLine: String? { readings.isEmpty ? nil : ResultsModel.readingLine(of: readings) }
}

extension ResultsModel.Exit {
    /// The button's text.
    ///
    ///     sameSetupAgain   Same setup again
    ///     done             Done
    ///
    /// Used by: the buttons.
    var label: String {
        switch self {
        case .sameSetupAgain:
            return "Same setup again"
        case .done:
            return "Done"
        }
    }
}
