// The muḍāʿaf engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. The exit for the muḍāʿaf unit: zero difference.

import Foundation
import Testing
@testable import SarfCore

@Suite("Muḍāʿaf against the corpus")
struct MudaafParityTests {
    let service: ConjugationService
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    init() throws {
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MudaafConjugator(), for: .mudaaf, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// The 30 muḍāʿaf roots in every form they are used in: 101 root-forms.
    @Test func everyMudaafRootFormMatchesTheCorpus() throws {
        #expect(lexicon.roots.filter { $0.verbType.group == .mudaaf }.count == 30)
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .mudaaf, service: service, lexicon: lexicon, corpus: corpus)
        #expect(comparison.blocks == 101)
        #expect(comparison.words == 9_622)
        #expect(comparison.nouns == 262)
        #expect(comparison.citations == 101)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = MudaafConjugator()
        for root in lexicon.roots where root.verbType.group == .mudaaf {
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
