// What a saved question's screen scrolls: the ask, the card, the graded answers, the verdict and the sheet's details.

import SwiftUI

// CHOICE: drawn with the quiz's own views in their graded look, which take no taps:
// the ask heading, the prompt card, the parse rows, the options or the answer field,
// and the sheet's details.
// CHOICE: the ask's hint is not drawn: it tells a student how to answer, and this
// question is already answered.
// CHOICE: the card as it was offered, full size, since nothing docks under it here.
// CHOICE: a view of its own, so the screen scrolls it and a test can draw it
// outside the scroll view, which an offscreen drawing leaves blank.
/// One saved question exactly as it was offered: the ask and the card; every
/// option or chip in its saved order, each picked or not and right or not, as
/// the quiz drew it once checked; then the verdict, the rows missed and Full
/// table; a typed miss's diff, the facts and the tips.
///
///     Break down this word
///     تَنْصُرُ  “to help”
///     Form ✓ I · Tense ✓ present · ┃ Iʿrāb ✓ marfūʿ · Voice ✓ maʿrūf · Pronoun ✕ (every chip)
///     ✕ Not quite · Four rows right · Pronoun missed.          [Full table]
///     تَنْصُرُ — Form I · فِعْل مُضَارِع · …
///
/// Used by: HistoryQuestionScreen, in its scroll view; HistorySmokeTests.
struct HistoryQuestionContent: View {
    let model: HistoryQuestionModel
    /// What Full table does with the chart: the screen opens the peek.
    let openFullTable: (QuizModel.FullTableChart) -> Void
    /// The answer field's focus, which a checked field never takes.
    @FocusState private var isTyping: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            QuizAskSection(sentence: model.ask.sentence)
            QuizPromptSection(prompt: model.prompt, wordSpec: model.wordSpec, size: .full,
                              doerRowName: model.doerRowName)
            answers
            HistoryVerdictSection(model: model, openFullTable: openFullTable)
            AnswerSheetDetails(
                diff: model.typedMiss.map { miss in
                    AnswerDiff(typed: miss.typed, typedLabel: QuizCopy.typedLabel,
                               expected: miss.expected, expectedLabel: QuizCopy.expectedLabel,
                               marking: miss.differingClusters, note: miss.note)
                },
                // The verdict above already names the wrong rows.
                incorrectRows: nil,
                facts: model.facts,
                tips: model.tips)
        }
    }

    /// The answers in the question's own mode, graded; a tap on one does nothing.
    ///
    /// Used by: the body, under the card.
    @ViewBuilder
    private var answers: some View {
        switch model.answerArea {
        case .choice(let picking, let options):
            QuizChoiceAnswers(picking: picking, options: options) { _ in }
        case .typed(let text, let isCorrect):
            QuizTypedAnswer(text: text, isCorrect: isCorrect, isFocused: $isTyping, enter: { _ in }, submit: {})
        case .parse(let rows):
            QuizParseAnswers(rows: rows) { _, _ in }
        }
    }
}
