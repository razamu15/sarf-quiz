// The mithāl engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. Every word, noun and citation must match.

import Foundation
import Testing
@testable import SarfCore

@Suite("Mithāl against the corpus")
struct MithalParityTests {
    let service: ConjugationService
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    /// CHOICE: withEngine, not load(), so these test this engine even if the
    /// switch to it is undone.
    init() throws {
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MithalConjugator(), for: .mithal, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    /// The 25 mithāl roots, 17 wāwī and 8 yāʾī, in every form they are used in:
    /// 104 root-forms.
    @Test func everyMithalRootFormMatchesTheCorpus() throws {
        let roots = lexicon.roots.filter { $0.verbType.group == .mithal }
        #expect(roots.count == 25)
        #expect(roots.filter { $0.verbType == .mithalWaw }.count == 17)
        #expect(roots.filter { $0.verbType == .mithalYa }.count == 8)
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .mithal, service: service, lexicon: lexicon, corpus: corpus)
        #expect(comparison.blocks == 104)
        #expect(comparison.words == 9_864)
        #expect(comparison.nouns == 269)
        #expect(comparison.citations == 104)
        #expect(comparison.problems.isEmpty, "\(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
    }

    /// The whole chart at once is the same words as one at a time.
    @Test func aWholeChartIsItsWordsOneByOne() throws {
        let engine = MithalConjugator()
        for root in lexicon.roots where root.verbType.group == .mithal {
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
