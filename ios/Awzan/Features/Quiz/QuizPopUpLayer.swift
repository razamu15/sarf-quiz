// The Explain card and the Full table over the quiz, whichever is open.

import SarfQuiz
import SwiftUI

/// Draws what is open over the question, and closes it. A card fades in and out; the table
/// rises and goes back down itself.
///
/// Used by: the Quiz screen, over everything else.
struct QuizPopUpLayer: View {
    @Binding var popUp: QuizPopUp?
    /// Each missed row's Explain card, by row.
    let explanations: [ParseAxis: QuizModel.RowExplanation]
    let fullTableLabelling: ParadigmGridLabelling
    /// Looks the chart's words up, with what it marks, when its button is tapped.
    let makePeek: (QuizModel.FullTableChart, QuizModel.FullTableMarks) -> QuizPeekModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // One branch with and without the table, so the card stays in place under it.
            if let axis = popUp?.whyAxis, let explanation = explanations[axis] {
                QuizWhySection(explanation: explanation, table: popUp?.tableOverTheCard,
                               fullTableLabelling: fullTableLabelling,
                               openTable: { popUp = .tableOverWhyCard(axis, makePeek($0.chart, $0.marks)) },
                               goBackFromTheTable: goBackFromTheTable) { popUp = nil }
                    .transition(.opacity)
            }
            // The peek rises and goes back down itself, so it comes in and out with no transition.
            if case .table(let peek)? = popUp {
                QuizTablePeekSection(peek: peek, labelling: fullTableLabelling, backLabel: QuizCopy.backToTheQuestion,
                                     ground: .screen, goBack: goBackFromTheTable)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: popUp?.whyAxis)
    }

    /// Closes the table: back to the card it was opened from, or to the question.
    ///
    /// Used by: the body, once either table has gone back down.
    private func goBackFromTheTable() { popUp = popUp?.withoutTheTable }
}
