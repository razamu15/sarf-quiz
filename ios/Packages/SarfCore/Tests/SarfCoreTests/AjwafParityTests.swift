// The ajwaf engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. The exit for the ajwaf unit: zero difference.

import Foundation
import Testing
@testable import SarfCore

@Suite("Ajwaf against the corpus")
struct AjwafParityTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so these test this engine even if the
        // switch to it is undone.
        service = try ConjugationService.withEngine(AjwafConjugator(), for: .ajwaf, corpus: corpus)
        lexicon = try LexiconService.load()
        self.corpus = corpus
    }

    let corpus: GoldenCorpus

    /// The 26 hollow roots, و and ي together, in every form they are used in:
    /// 88 root-forms.
    @Test func everyAjwafRootFormMatchesTheCorpus() throws {
        #expect(lexicon.roots.filter { $0.verbType.group == .ajwaf }.count == 26)
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .ajwaf, service: service, lexicon: lexicon, corpus: corpus)
        #expect(comparison.blocks == 88)
        #expect(comparison.words == 8_368)
        #expect(comparison.nouns == 228)
        #expect(comparison.citations == 88)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = AjwafConjugator()
        for root in lexicon.roots where root.verbType.group == .ajwaf {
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
