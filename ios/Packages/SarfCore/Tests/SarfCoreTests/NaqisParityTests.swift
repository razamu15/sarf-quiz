// The nāqiṣ engine against the golden corpus, which is what the JS engine produced for the same
// lexicon. Every word, noun and citation must match.

import Foundation
import Testing
@testable import SarfCore

@Suite("Nāqiṣ against the corpus")
struct NaqisParityTests {
    let service: ConjugationService
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    init() throws {
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so these test this engine even if the switch to it is undone.
        service = try ConjugationService.withEngine(NaqisConjugator(), for: .naqis, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// The 30 nāqiṣ roots, 13 with a wāw lām and 17 with a yāʾ, in every form they are used in:
    /// 130 root-forms. دعو in Form VIII has no words, nouns or citation (its tāʾ would assimilate),
    /// so 129 of them have a citation.
    @Test func everyNaqisRootFormMatchesTheCorpus() throws {
        let roots = lexicon.roots.filter { $0.verbType.group == .naqis }
        #expect(roots.count == 30)
        #expect(roots.filter { $0.verbType == .naqisWaw }.count == 13)
        #expect(roots.filter { $0.verbType == .naqisYa }.count == 17)
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .naqis, service: service, lexicon: lexicon, corpus: corpus)
        #expect(comparison.blocks == 130)
        #expect(comparison.words == 11_974)
        #expect(comparison.nouns == 329)
        #expect(comparison.citations == 129)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = NaqisConjugator()
        for root in lexicon.roots where root.verbType.group == .naqis {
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
