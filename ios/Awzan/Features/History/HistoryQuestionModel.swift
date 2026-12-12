// One saved answer, shown as the quiz showed it once checked: the card, the ask, every option or chip graded in its saved order, and the answer sheet's words.

import SarfCore
import SarfQuiz

// CHOICE: the quiz's own values (QuizModel.Ask, AnswerArea, TypedMiss) and its
// label rules, so a saved answer is drawn by the quiz's own views and reads as it
// did when it was checked. Only the building from a saved answer, not a run, is here.
// FUTURE FIX, one graded presentation: the answer area's values and label rules
// are QuizModel's, read here too; they belong in a home the two screens share.
/// One saved answer, exactly as it was offered and judged: the card, the ask,
/// every option or chip in the order shown with what was picked and what was
/// right, and the answer sheet's verdict, typed diff, facts and tips. Worked out once, when the question screen opens.
///
///     تَنْصُرُ, the doer row missed   parse(Form ✓ I · Tense ✓ present · … · Pronoun ✕ he she ✓ you (m) missed …)
///                                   ✕ Not quite · Four rows right · Pronoun missed.
///
/// It decides nothing: every verdict is grade()'s, saved with the answer.
///
/// Used by: HistorySessionModel.questionModel(for:), HistoryQuestionScreen and its content,
/// HistoryQuestionModelTests.
@MainActor
struct HistoryQuestionModel {
    /// Its place in the session, from 1.
    let position: Int
    let prompt: Prompt
    /// The word on the doer's row, from the setting when the screen opened; the card,
    /// the rows and the tips name the row with it.
    let doerRowName: DoerRowName
    /// The word the question is about. Three cards read their tiles or pills off it.
    let wordSpec: WordSpec
    let ask: QuizModel.Ask
    /// Every option or chip, in the saved order, each graded.
    let answerArea: QuizModel.AnswerArea
    let isCorrect: Bool
    /// On a wrong parse card, how many rows were wrong; nil otherwise.
    let verdictNote: String?
    /// On a wrong parse card, the names of the rows that were wrong, in card order; nil otherwise.
    let incorrectRows: [String]?
    let fullTable: HistoryFullTable
    /// A typed answer that missed; nil otherwise.
    let typedMiss: QuizModel.TypedMiss?
    let facts: AnswerSheetFacts
    /// The tips the sheet showed, one for each missed row that has one, each under
    /// its row's name. None after a right answer.
    let tips: [AnswerSheetTip]

    /// Used by: HistorySessionModel.questionModel(for:), HistoryQuestionModelTests.
    init(_ question: HistoryQuestion, fullTables: HistoryFullTables, doerRowName: DoerRowName) {
        let answer = question.answer
        position = question.position
        self.doerRowName = doerRowName
        prompt = answer.question.prompt
        wordSpec = answer.question.wordSpec
        ask = QuizModel.Ask(sentence: answer.question.ask, hint: answer.question.hint,
                            hintExample: answer.question.hintExample)
        answerArea = Self.gradedAnswerArea(of: answer, doerRowName: doerRowName)
        isCorrect = answer.isCorrect
        verdictNote = QuizModel.mistakeCount(in: answer)
        incorrectRows = QuizModel.incorrectRows(in: answer, doerRowName: doerRowName)
        fullTable = fullTables.fullTable(of: answer.question)
        typedMiss = QuizModel.typedMiss(in: answer)
        facts = QuizModel.answerSheetFacts(of: answer.question.feedback, doerRowName: doerRowName)
        tips = QuizModel.answerSheetTips(for: answer, doerRowName: doerRowName)
    }

    /// ✓ or ✕.
    ///
    /// Used by: HistoryVerdictSection.
    var verdict: VerdictMark { isCorrect ? .tick : .cross }

    /// `Correct` or `Not quite`, as the sheet said it.
    ///
    /// Used by: HistoryVerdictSection.
    var verdictWord: String { isCorrect ? QuizCopy.correct : QuizCopy.notQuite }

    /// The answers as the quiz drew them once checked, read off the saved answer:
    /// every option or chip in the order shown, each picked or not and right or
    /// not; each parse row with grade()'s verdict.
    ///
    ///     a choice, ism fāʿil picked, ism mafʿūl right   choice(one, [ism fāʿil wrong, ism mafʿūl missed, maṣdar rest])
    ///     the parse card, the doer row missed          parse([Form ✓, …, Pronoun ✕ (every chip)])
    ///     typed يَنْصُرُ for يَنْصُرَ                    typed("يَنْصُرُ", isCorrect: false)
    ///
    /// Used by: init, for answerArea.
    private static func gradedAnswerArea(of answer: Answer, doerRowName: DoerRowName) -> QuizModel.AnswerArea {
        switch (answer.question.response, answer.given) {
        case (.choice(let selectionRule, let options), .choice(let picked)):
            return .choice(picking: QuizModel.picking(selectionRule), options: options.map { option in
                let (english, arabic) = QuizModel.optionLabel(option.key)
                return QuizModel.ShownOption(
                    key: option.key, english: english, arabic: arabic, governingParticle: option.governingParticle,
                    state: .graded(isPicked: picked.contains(option.key), isRight: option.isCorrect))
            })
        case (.typed, .typed(let text, _)):
            return .typed(text: text, isCorrect: answer.isCorrect)
        case (.parse(let rows), .parse(let judgements)):
            let axes = rows.map(\.axis)
            return .parse(rows: rows.map { row in
                guard let judgement = judgements.first(where: { $0.axis == row.axis }) else {
                    preconditionFailure("a saved parse card has a verdict for its \(row.axis) row")
                }
                return QuizModel.ShownParseRow(
                    axis: row.axis, label: row.axis.label(doerRowName: doerRowName), note: row.selectionRule.instruction,
                    level: QuizModel.level(of: row.axis, onCardAsking: axes), picking: QuizModel.picking(row.selectionRule),
                    chips: row.options.map { option in
                        QuizModel.ShownChip(key: option.key, label: QuizModel.chipLabel(option.key),
                                            state: .graded(isPicked: judgement.picked.contains(option.key),
                                                           isRight: option.isCorrect))
                    },
                    isCorrect: judgement.isCorrect)
            })
        case (.choice, _), (.typed, _), (.parse, _):
            preconditionFailure("a saved \(answer.question.category) answer was given in another mode than its question's")
        }
    }
}
