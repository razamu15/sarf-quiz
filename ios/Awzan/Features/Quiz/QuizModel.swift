// What the Quiz screen shows, read off one quiz run, and the five things a student does to it.

import Observation
import SarfQuiz

// CHOICE: the model keeps the run and the word for the doer's row, and nothing else.
// Every value it gives is worked out from the run each time the screen reads it, so
// nothing on screen can drift from what the run holds.
// CHOICE: @Observable though it stores nothing observed, so the screen holds it in
// @State. The views are told of a change through the run they read by way of it.
/// What the Quiz screen shows, read off one run, and what a student does to it.
/// Nothing else is stored here: the bar, each option's look, Check and the answer
/// sheet are worked out from the run each time the screen draws.
///
///     model.barProgress            .fixedLength(now: 2, total: 10, count: "3 of 10")
///     model.answerArea             .parse(rows: Form · Tense · Iʿrāb · Voice · Pronoun)
///     model.tapChip(.pronounSlot(.p3fs), in: .doer)
///     model.checkButton            .enabled once every row has a chip
///     model.check()
///     model.answerSheet?.verdictNote   1 mistake
///     model.answerSheet?.incorrectRows [Pronoun]
///
/// It never ends the session. End quiz, Quit and See results go to the quiz cover,
/// which ends the run.
///
/// Used by: the Quiz screen, which makes one from its run, once, and keeps it in
/// @State; AppModelOpenQuizTests; QuizModelTests and the other QuizModel tests.
@MainActor @Observable
final class QuizModel {
    /// The session on screen. The model reads it and calls its intents; it never
    /// ends it.
    let run: QuizRun
    /// The word on the doer's row, from the setting when the screen was made. The model
    /// writes every row name with it; it is never saved with an answer.
    let doerRowName: DoerRowName

    init(run: QuizRun, doerRowName: DoerRowName) {
        self.run = run
        self.doerRowName = doerRowName
    }
}

// MARK: - What the student does

extension QuizModel {
    // CHOICE: the model checks a one-pick question on its tap, so one tap answers
    // and the screen has no Check to call for it.
    /// A tap on an option of the choice question on screen. On a one-pick question
    /// the tap answers: the option is picked and checked at once. On a many-pick
    /// question it ticks or unticks, and Check answers.
    ///
    ///     Which verb says this? “she will not be helped”   tapOption(.word("تُنْصَرَ"))   →   checked
    ///
    /// Used by: the Quiz screen's options, as one is tapped.
    func tapOption(_ key: OptionKey) {
        guard case .choice(let selectionRule, _) = run.currentQuestion.response else {
            preconditionFailure("an option was tapped on a \(run.currentQuestion.category) question, which has none")
        }
        run.pick(key)
        switch selectionRule {
        case .one:  run.check()
        case .many: break
        }
    }

    /// A tap on a chip in one row of the parse card on screen. A one-pick row
    /// replaces its pick; a many-pick row ticks or unticks.
    ///
    /// Used by: the Quiz screen's parse rows, as a chip is tapped.
    func tapChip(_ key: OptionKey, in axis: ParseAxis) {
        run.pick(key, in: axis)
    }

    // CHOICE: the field's last write is dropped here, beside the one intent it reaches,
    // and the run's stop on typing after Check or the end stays for every other caller.
    /// What is in the answer field of the typed question on screen, as typed.
    /// The field writes its text once more as it lets go of the keyboard, and that
    /// can come after the question stopped taking typing: Quit and End quiz end the
    /// run before the cover closes or Results takes the page. A write once the run
    /// has ended, or once the question is checked, is not typing and does nothing.
    ///
    ///     يَنْصُ typed, ✕   →   the run ends; the field writes يَنْصُ as the cover closes; nothing changes
    ///
    /// Used by: the Quiz screen's answer field, as it changes and as it lets go.
    func enterText(_ text: String) {
        guard run.endedAt == nil, !isChecked else { return }
        run.enterText(text)
    }

    /// Grades what is picked or typed. The answer sheet then shows.
    ///
    /// Used by: the Quiz screen's Check, and Return in the answer field.
    func check() {
        run.check()
    }

    /// To the next question, with nothing picked.
    ///
    /// Used by: the answer sheet's Continue, while `answerSheet?.continueStep` is
    /// `.nextQuestion`.
    func advance() {
        run.advance()
    }
}

// MARK: - The question on screen

extension QuizModel {
    /// Whether the question on screen has been answered.
    ///
    /// Used by: the card's size, the ask, Check, and every option's look; the Quiz
    /// screen, which raises the sheet and scrolls to the answers when it turns true.
    var isChecked: Bool { run.currentAnswer != nil }

    /// Which question of the run is on screen, counted from 0.
    ///
    /// Used by: the Quiz screen, to start each question scrolled to the top, with
    /// the answer field focused on a typed one.
    var questionIndex: Int { run.currentIndex }

    /// What the prompt card shows.
    ///
    /// Used by: the Quiz screen's prompt card.
    var prompt: Prompt { run.currentQuestion.prompt }

    /// The word the question is about. Three cards read their tiles or pills off it.
    ///
    /// Used by: the Quiz screen's prompt card.
    var promptWordSpec: WordSpec { run.currentQuestion.wordSpec }

    /// Whether Check leaves the title, the card and the hint where they are. It does on a
    /// parse card, whose rows the student compares with what they just ticked; any other
    /// question gives their room to the answers and the sheet.
    ///
    /// Used by: promptCardSize; ask; the Quiz screen, which pins them.
    var staysPutOnCheck: Bool {
        switch run.currentQuestion.response {
        case .parse:          true
        case .choice, .typed: false
        }
    }

    /// Compact on a parse card, before Check and after it; on any other question full
    /// while it is asked and compact once it is answered, so the answers and the sheet fit under it.
    ///
    /// Used by: the Quiz screen's prompt card.
    var promptCardSize: PromptCardSize { staysPutOnCheck || isChecked ? .compact : .full }

    /// The line under the card once a parse card is checked: how to see a mistake. Nil
    /// after a right answer, with no row that explains itself, and before Check.
    ///
    ///     تَنْصُرُ, the doer row missed   Tap a mistake to see why.
    ///
    /// Used by: the Quiz screen, in the hint's place; QuizModelTests.
    func checkedHint(hasWhyButtons: Bool) -> String? {
        guard staysPutOnCheck, isChecked, hasWhyButtons else { return nil }
        return QuizCopy.tapAMistake
    }

    /// The question in one sentence above the card, and how to answer it under the
    /// card. Nil once a question other than a parse card is answered: the sheet needs the
    /// room, and the answers already say what was asked.
    ///
    ///     parse     Break down this word · Answer every row, then tap Check.
    ///     produce   Write this verb · Put a ḥaraka on every letter: · دَرَسَ / درس
    ///
    /// Used by: the Quiz screen, above and under the card.
    var ask: Ask? {
        if isChecked && !staysPutOnCheck { return nil }
        let question = run.currentQuestion
        return Ask(sentence: question.ask, hint: question.hint, hintExample: question.hintExample)
    }

    /// Whether the Check button is there, and whether it takes a tap. A one-pick
    /// question has none, because a tap answers it; an answered question has none,
    /// because the sheet's Continue has taken its place.
    ///
    ///     parse card, the doer row blank       disabled
    ///     parse card, every row picked         enabled
    ///     a one-pick choice                    hidden
    ///     typed, the field only spaces         disabled
    ///
    /// Used by: the Quiz screen's Check.
    var checkButton: CheckButton {
        if isChecked { return .hidden }
        switch (run.currentQuestion.response, run.submission) {
        case (.choice(.one, _), .choice):
            return .hidden
        case (.choice(.many, _), .choice(let picked)):
            return picked.isEmpty ? .disabled : .enabled
        case (.typed, .typed(let text)):
            return TypedAnswerField.canCheck(text) ? .enabled : .disabled
        case (.parse(let rows), .parse(let picked)):
            // Every row the card asks needs a chip: a blank row is unanswered, not wrong.
            let everyRowPicked = rows.allSatisfy { picked[$0.axis]?.isEmpty == false }
            return everyRowPicked ? .enabled : .disabled
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("the submission is not in the \(run.currentQuestion.category) question's mode")
        }
    }

    /// Whether ✕ asks "Quit this quiz?" before leaving: only once something has
    /// been answered, on any question so far. With nothing answered it just leaves.
    ///
    /// Used by: the Quiz screen's ✕.
    var quitAsksFirst: Bool { !run.answers.isEmpty }
}
