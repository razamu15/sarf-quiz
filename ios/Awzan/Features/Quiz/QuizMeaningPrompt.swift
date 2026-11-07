// The prompt card of a match-the-meaning question: the English reading, and the root's tiles.

import SarfCore
import SarfQuiz
import SwiftUI

/// The English reading alone, with the root's tiles beneath. No Arabic word: any would
/// be the answer.
///
///     “they two (m) did not teach”
///     ع ل م
///
/// Used by: QuizPromptSection, for a `meaning` prompt.
struct QuizMeaningPrompt: View {
    let reading: String
    /// The word the reading is of: the card shows only its root.
    let wordSpec: WordSpec
    let size: PromptCardSize

    var body: some View {
        PromptCard(Self.content(reading: reading, wordSpec: wordSpec), size: size)
    }

    /// The card's content: the reading in quotation marks, the root's letters.
    ///
    /// Used by: body, and QuizMeaningPromptTests.
    static func content(reading: String, wordSpec: WordSpec) -> PromptCardContent {
        .meaning(reading: reading.quotedOnPromptCard, radicals: wordSpec.rootLetters)
    }
}

#if DEBUG
/// The design's sample: لَمْ يُعَلِّمَا, Form II, present jazm, they two (m).
///
/// Used by: the two previews below.
@MainActor private func meaningSample(_ size: PromptCardSize) -> some View {
    QuizMeaningPrompt(
        reading: "they two (m) did not teach",
        wordSpec: QuizPromptPreview.wordSpec(
            "علم", .ii, .chartCell(shape: ChartShape(tense: .mudari, voice: .malum, mood: .jazm)!, slot: .p3md)),
        size: size)
}

#Preview("QuizMeaningPrompt · Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { meaningSample($0) }
}

#Preview("QuizMeaningPrompt · Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { meaningSample($0) }
        .preferredColorScheme(.dark)
}
#endif
