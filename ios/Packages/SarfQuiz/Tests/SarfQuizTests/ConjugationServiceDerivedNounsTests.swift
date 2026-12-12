// The derived nouns a verb makes: in type order, each one the service's, none it doesn't have.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The derived nouns of a verb")
struct ConjugationServiceDerivedNounsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The verb in this form, as the lexicon lists it. Used by: the tests below.
    private func verb(_ key: String, _ form: VerbForm) throws -> RootInForm {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        return try #require(lexicon.candidates(types: [root.verbType], forms: [form]).first { $0.root == root },
                            "\(key) has no Form \(form.rawValue)")
    }

    @Test func kataba() throws {
        #expect(conjugation.derivedNouns(of: try verb("كتب", .i)) == [
            DerivedNoun(derivedNounType: .ismFail, word: "كَاتِب"),
            DerivedNoun(derivedNounType: .ismMaful, word: "مَكْتُوب"),
            DerivedNoun(derivedNounType: .masdar, word: "كِتَابَة"),
            DerivedNoun(derivedNounType: .ismZarf, word: "مَكْتَب"),
        ])
    }

    /// خَرَجَ takes no object, so it has no ism mafʿūl.
    @Test func kharajaHasNoIsmMaful() throws {
        #expect(conjugation.derivedNouns(of: try verb("خرج", .i)) == [
            DerivedNoun(derivedNounType: .ismFail, word: "خَارِج"),
            DerivedNoun(derivedNounType: .masdar, word: "خُرُوج"),
            DerivedNoun(derivedNounType: .ismZarf, word: "مَخْرَج"),
        ])
    }

    /// For every verb in the lexicon: the nouns come in type order, each is the
    /// word the service writes, and every type left out is one it has none for.
    @Test func everyVerbsNounsAreTheServicesInTypeOrder() {
        let everyVerb = lexicon.candidates(types: Set(VerbType.allCases), forms: Set(VerbForm.allCases))
        for verb in everyVerb {
            let nouns = conjugation.derivedNouns(of: verb)
            let label = Comment(rawValue: "\(verb.root.key) \(verb.form.rawValue)")
            #expect(nouns.map(\.derivedNounType) == DerivedNounType.allCases.filter { type in
                nouns.contains { $0.derivedNounType == type }
            }, label)
            for type in DerivedNounType.allCases {
                let word = conjugation.derivedNoun(verb.root, form: verb.form, type: type)
                #expect(nouns.first { $0.derivedNounType == type }?.word == word, label)
            }
        }
    }

    /// Lafīf has no engine yet, so its verbs make no nouns, not even a recorded maṣdar.
    @Test func aVerbWithNoEngineMakesNone() throws {
        #expect(conjugation.derivedNouns(of: try verb("ولي", .i)).isEmpty)
    }
}
