// What a service answers, compared with the golden corpus word by word. Shared by the engine parity tests.

import Testing
@testable import SarfCore

/// Compared scalar by scalar, not with `String ==`, which would call two orders
/// of a letter's marks the same word.
///
/// Used by: CorpusComparison.compare, for every word, noun and citation.
private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

/// What was compared with the corpus, and what differed.
///
///     var comparison = CorpusComparison()
///     try comparison.compareEveryRootForm(of: .salim, service: service, lexicon: lexicon, corpus: corpus)
///     comparison.words      →   11150
///     comparison.problems   →   []
///
/// Used by: SalimParityTests (roots and patterns), WithEngineTests,
/// CorpusComparisonTests, and each engine's parity test for its own group.
struct CorpusComparison {
    /// Corpus blocks compared: one per root-form, or one per pattern.
    var blocks = 0
    /// Chart words the corpus holds. A cell it leaves empty is still compared.
    var words = 0
    /// Derived nouns the corpus holds.
    var nouns = 0
    /// Citations the corpus holds.
    var citations = 0
    /// One line per answer that differs, naming the block and the cell.
    var problems: [String] = []

    /// Compares every chart word, derived noun and the citation of one block
    /// with what the closures answer.
    ///
    /// Used by: compareEveryRootForm, and SalimParityTests for the patterns.
    mutating func compare(_ block: CorpusBlock, _ label: String, word: (ChartShape, PronounSlot) -> String?,
                          noun: (DerivedNounType) -> String?, citation: () -> String?) {
        blocks += 1
        for shape in ChartShape.all {
            for slot in shape.tense.slots {
                let want = block.charts[shape]?[slot]
                if scalars(word(shape, slot)) != scalars(want) {
                    problems.append("\(label) \(shape.tense) \(shape.voice) \(String(describing: shape.mood)) \(slot)")
                }
                if want != nil { words += 1 }
            }
        }
        for type in DerivedNounType.inTheWebEngines {
            let want = block.derived[type]
            if scalars(noun(type)) != scalars(want) { problems.append("\(label) \(type)") }
            if want != nil { nouns += 1 }
        }
        if scalars(citation()) != scalars(block.citation) { problems.append("\(label) citation") }
        if block.citation != nil { citations += 1 }
    }

    /// Compares every form the lexicon records for every root of `group` with
    /// what `service` answers for it. A root-form missing from the corpus fails
    /// the test.
    ///
    /// Used by: SalimParityTests, WithEngineTests, CorpusComparisonTests, each
    /// engine's parity test.
    ///
    /// FUTURE FIX, a whole chart compared: `fullTable` isn't compared, only one word at a time. An engine
    /// that overrides `conjugateTable` needs its own test that a whole chart is
    /// its words one by one, as sālim's `aWholeChartIsItsWordsOneByOne` is.
    mutating func compareEveryRootForm(of group: VerbTypeGroup, service: ConjugationService,
                                       lexicon: LexiconService, corpus: GoldenCorpus) throws {
        for root in lexicon.roots where root.verbType.group == group {
            for form in root.recordedForms {
                let block = try #require(corpus.roots[root.key]?[form], "\(root.key) \(form)")
                compare(block, "\(root.key) \(form)",
                        word: { service.conjugate(ConjugationSpec(root: root, form: form, shape: $0), slot: $1) },
                        noun: { service.derivedNoun(root, form: form, type: $0) },
                        citation: { service.citation(root, form: form) })
            }
        }
    }
}
