// The prompt card of a parse question: the conjugated word, and its gloss.

import SwiftUI

/// The word to parse, large, with its form's gloss under it.
///
///     تَنْصُرُ
///     “to help”
///
/// Used by: QuizPromptSection, for a `word` prompt.
struct QuizWordPrompt: View {
    let text: String
    let gloss: String
    let size: PromptCardSize

    var body: some View {
        PromptCard(Self.content(text: text, gloss: gloss), size: size)
    }

    /// The card's content: the word as it is, the gloss in quotation marks.
    ///
    /// Used by: body, and QuizWordPromptTests.
    static func content(text: String, gloss: String) -> PromptCardContent {
        .word(text: text, gloss: gloss.quotedOnPromptCard)
    }
}

#if DEBUG
#Preview("QuizWordPrompt · Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { QuizWordPrompt(text: "تَنْصُرُ", gloss: "to help", size: $0) }
}

#Preview("QuizWordPrompt · Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { QuizWordPrompt(text: "تَنْصُرُ", gloss: "to help", size: $0) }
        .preferredColorScheme(.dark)
}
#endif
