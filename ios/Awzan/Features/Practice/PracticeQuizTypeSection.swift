// The question card's controls: one sentence, then the four kinds of quiz as rows, the draft's one chosen.

import SarfQuiz
import SwiftUI

/// The kind of quiz, as four rows in the order the quiz types are listed, a hairline
/// between each, under one sentence saying to choose one. One is chosen and says what
/// it asks; a tap chooses another.
///
///     Choose one kind of question for the quiz.
///     ◉  Break down the word
///     ○  Write the word
///     ○  Derived nouns
///     ○  Match the meaning
///
/// Used by: PracticeScreen, in the What kind of question card; the previews below.
struct PracticeQuizTypeSection: View {
    let model: PracticeModel
    /// What the student has covered; nil when nothing is left out.
    var partial: PracticePartialCoverage? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // The whole screen follows the choice in one motion: these rows, the card's
        // height, the cards under it.
        let motion = PracticeQuizTypeRow.motion(reduceMotion: reduceMotion)
        let rows = Self.rows(model.draft, partial: partial) { quizType in
            withAnimation(motion) { model.choose(quizType) }
        }
        VStack(alignment: .leading, spacing: 0) {
            // The same style as the sentence under each chip group's label.
            Text(PracticeWording.quizTypeSentence)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(rows.indices, id: \.self) { index in
                if index > 0 {
                    Rectangle().fill(Midad.line).frame(height: 1)
                }
                rows[index]
            }
        }
        // The last row's own 12pt of tap room sits inside the card's padding; the
        // first row's is the gap under the sentence.
        .padding(.bottom, -Midad.space3)
    }

    /// Every kind of quiz, or those the coverage has words for: Derived nouns once they are
    /// covered, and the others once a chart table is.
    ///
    ///     covered the past   every kind but Derived nouns
    ///
    /// Used by: rows(_:partial:choose:).
    nonisolated static func offeredQuizTypes(partial: PracticePartialCoverage?) -> [QuizType] {
        guard let partial else { return QuizType.allCases }
        return QuizType.allCases.filter { quizType in
            quizType.wordsSitInCharts ? !partial.choices.tenses.isEmpty : partial.choices.offersDerivedNouns
        }
    }

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// The rows, in the order the quiz types are listed: each the glossary's name,
    /// Arabic and line, chosen when it is the draft's type, and choosing its own type
    /// when tapped.
    ///
    /// Used by: the body; PracticeQuizTypeSectionTests.
    static func rows(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil,
                     choose: @escaping @MainActor (QuizType) -> Void) -> [PracticeQuizTypeRow] {
        offeredQuizTypes(partial: partial).map { quizType in
            PracticeQuizTypeRow(
                name: quizType.term.english,
                arabic: quizType.term.arabic,
                summary: quizType.summary,
                isSelected: draft.quizType == quizType
            ) {
                choose(quizType)
            }
        }
    }
}

#if DEBUG
#Preview("PracticeQuizTypeSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeQuizTypeSection(model: .preview())
        .frame(width: 318)
        .padding(Midad.space5)
        .background(Midad.raised)
}

#Preview("PracticeQuizTypeSection · Derived nouns, Night", traits: .sizeThatFitsLayout) {
    PracticeQuizTypeSection(model: .preview { draft, _ in draft.quizType = .derived })
        .frame(width: 318)
        .padding(Midad.space5)
        .background(Midad.raised)
        .preferredColorScheme(.dark)
}
#endif
