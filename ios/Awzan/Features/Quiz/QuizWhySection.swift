// One missed parse row's Why? card over the quiz, as the model words it.

import SwiftUI

/// The Why? card of one missed row, over the whole quiz: the row's name, You picked and
/// It is with their chips and words, or why the pick has none, the tip, and Got it. With
/// nothing picked wrong, the row's right answers, found and missed, in place of the two.
///
///     Voice · You picked maʿrūf يَكْتُبُ · It is majhūl يُكْتَبُ · the prefix tip · Got it
///     Pronoun · Both are right … · she هِيَ تَنْصُرُ · you (m) أَنْتَ تَنْصُرُ · the هِيَ and أَنْتَ tip · Got it
///
/// Used by: the Quiz screen, while a Why? card is open.
struct QuizWhySection: View {
    let explanation: QuizModel.RowExplanation
    /// What Got it and a tap on the dimmed quiz do: the screen closes the card.
    let close: () -> Void

    var body: some View {
        WhyCard(title: explanation.rowName, contents: explanation.contents, tip: explanation.tip,
                close: AnswerSheetButton(QuizCopy.gotIt, action: close))
    }
}
