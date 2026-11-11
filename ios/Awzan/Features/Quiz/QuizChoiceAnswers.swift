// The options of a choice question, full width, one under another, each drawn in the look the Quiz model gives it.

import SarfQuiz
import SwiftUI

/// A choice question's options, in the order the question shows them. A `many`
/// question shows its tick boxes from the first draw. Each option's look is the
/// model's; a tap only says which option. Each option carries its key as its id,
/// so the screen can scroll to the right one.
///
///     Which verb says this? “they two (f) did not hit”   four Arabic options; one tap answers
///
/// Used by: the Quiz screen, for a choice question.
struct QuizChoiceAnswers: View {
    let picking: AnswerPicking
    let options: [QuizModel.ShownOption]
    /// What a tap on an option does: the model's tapOption.
    let tap: (OptionKey) -> Void

    var body: some View {
        VStack(spacing: Midad.space2) {
            ForEach(options) { option in
                AnswerOptionButton(
                    english: option.english, arabic: option.arabic, governingParticle: option.governingParticle,
                    state: option.state, picking: picking
                ) { tap(option.key) }
                .id(option.key)
            }
        }
    }
}

#if DEBUG
/// A meaning question's four options, graded: the right one picked, the particle in every one.
///
/// Used by: the two previews below.
@MainActor private func gradedMeaningOptions() -> some View {
    let words = ["تَتَضَارَبَا", "تَضْرِبَا", "أَضْرِبْ", "تُضَارِبْنَ"]
    return QuizChoiceAnswers(picking: .one, options: words.enumerated().map { index, word in
        QuizModel.ShownOption(key: .word(word), english: nil, arabic: word, governingParticle: "لَمْ",
                              state: index == 1 ? .correct : .rest)
    }) { _ in }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("QuizChoiceAnswers · graded, Paper", traits: .sizeThatFitsLayout) { gradedMeaningOptions() }

#Preview("QuizChoiceAnswers · graded, Night", traits: .sizeThatFitsLayout) {
    gradedMeaningOptions().preferredColorScheme(.dark)
}
#endif
