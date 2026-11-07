// A which-derivative or which-form question's prompt card: the noun as it is, and its gloss quoted.

import Testing
@testable import Awzan

@MainActor
struct QuizDerivedWordPromptTests {
    /// The design's sample (PromptCard.html). It is the derived-word layout, not the word one.
    @Test func theNounAndItsQuotedGloss() {
        #expect(QuizDerivedWordPrompt.content(text: "اِسْتِظْلَال", gloss: "to seek shade")
            == .derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”"))
    }
}
