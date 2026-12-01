// A session's questions in the order asked, each opening as it was offered; one this version can't read keeps its place.

import SwiftUI

/// Every question of the session read so far, in the order asked, in one group:
/// a readable one as a row that opens it, one this version can't read as a quiet
/// row with its time, in its place.
///
///     Every question, as it was asked
///     [ تَنْصُرُ  ✕  Who the doer can be — you said she; it is she and you (m). › ]
///     [ An answer this version can't show   21:31 ]
///     [ كَتَبْنَا  ✓  “we wrote” › ]
///
/// Used by: HistorySessionScreen, under the header.
struct HistoryQuestionListSection: View {
    let questions: [HistorySessionModel.QuestionRow]
    /// What a readable row's tap does: the screen pushes its question.
    let open: (HistoryQuestion) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(HistoryCopy.everyQuestion)
            if !questions.isEmpty {
                ListGroup {
                    ForEach(questions) { question in
                        switch question {
                        case .readable(let row):
                            HistoryQuestionRow(row: row) { open(row.question) }
                        case .unreadable(_, let answeredAt):
                            SessionRow.unreadable(HistoryCopy.unreadableAnswer, subtitle: answeredAt)
                        }
                    }
                }
            }
        }
    }
}
