// What the student does to a run: pick or type, check, go on, and end the session.

import Foundation

extension QuizRun {
    /// Picks an option of the choice question on screen: one replaces, many toggles.
    ///
    ///     Which form is نَاصِر from?   pick(.form(.i))   →   picked [form(I)]
    ///
    /// Used by: the Quiz screen's model, as an option is tapped.
    public func pick(_ key: OptionKey) {
        requireUnchecked("pick(_:)")
        // CHOICE: a key the question doesn't offer is not turned down here: grade(),
        // the one judge, stops on it at Check.
        switch (currentQuestion.response, submission) {
        case (.choice(let selectionRule, _), .choice(let picked)):
            submission = .choice(picked: picking(key, by: selectionRule, in: picked))
        // CHOICE: a submission in another mode than its question's stops with its own
        // message. No intent makes one, but the switch names every pair.
        case (.choice, .typed), (.choice, .parse):
            preconditionFailure("the submission is not in the choice question's mode: \(submission)")
        case (.typed, _), (.parse, _):
            preconditionFailure("pick(_:) is for a choice question, and this \(currentQuestion.category) question isn't one")
        }
    }

    /// Picks a chip in one row of the parse card on screen, by that row's selection rule.
    ///
    ///     تَنْصُرُ   pick(.pronounSlot(.p3fs), in: .doer), then (.p2ms)   →   doer [she, you (m)]
    ///
    /// Used by: the Quiz screen's model, as a chip is tapped.
    public func pick(_ key: OptionKey, in axis: ParseAxis) {
        requireUnchecked("pick(_:in:)")
        switch (currentQuestion.response, submission) {
        case (.parse(let rows), .parse(var picked)):
            guard let row = rows.first(where: { $0.axis == axis }) else {
                preconditionFailure("a pick in the \(axis) row, which the card doesn't ask")
            }
            let rowPicked = picking(key, by: row.selectionRule, in: picked[axis] ?? [])
            // CHOICE: a row whose last chip is unticked has no entry, so a blank row is
            // written one way: with no entry, as before its first tap.
            picked[axis] = rowPicked.isEmpty ? nil : rowPicked
            submission = .parse(picked: picked)
        // CHOICE: a submission in another mode stops with its own message, as in pick(_:).
        case (.parse, .choice), (.parse, .typed):
            preconditionFailure("the submission is not in the parse card's mode: \(submission)")
        case (.choice, _), (.typed, _):
            preconditionFailure("pick(_:in:) is for a parse card, and this \(currentQuestion.category) question isn't one")
        }
    }

    /// What is in the answer field of the typed question on screen, as typed.
    ///
    /// Used by: the Quiz screen's model, as the field changes.
    public func enterText(_ text: String) {
        requireUnchecked("enterText(_:)")
        switch (currentQuestion.response, submission) {
        case (.typed, .typed):
            submission = .typed(text: text)
        // CHOICE: a submission in another mode stops with its own message, as in pick(_:).
        case (.typed, .choice), (.typed, .parse):
            preconditionFailure("the submission is not in the typed question's mode: \(submission)")
        case (.choice, _), (.parse, _):
            preconditionFailure("enterText(_:) is for a typed question, and this \(currentQuestion.category) question isn't one")
        }
    }

    /// Grades the submission, tells the recorder at once, and for an endless run
    /// draws the next question. The one way an answer is made.
    ///
    ///     تَنْصُرُ, doer [she] picked   →   wrong on the doer row; recorded; endless: the next card drawn
    ///
    /// Used by: the Quiz screen's model, on Check.
    @discardableResult public func check() -> Answer {
        requireUnchecked("check()")
        let answer = grade(currentQuestion, submission, answeredAt: now())
        answers.append(answer)
        recorder.record(answer)
        // An endless run draws its next question once the last one drawn is answered.
        if case .drawnOneAtATime(var stream) = source, currentIndex == questions.count - 1 {
            if let next = stream.next(from: pool, doerQuestionStyle: doerQuestionStyle) { questions.append(next) }
            source = .drawnOneAtATime(stream)
        }
        return answer
    }

    /// To the next question, with nothing picked.
    ///
    /// Used by: the Quiz screen's model, on Next.
    public func advance() {
        precondition(endedAt == nil, "advance() after the session ended")
        precondition(currentAnswer != nil, "advance() before the question on screen was checked")
        precondition(hasNext, "advance() with no next question")
        currentIndex += 1
        submission = Submission(blankFor: currentQuestion.response)
    }

    /// Ends the session the way it ended, and tells the recorder when: Results
    /// appears, or the student quits or ends an endless run. A session with no
    /// answers ends too, and the recorder keeps nothing of it.
    ///
    /// Used by: the quiz cover (See results and End quiz, through finish(); Quit, through quit()).
    public func end(_ ending: QuizRunEnding) {
        precondition(endedAt == nil, "end(_:) after the session ended")
        let endedAt = now()
        self.endedAt = endedAt
        self.ending = ending
        recorder.close(endedAt: endedAt)
    }

    /// Stops the app unless the question on screen can still be answered: the
    /// session goes on, and the question is not yet checked.
    ///
    /// Used by: the two picks, enterText(_:) and check().
    private func requireUnchecked(_ intent: String) {
        precondition(endedAt == nil, "\(intent) after the session ended")
        precondition(currentAnswer == nil, "\(intent) after the question on screen was checked")
    }
}

/// One tap on an option or chip, by its question's or row's rule: one replaces
/// the pick, many toggles it.
///
///     one,  [form(I)],  tap form(III)     →   [form(III)]
///     many, [she],      tap you (m)       →   [she, you (m)]
///     many, [she],      tap she           →   []
///
/// Used by: QuizRun's two picks.
private func picking(_ key: OptionKey, by selectionRule: SelectionRule, in picked: Set<OptionKey>) -> Set<OptionKey> {
    switch selectionRule {
    case .one:
        return [key]
    case .many:
        return picked.contains(key) ? picked.subtracting([key]) : picked.union([key])
    }
}
