// A pool's chart cells, summed up: how many, and every value each fact takes.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Chart cell summaries")
struct ChartCellSummaryTests {
    /// What `word-pool.js` finds for Practice's first-open plan: sound verbs in
    /// forms I, II and X, past and present active marfūʿ.
    @Test func aSummaryHoldsEachFact() {
        let firstOpen = ChartCellSummary(
            count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
            pronounSlots: Set(PronounSlot.allCases))
        #expect(firstOpen.count == 1400)
        #expect(firstOpen.forms == [.i, .ii, .x])
        #expect(firstOpen.tenses == [.madi, .mudari])
        #expect(firstOpen.moods == [.raf])
        #expect(firstOpen.voices == [.malum])
        #expect(firstOpen.pronounSlots.count == 14)
    }
}
