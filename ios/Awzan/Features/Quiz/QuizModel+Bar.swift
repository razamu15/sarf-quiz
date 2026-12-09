// The bar above the question: where the session stands, and the parse rows it has stopped asking.

import SarfQuiz

extension QuizModel {
    /// A tick per question and the count for a run of a set length; the words
    /// right and wrong so far for an endless one, which has no total.
    ///
    ///     Practice for 10, on its third   fixedLength(now: 2, total: 10, count: "3 of 10")
    ///     endless, after 7 ✓ and 3 ✕      endless(right: 7, wrong: 3)
    ///
    /// Used by: the Quiz screen's bar.
    var barProgress: BarProgress {
        if run.isEndless {
            return .endless(right: run.score.correct, wrong: run.score.wrong)
        }
        guard let total = run.total else { preconditionFailure("a run of a set length has a total") }
        return .fixedLength(now: run.currentIndex, total: total,
                            count: QuizCopy.count(now: run.currentIndex, total: total))
    }

    /// The parse rows the session stopped asking, in card order. Empty while it
    /// asks every row it can.
    ///
    ///     Voice dropped   [Voice — no word fits every row]
    ///
    /// Used by: the Quiz screen, under the bar.
    var droppedRows: [DroppedRow] {
        ParseAxis.allCases.filter { run.droppedForSession.contains($0) }.map { DroppedRow(axis: $0, doerRowName: doerRowName) }
    }
}
