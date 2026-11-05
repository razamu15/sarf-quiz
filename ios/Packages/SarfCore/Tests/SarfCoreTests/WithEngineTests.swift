// An engine tried through `withEngine` before the app uses it, judged by the corpus comparison.

import Foundation
import Testing
@testable import SarfCore

/// The corpus stand-in with one word changed: مَدَدْتُ becomes a wrong word.
private struct OneWordWrong: VerbTypeConjugator {
    let standIn: CorpusConjugator
    let wrongSpec: ConjugationSpec
    let wrongSlot: PronounSlot

    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        if spec == wrongSpec && slot == wrongSlot { return "خَطَأ" }
        return standIn.conjugate(spec, slot: slot)
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        standIn.derivedNoun(root: root, form: form, type: type)
    }

    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        standIn.recognitionCitation(root: root, form: form)
    }
}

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

    /// An engine that gets مَدَدْتُ wrong is found out for that one word, so the
    /// comparison sees the engine tried and not the app's stand-in.
    @Test func aWrongWordIsReportedAndNothingElse() throws {
        let root = try #require(lexicon.root(forKey: "مدد"))
        let spec = ConjugationSpec(root: root, form: .i, shape: .madiMalum)
        let wrong = OneWordWrong(standIn: CorpusConjugator(corpus: corpus), wrongSpec: spec, wrongSlot: .p1s)
        let service = try ConjugationService.withEngine(wrong, for: .mudaaf, corpus: corpus)

        #expect(service.conjugate(spec, slot: .p1s) == "خَطَأ")
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .mudaaf, service: service, lexicon: lexicon, corpus: corpus)
        #expect(counts(comparison) == corpusCounts[.mudaaf])
        #expect(comparison.problems == ["مدد i madi malum nil p1s"])
    }

    /// Trying an engine for one group leaves every other group as the app has
    /// it: the rest of the corpus groups on the stand-in, sālim on its engine,
    /// lafīf with nothing.
    @Test func theOtherGroupsAnswerAsTheAppHasThem() throws {
        let root = try #require(lexicon.root(forKey: "مدد"))
        let spec = ConjugationSpec(root: root, form: .i, shape: .madiMalum)
        let wrong = OneWordWrong(standIn: CorpusConjugator(corpus: corpus), wrongSpec: spec, wrongSlot: .p1s)
        let service = try ConjugationService.withEngine(wrong, for: .mudaaf, corpus: corpus)

        for group in VerbTypeGroup.allCases where group != .mudaaf && engineBacking(for: group) != .unbuilt {
            var comparison = CorpusComparison()
            try comparison.compareEveryRootForm(of: group, service: service, lexicon: lexicon, corpus: corpus)
            #expect(counts(comparison) == corpusCounts[group], "\(group)")
            #expect(comparison.problems.isEmpty, "\(group): \(comparison.problems.prefix(5))")
        }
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
