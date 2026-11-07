// A parse question's prompt card: the word as it is, and its gloss quoted.

import Testing
@testable import Awzan

@MainActor
struct QuizWordPromptTests {
    /// The design's sample (PromptCard.html).
    @Test func theWordAndItsQuotedGloss() {
        #expect(QuizWordPrompt.content(text: "تَنْصُرُ", gloss: "to help")
            == .word(text: "تَنْصُرُ", gloss: "“to help”"))
    }
}
