// A derived noun: which noun it is, and the word.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Derived nouns")
struct DerivedNounTests {
    /// كَاتِب is the ism fāʿil of كتب in Form I, as the service writes it.
    @Test func aNounIsItsTypeAndItsWord() throws {
        let kataba = try #require(try LexiconService.load().root(forKey: "كتب"), "كتب is not in the lexicon")
        let noun = DerivedNoun(derivedNounType: .ismFail, word: "كَاتِب")
        #expect(noun.derivedNounType == .ismFail)
        #expect(noun.word == "كَاتِب")
        #expect(try ConjugationService.load().derivedNoun(kataba, form: .i, type: noun.derivedNounType) == noun.word)
    }
}
