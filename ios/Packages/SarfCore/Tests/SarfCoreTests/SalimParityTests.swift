// The sālim engine against the golden corpus, which is what the JS engine
// produced for the same lexicon. The exit for the sālim unit: zero difference.
//
// Compared scalar by scalar, not with `String ==`, which would call two orders
// of a letter's marks the same word.

import Foundation
import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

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

    /// What was compared, and what differed.
    private struct Tally {
        var words = 0
        var nouns = 0
        var citations = 0
        var problems: [String] = []
    }

    private func compare(_ block: CorpusBlock, _ label: String, word: (ChartShape, PronounSlot) -> String?,
                         noun: (DerivedNounType) -> String?, citation: () -> String?, into tally: inout Tally) {
        for shape in ChartShape.all {
            for slot in shape.tense.slots {
                let want = block.charts[shape]?[slot]
                if scalars(word(shape, slot)) != scalars(want) {
                    tally.problems.append("\(label) \(shape.tense) \(shape.voice) \(String(describing: shape.mood)) \(slot)")
                }
                if want != nil { tally.words += 1 }
            }
        }
        for type in DerivedNounType.allCases {
            let want = block.derived[type]
            if scalars(noun(type)) != scalars(want) { tally.problems.append("\(label) \(type)") }
            if want != nil { tally.nouns += 1 }
        }
        if scalars(citation()) != scalars(block.citation) { tally.problems.append("\(label) citation") }
        if block.citation != nil { tally.citations += 1 }
    }

    /// The 25 sālim roots in every form they are used in: 116 root-forms.
    @Test func everySalimRootFormMatchesTheCorpus() throws {
        var tally = Tally()
        var blocks = 0
        for root in lexicon.roots where root.verbType == .salim {
            for form in root.recordedForms {
                let block = try #require(corpus.roots[root.key]?[form], "\(root.key) \(form)")
                compare(block, "\(root.key) \(form)",
                        word: { service.conjugate(ConjugationSpec(root: root, form: form, shape: $0), slot: $1) },
                        noun: { service.derivedNoun(root, form: form, type: $0) },
                        citation: { service.citation(root, form: form) },
                        into: &tally)
                blocks += 1
            }
        }
        #expect(blocks == 116)
        #expect(tally.words == 11_150)
        #expect(tally.nouns == 304)
        #expect(tally.citations == 115)
        #expect(tally.problems.isEmpty, "\(tally.problems.count) differ, for example \(tally.problems.prefix(5))")
    }

    /// The patterns are the engine run on ف-ع-ل, so they are sālim words too.
    @Test func everyPatternMatchesTheCorpus() {
        var tally = Tally()
        for (key, block) in corpus.wazn {
            compare(block, "wazn \(key.form) \(String(describing: key.bab))",
                    word: { service.waznOf(form: key.form, shape: $0, slot: $1, bab: key.bab) },
                    noun: { service.waznOfDerived(form: key.form, type: $0, bab: key.bab) },
                    citation: { service.waznCitation(form: key.form, bab: key.bab) },
                    into: &tally)
        }
        #expect(corpus.wazn.count == 15)
        #expect(tally.problems.isEmpty, "\(tally.problems.count) differ, for example \(tally.problems.prefix(5))")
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
