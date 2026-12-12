// One saved question, pushed from its session: its content as it was offered and graded, and the Full table peek over it.

import SwiftUI

/// One saved question, exactly as it was offered, titled by its place in the
/// session. Full table raises the quiz's peek over it. The content draws and
/// the model decides; this scrolls the content and holds the open peek.
///
///     Question 3
///     (the card, the ask, the graded answers, the verdict, the facts)
///
/// Used by: HistorySessionScreen's destination, for a question's row.
struct HistoryQuestionScreen: View {
    let model: HistoryQuestionModel
    /// Where the peek's chart is drawn from.
    let fullTables: HistoryFullTables
    /// The Full table peek while it is open; nil when closed.
    @State private var peek: QuizPeekModel?

    var body: some View {
        ScrollView {
            HistoryQuestionContent(model: model) { peek = fullTables.peek($0) }
                .padding(.horizontal, Midad.space4)
                .padding(.top, Midad.space2)
                .padding(.bottom, Midad.space6)
        }
        .background(Midad.ground)
        .overlay { peekLayer }
        .navigationTitle(HistoryWording.questionTitle(model.position))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The Full table peek over the question, while it is open.
    ///
    /// Used by: the body, as its overlay.
    private var peekLayer: some View {
        ZStack {
            // The peek rises and goes back down itself, so it comes in and out with no transition.
            if let peek {
                FullTablePeek(citation: peek.citation, chartLabel: peek.chartLabel,
                              note: peek.note.map(QuizCopy.fullTableNote), layout: peek.layout,
                              cells: peek.cells, columnHeads: QuizCopy.peekColumnHeads,
                              rowHeads: QuizCopy.peekRowHeads,
                              labelling: fullTables.labelling,
                              backLabel: QuizCopy.backToTheQuestion) { self.peek = nil }
            }
        }
    }
}
