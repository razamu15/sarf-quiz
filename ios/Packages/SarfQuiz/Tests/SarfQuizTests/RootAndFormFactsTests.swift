// What every question says about its word's verb: the root, then the form.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Root and form facts")
struct RootAndFormFactsTests {
    private let lexicon: LexiconService

    init() throws {
        lexicon = try LexiconService.load()
    }

    private func facts(_ key: String, _ form: VerbForm) throws -> [FeedbackFact] {
        let root = try #require(lexicon.root(forKey: key))
        return rootAndFormFacts(of: root, in: form)
    }

    /// يُقَدِّمَانِ is Form II of قدم.
    @Test func aFormIIWordGetsItsRootAndItsForm() throws {
        #expect(try facts("قدم", .ii) == [.root("قدم"), .formII])
    }

    /// تَنْصُرُ is Form I of نصر.
    @Test func aFormIWordGetsItsRootAndItsForm() throws {
        #expect(try facts("نصر", .i) == [.root("نصر"), .formI])
    }
}
