// "What kind of question": the four quiz-type cards, two by two, the draft's one chosen.

import SarfQuiz
import SwiftUI

/// The kind of quiz, as four cards in the order the quiz types are listed, two to
/// a row. One is chosen; a tap chooses another.
///
///     Parse the word     Write the word
///     Derived nouns      Match the meaning
///
/// Used by: the previews below. Built for the Practice screen, which lays out the sections.
struct PracticeQuizTypeSection: View {
    let model: PracticeModel

    var body: some View {
        let rows = Self.rows(model.draft, choose: model.choose)
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(PracticeWording.quizTypeLabel)
            Grid(horizontalSpacing: Midad.space2, verticalSpacing: Midad.space2) {
                ForEach(rows.indices, id: \.self) { row in
                    GridRow {
                        ForEach(rows[row].indices, id: \.self) { column in
                            rows[row][column]
                        }
                    }
                }
            }
        }
    }

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// The cards, two to a row, in the order the quiz types are listed: each the
    /// glossary's name, Arabic and line, chosen when it is the draft's type, and
    /// choosing its own type when tapped.
    ///
    /// Used by: the body; PracticeQuizTypeSectionTests.
    static func rows(_ draft: PlanDraft, choose: @escaping @MainActor (QuizType) -> Void) -> [[PracticeQuizTypeCard]] {
        let cards = QuizType.allCases.map { quizType in
            PracticeQuizTypeCard(
                name: quizType.term.english,
                arabic: quizType.term.arabic,
                summary: quizType.summary,
                isSelected: draft.quizType == quizType
            ) {
                choose(quizType)
            }
        }
        return stride(from: 0, to: cards.count, by: 2).map { Array(cards[$0..<min($0 + 2, cards.count)]) }
    }
}

#if DEBUG
#Preview("PracticeQuizTypeSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeQuizTypeSection(model: .preview())
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeQuizTypeSection · Derived nouns, Night", traits: .sizeThatFitsLayout) {
    PracticeQuizTypeSection(model: .preview { draft, _ in draft.quizType = .derived })
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
        .preferredColorScheme(.dark)
}
#endif
