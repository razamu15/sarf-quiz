// The sālim engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. The exit for the sālim unit: zero difference.

import Foundation
import Testing
@testable import SarfCore

@Suite("Sālim against the corpus")
struct SalimParityTests {
    let service: ConjugationService
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    init() throws {
        service = try ConjugationService.load()
        lexicon = try LexiconService.load()
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
    }

    /// The 25 sālim roots in every form they are used in: 116 root-forms.
    @Test func everySalimRootFormMatchesTheCorpus() throws {
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .salim, service: service, lexicon: lexicon, corpus: corpus)
        #expect(comparison.blocks == 116)
        #expect(comparison.words == 11_150)
        #expect(comparison.nouns == 304)
        #expect(comparison.citations == 115)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The patterns are the engine run on ف-ع-ل, so they are sālim words too.
    @Test func everyPatternMatchesTheCorpus() {
        var comparison = CorpusComparison()
        for (key, block) in corpus.wazn {
            comparison.compare(block, "wazn \(key.form) \(String(describing: key.bab))",
                               word: { service.waznOf(form: key.form, shape: $0, slot: $1, bab: key.bab) },
                               noun: { service.waznOfDerived(form: key.form, type: $0, bab: key.bab) },
                               citation: { service.waznCitation(form: key.form, bab: key.bab) })
        }
        #expect(corpus.wazn.count == 15)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = SalimConjugator()
        for root in lexicon.roots where root.verbType == .salim {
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
