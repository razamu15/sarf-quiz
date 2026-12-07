// What the derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.

import Foundation
// CHOICE: SarfCore is imported @testable, so a test can load its own few roots
// and make a verb in a form its root isn't used in.
@testable import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The parts of a derived-noun question")
struct DerivedQuestionPartsTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    /// مُسْتَخْرِج: اِسْتَخْرَجَ's ism fāʿil, "one who extracts".
    @Test func mustakhrij() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("خرج", .x, in: pool)
        let parts = DerivedQuestionParts(verb: verb, derivedNounType: .ismFail, in: pool)
        #expect(parts.wordSpec == WordSpec(root: verb.root, form: .x, position: .derivedNoun(type: .ismFail)))
        #expect(parts.gloss == "to extract")
        #expect(parts.citation == "اِسْتَخْرَجَ يَسْتَخْرِجُ")
        #expect(parts.readings == ["one who extracts"])
    }

    /// مسس in Form III is a stative: its ism mafʿūl is a word, but has no English
    /// reading, so it has no readings, not an empty one.
    @Test func aNounWithNoEnglishHasNoReadings() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("مسس", .iii, in: pool)
        #expect(pool.conjugation.derivedNoun(verb.root, form: .iii, type: .ismMaful) != nil)
        #expect(DerivedQuestionParts(verb: verb, derivedNounType: .ismMaful, in: pool).readings == [])
    }

    /// For every noun of every verb in the widest pool: the word spec is the noun's,
    /// the gloss its form's own and never empty, the name the service's, and the
    /// readings its English, once, or none.
    @Test func everyNounsParts() throws {
        let pool = samples.widestPool
        for verb in pool.candidates {
            for noun in pool.conjugation.derivedNouns(of: verb) {
                let label = Comment(rawValue: "\(verb.root.key) \(verb.form.name) \(noun.derivedNounType)")
                let parts = DerivedQuestionParts(verb: verb, derivedNounType: noun.derivedNounType, in: pool)
                #expect(parts.wordSpec == WordSpec(root: verb.root, form: verb.form,
                                                   position: .derivedNoun(type: noun.derivedNounType)), label)
                #expect(parts.gloss == verb.root.forms[verb.form]?.quizMeaning && !parts.gloss.isEmpty, label)
                #expect(parts.citation == pool.conjugation.citation(verb.root, form: verb.form), label)
                let reading = MeaningService.derivedNounMeaning(verb.root, form: verb.form, type: noun.derivedNounType)
                #expect(parts.readings == (reading.map { [$0] } ?? []), label)
                #expect(!parts.readings.contains(""), label)
            }
        }
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// خرج is not used in Form III, so a question about it there stops the app.
    @Test func aVerbNotUsedInItsFormStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let samples = try DerivedQuestionSamples()
            let pool = samples.widestPool
            let root = try samples.verb("خرج", .x, in: pool).root
            _ = DerivedQuestionParts(verb: RootInForm(root: root, form: .iii), derivedNounType: .ismFail, in: pool)
        }
        #expect(standardError(result).contains("خرج is not used in Form III"))
    }

    /// كَتَبَ with no bāb, which the lexicon allows in Form I, has its nouns
    /// (كَاتِب) but no name, so a question about it stops the app. No bundled root
    /// lacks one, so the test loads its own.
    @Test func aVerbWithNounsAndNoNameStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let samples = try DerivedQuestionSamples()
            let lexicon = try LexiconService.load(from: Data("""
                {"roots": [{"root": ["ك","ت","ب"], "type": "salim",
                            "forms": {"I": {"trans": true, "meanings": ["to write"]}}}]}
                """.utf8))
            let pool = samples.pool(of: lexicon, verbTypes: [.salim], forms: [.i])
            let verb = try samples.verb("كتب", .i, in: pool)
            _ = DerivedQuestionParts(verb: verb, derivedNounType: .ismFail, in: pool)
        }
        #expect(standardError(result).contains("كتب in Form I has nouns but no name"))
    }
    #endif
}
