// What every question says about its word's verb: the root, the form, and the root's Form I verb when the lexicon has one.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Root and form facts")
struct RootAndFormFactsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    private func facts(_ key: String, _ form: VerbForm) throws -> [FeedbackFact] {
        let root = try #require(lexicon.root(forKey: key))
        return rootAndFormFacts(of: root, in: form, conjugation: conjugation)
    }

    /// يُقَدِّمَانِ is Form II, and قدم is in the lexicon in Form I: the sheet names that
    /// verb by its citation, with the meaning the quiz asks of it.
    @Test func aFormIIWordWhoseRootHasAFormIGetsItsFormIVerb() throws {
        #expect(try facts("قدم", .ii) == [
            .root("قدم"), .formII, .formIVerb("قَدُمَ يَقْدُمُ", "to be old / ancient"),
        ])
    }

    /// تَنْصُرُ is Form I: its own verb is the Form I verb, so it gets no second one.
    @Test func aFormIWordGetsItsRootAndNoFormIVerb() throws {
        #expect(try facts("نصر", .i) == [.root("نصر"), .formI])
    }

    /// شرك has no Form I in the lexicon, though شَرِكَ is Arabic: the sheet says nothing
    /// of a Form I, neither a verb nor that it has none.
    @Test func aRootWithNoFormIInTheLexiconGetsNoFormIFact() throws {
        #expect(try facts("شرك", .viii) == [.root("شرك"), .formVIII])
    }

    /// The seven roots the lexicon has with no Form I, each in a form it is used in.
    @Test func everyRootWithNoFormIGetsNoFormIFact() throws {
        for key in ["شرك", "حمر", "صلو", "لبي", "أدي", "وصي", "وري"] {
            let root = try #require(lexicon.root(forKey: key))
            #expect(root.forms[.i] == nil, "\(key)")
            let form = try #require(root.recordedForms.first)
            let made = rootAndFormFacts(of: root, in: form, conjugation: conjugation)
            #expect(!made.contains { $0.kind == .formIVerb }, "\(key)")
            #expect(made.first == .root(key), "\(key)")
        }
    }
}
