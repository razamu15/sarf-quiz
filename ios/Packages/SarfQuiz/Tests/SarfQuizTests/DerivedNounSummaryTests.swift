// A pool's derived nouns, summed up: how many, which kinds, and which forms they come from.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Derived noun summaries")
struct DerivedNounSummaryTests {
    /// What `word-pool.js` finds for sound verbs in forms I, II and X, asked as
    /// derived nouns.
    @Test func aSummaryHoldsEachFact() {
        let firstOpen = DerivedNounSummary(
            count: 141, derivedNounTypes: [.ismFail, .ismMaful, .masdar], forms: [.i, .ii, .x])
        #expect(firstOpen.count == 141)
        #expect(firstOpen.derivedNounTypes == [.ismFail, .ismMaful, .masdar])
        #expect(firstOpen.forms == [.i, .ii, .x])
    }
}
