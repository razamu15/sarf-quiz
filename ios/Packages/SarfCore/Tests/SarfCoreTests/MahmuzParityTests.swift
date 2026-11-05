// The mahmūz engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. The exit for the mahmūz unit: zero difference.

import Foundation
import Testing
@testable import SarfCore

@Suite("Mahmūz against the corpus")
struct MahmuzParityTests {
    let service: ConjugationService
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    init() throws {
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MahmuzConjugator(), for: .mahmuz, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// The 15 mahmūz roots in every form they are used in: 39 root-forms. ءخذ in
    /// Form VIII has no words, nouns or citation, so 38 of them have a citation.
    @Test func everyMahmuzRootFormMatchesTheCorpus() throws {
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .mahmuz, service: service, lexicon: lexicon, corpus: corpus)
        #expect(lexicon.roots.filter { $0.verbType.group == .mahmuz }.count == 15)
        #expect(comparison.blocks == 39)
        #expect(comparison.words == 3_588)
        #expect(comparison.nouns == 98)
        #expect(comparison.citations == 38)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = MahmuzConjugator()
        for root in lexicon.roots where root.verbType.group == .mahmuz {
            for form in root.recordedForms where service.conjugates(form) {
                for shape in ChartShape.all {
                    let spec = ConjugationSpec(root: root, form: form, shape: shape)
                    let table = engine.conjugateTable(spec)
                    for slot in shape.tense.slots {
                        #expect(table[slot] == engine.conjugate(spec, slot: slot), "\(root.key) \(form) \(shape) \(slot)")
                    }
                }
            }
        }
    }
}
