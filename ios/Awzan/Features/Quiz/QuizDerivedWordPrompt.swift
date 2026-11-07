// The prompt card of a which-derivative or which-form question: the derived noun, and its gloss.

import SwiftUI

/// The derived noun, large, with its form's gloss under it.
///
///     اِسْتِظْلَال
///     “to seek shade”
///
/// Used by: QuizPromptSection, for a `derivedWord` prompt.
struct QuizDerivedWordPrompt: View {
    let text: String
    let gloss: String
    let size: PromptCardSize

    var body: some View {
        PromptCard(Self.content(text: text, gloss: gloss), size: size)
    }

    /// The card's content: the noun as it is, the gloss in quotation marks.
    ///
    /// Used by: body, and QuizDerivedWordPromptTests.
    static func content(text: String, gloss: String) -> PromptCardContent {
        .derivedWord(text: text, gloss: gloss.quotedOnPromptCard)
    }
}

#if DEBUG
#Preview("QuizDerivedWordPrompt · Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { QuizDerivedWordPrompt(text: "اِسْتِظْلَال", gloss: "to seek shade", size: $0) }
}

#Preview("QuizDerivedWordPrompt · Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { QuizDerivedWordPrompt(text: "اِسْتِظْلَال", gloss: "to seek shade", size: $0) }
        .preferredColorScheme(.dark)
}
#endif
