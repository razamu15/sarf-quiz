// An engine tried through `withEngine` before the app uses it.

import Foundation
import Testing
@testable import SarfCore

@Suite("An engine tried before the app uses it")
struct WithEngineTests {
    let lexicon: LexiconService
    let corpus: GoldenCorpus

    init() throws {
        lexicon = try LexiconService.load()
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
    }

    private struct Counts: Equatable {
        let blocks: Int
        let words: Int
        let nouns: Int
        let citations: Int
    }

    /// What the corpus holds for each group: the numbers its engine's parity
    /// test must reach with no difference.
    ///
    /// Used by: theStandInTriedForAnyGroupMatchesTheCorpus and
    /// theEngineTriedAnswersItsGroupAndNothingElseChanges.
    private let corpusCounts: [VerbTypeGroup: Counts] = [
        .salim:  Counts(blocks: 116, words: 11_150, nouns: 304, citations: 115),
        .mahmuz: Counts(blocks: 39,  words: 3_588,  nouns: 98,  citations: 38),
        .mudaaf: Counts(blocks: 101, words: 9_622,  nouns: 262, citations: 101),
        .mithal: Counts(blocks: 104, words: 9_864,  nouns: 269, citations: 104),
        .ajwaf:  Counts(blocks: 88,  words: 8_368,  nouns: 228, citations: 88),
        .naqis:  Counts(blocks: 130, words: 11_974, nouns: 329, citations: 129),
    ]

    private func counts(_ comparison: CorpusComparison) -> Counts {
        Counts(blocks: comparison.blocks, words: comparison.words, nouns: comparison.nouns, citations: comparison.citations)
    }

    /// The stand-in tried as a group's engine answers what the corpus holds,
    /// for every group that has words, sālim's own engine replaced included.
    @Test func theStandInTriedForAnyGroupMatchesTheCorpus() throws {
        for group in VerbTypeGroup.allCases where engineBacking(for: group) != .unbuilt {
            let service = try ConjugationService.withEngine(CorpusConjugator(corpus: corpus), for: group, corpus: corpus)
            var comparison = CorpusComparison()
            try comparison.compareEveryRootForm(of: group, service: service, lexicon: lexicon, corpus: corpus)
            let expected = try #require(corpusCounts[group], "\(group)")
            #expect(counts(comparison) == expected, "\(group)")
            #expect(comparison.problems.isEmpty, "\(group): \(comparison.problems.count) differ, for example \(comparison.problems.prefix(5))")
        }
    }

    /// The engine tried answers for its group, whatever `engineBacking` says
    /// for it. Every other group answers as the app has it:
    /// a group on its engine from that engine, a group still on the corpus from
    /// the stand-in, lafīf with nothing.
    @Test func theEngineTriedAnswersItsGroupAndNothingElseChanges() throws {
        let stub = StubConjugator("tried")
        let service = try ConjugationService.withEngine(stub, for: .mudaaf, corpus: corpus)
        let madd = try #require(lexicon.root(forKey: "مدد"))
        let spec = ConjugationSpec(root: madd, form: .i, shape: .madiMalum)
        #expect(service.conjugate(spec, slot: .p3ms) == "tried:I:madi:malum:3ms")
        #expect(stub.calls == ["conjugate"])

        for group in VerbTypeGroup.allCases where group != .mudaaf && engineBacking(for: group) != .unbuilt {
            var comparison = CorpusComparison()
            try comparison.compareEveryRootForm(of: group, service: service, lexicon: lexicon, corpus: corpus)
            #expect(counts(comparison) == corpusCounts[group], "\(group)")
            #expect(comparison.problems.isEmpty, "\(group): \(comparison.problems.prefix(5))")
        }
        #expect(stub.calls == ["conjugate"])
        // Only the sālim engine builds the patterns; the stand-in has none.
        #expect(service.waznCitation(form: .ii, bab: nil) == "فَعَّلَ يُفَعِّلُ")
        #expect(!service.hasEngine(.lafifMafruq))
        #expect(!service.hasEngine(.lafifMaqrun))
    }

    /// The service won't build with an engine for a group `engineBacking` says
    /// has nothing.
    @Test func aGroupWithNothingBehindItRefusesAnEngine() {
        #expect(throws: ConjugationError.backingMismatch(group: .lafif, declared: .unbuilt, registered: true)) {
            // Discarded, so a service built by mistake isn't printed whole, corpus and all.
            _ = try ConjugationService.withEngine(CorpusConjugator(corpus: corpus), for: .lafif, corpus: corpus)
        }
    }
}
