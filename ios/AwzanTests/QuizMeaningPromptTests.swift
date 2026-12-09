// A match-the-meaning question's prompt card: the reading quoted, and the root's tiles.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct QuizMeaningPromptTests {
    /// The design's sample (PromptCard.html): لَمْ يُعَلِّمَا, Form II, present jazm, they two (m).
    @Test func theQuotedReadingOverTheRootsTiles() throws {
        let jazm = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .jazm))
        let wordSpec = try LexiconWordSpecs.wordSpec("علم", .ii, .chartCell(shape: jazm, slot: .p3md))
        #expect(QuizMeaningPrompt.content(reading: "they two (m) did not teach", wordSpec: wordSpec)
            == .meaning(reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"]))
    }
}
