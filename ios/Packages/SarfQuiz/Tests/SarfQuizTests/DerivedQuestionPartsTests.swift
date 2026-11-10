// What the derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.

import SarfCore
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
                #expect(parts.gloss == verb.root.forms[verb.form]?.gloss && !parts.gloss.isEmpty, label)
                #expect(parts.citation == pool.conjugation.citation(verb.root, form: verb.form), label)
                let reading = MeaningService.derivedNounMeaning(verb.root, form: verb.form, type: noun.derivedNounType)
                #expect(parts.readings == (reading.map { [$0] } ?? []), label)
                #expect(!parts.readings.contains(""), label)
            }
        }
    }
}
