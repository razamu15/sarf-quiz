// The answer sheet once a question is checked: the verdict, the rows missed, a typed miss, the tips, the chart, and what Continue does.

import SarfCore
import SarfQuiz

extension QuizModel {
    /// The sheet that docks at the bottom once the question on screen is
    /// checked. Nil before Check.
    ///
    ///     تَنْصُرُ, the doer row missed    ✕ Not quite · Four rows right · **Who the doer can be** missed.
    ///                                    two readings · Full table · two tips · Continue
    ///
    /// Used by: the Quiz screen's bottom inset.
    var answerSheet: AnswerSheetContent? {
        guard let answer = run.currentAnswer else { return nil }
        let question = answer.question
        return AnswerSheetContent(
            isCorrect: answer.isCorrect,
            verdictNote: Self.rowsMissed(in: answer),
            readings: question.feedback.readings.map(QuizCopy.quotedReading),
            fullTable: Self.fullTableChart(of: question),
            typedMiss: Self.typedMiss(in: answer),
            facts: Self.answerSheetFacts(of: question.feedback),
            tips: Tip.shown(for: answer).map(QuizCopy.tipLine),
            continueStep: run.hasNext ? .nextQuestion : .seeResults)
    }

    /// The line under ✕ on a parse card with a wrong row: how many rows were
    /// right, and which were missed. Nil on a right card and on any other kind of
    /// question, which has one verdict and nothing more to say.
    ///
    ///     the doer row wrong   Four rows right · **Who the doer can be** missed.
    ///
    /// Used by: answerSheet; History's question screen, for a saved answer's note.
    static func rowsMissed(in answer: Answer) -> [AnswerSheetNotePart]? {
        guard !answer.isCorrect, case .parse(let judgements) = answer.given else { return nil }
        return QuizCopy.rowsMissed(rightCount: judgements.count(where: \.isCorrect),
                                   missedLabels: judgements.filter { !$0.isCorrect }.map(\.axis.label))
    }

    // CHOICE: the typed word is shown as graded, normalised and trimmed, because
    // divergeAt counts letters of that text and the mark must sit on the right one.
    /// What was typed over the right word, on a typed answer that missed. Nil on a
    /// right one and on any other kind of question.
    ///
    ///     يَنْصُرُ typed for يَنْصُرَ   →   divergeAt 3 · It diverges at letter 4.
    ///
    /// Used by: answerSheet; History's question screen, for a saved typed miss.
    static func typedMiss(in answer: Answer) -> TypedMiss? {
        switch (answer.question.response, answer.given) {
        case (.typed(let acceptedWord), .typed(let text, let divergeAt)):
            if answer.isCorrect { return nil }
            // grade() gives no letter only when the two words are the same.
            guard let divergeAt else {
                preconditionFailure("a typed miss differs from the right word at some letter")
            }
            return TypedMiss(typed: text, expected: acceptedWord, divergeAt: divergeAt,
                             note: QuizCopy.divergesAt(divergeAt))
        case (.choice, .choice), (.parse, .parse):
            return nil
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("an answer is given in its question's mode, and this \(answer.question.category) one was not")
        }
    }

    /// The chart the Full table opens, with the cells to outline: on a parse card
    /// every slot its rows mark right together, otherwise the word's own slot. Nil
    /// for a derived noun, which sits in no chart.
    ///
    ///     تَنْصُرُ on a parse card    muḍāriʿ maʿrūf marfūʿ · she, you (m)
    ///     the same, by gender, person and number   · he, she, you (m), you (f): the peek outlines she and you (m)
    ///     write يَنْصُرَ               muḍāriʿ maʿrūf manṣūb · he
    ///     نَاصِر, which derivative?   nil
    ///
    /// Used by: answerSheet; ResultsModel.Miss, for See the table, so the two peeks
    /// outline the same cells.
    nonisolated static func fullTableChart(of question: Question) -> FullTableChart? {
        switch question.wordSpec.position {
        case .derivedNoun:
            return nil
        case .chartCell(let shape, let slot):
            return FullTableChart(wordSpec: question.wordSpec, shape: shape,
                                  outlinedSlots: outlinedSlots(of: question, drawnSlot: slot))
        }
    }

    /// The cells the Full table outlines for a word in a chart.
    ///
    /// Used by: fullTableChart(of:).
    private nonisolated static func outlinedSlots(of question: Question, drawnSlot: PronounSlot) -> Set<PronounSlot> {
        switch question.response {
        case .choice, .typed:
            return [drawnSlot]
        case .parse(let rows):
            // CHOICE: a card whose doer row was dropped outlines the drawn cell alone,
            // as a question with no doer row says nothing of the others.
            // The peek outlines only the slots that also spell the word, so Gender,
            // Person and Number outline the same cells the doer row would.
            return doerSlotsMarkedRight(by: rows, drawnSlot: drawnSlot)
        }
    }
}
