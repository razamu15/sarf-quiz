// What the corpus comparison reports when an engine differs from the corpus by one answer.

import Foundation
import Testing
@testable import SarfCore

/// The corpus stand-in with one chart word replaced. A nil replacement leaves
/// the word out.
///
/// Used by: aWrongWordIsReportedAndNothingElse,
/// aWrongPastThirdPersonIsReportedInTheCitationToo,
/// theSameWordWithItsMarksInAnotherOrderIsReported and
/// anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus.
private struct OneWordReplaced: VerbTypeConjugator {
    let standIn: CorpusConjugator
    let spec: ConjugationSpec
    let slot: PronounSlot
    let replacement: String?

    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        if spec == self.spec && slot == self.slot { return replacement }
        return standIn.conjugate(spec, slot: slot)
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        standIn.derivedNoun(root: root, form: form, type: type)
    }

    func regularIsmZarf(root: Root, bab: Bab) -> String? { nil }

    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        standIn.recognitionCitation(root: root, form: form)
    }
}

/// The corpus stand-in with one derived noun replaced. A nil replacement leaves
/// the noun out.
///
/// Used by: aWrongNounIsReportedAndNothingElse and
/// anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus.
private struct OneNounReplaced: VerbTypeConjugator {
    let standIn: CorpusConjugator
    let rootKey: String
    let form: VerbForm
    let type: DerivedNounType
    let replacement: String?

    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? {
        standIn.conjugate(spec, slot: slot)
    }

    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        if root.key == rootKey && form == self.form && type == self.type { return replacement }
        return standIn.derivedNoun(root: root, form: form, type: type)
    }

    func regularIsmZarf(root: Root, bab: Bab) -> String? { nil }

    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        standIn.recognitionCitation(root: root, form: form)
    }
}

@Suite("Corpus comparison")
struct CorpusComparisonTests {
    let lexicon: LexiconService
    let corpus: GoldenCorpus
    let madd: Root

    init() throws {
        lexicon = try LexiconService.load()
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        madd = try #require(lexicon.root(forKey: "مدد"))
    }

    /// Every muḍāʿaf root-form compared, through a service whose muḍāʿaf engine is `engine`.
    ///
    /// Used by: every test in this suite but the missing root-form one.
    private func compareMudaaf(_ engine: any VerbTypeConjugator) throws -> CorpusComparison {
        let service = try ConjugationService.withEngine(engine, for: .mudaaf, corpus: corpus)
        var comparison = CorpusComparison()
        try comparison.compareEveryRootForm(of: .mudaaf, service: service, lexicon: lexicon, corpus: corpus)
        return comparison
    }

    /// مَدَدْتُ replaced: that word alone differs.
    @Test func aWrongWordIsReportedAndNothingElse() throws {
        let spec = ConjugationSpec(root: madd, form: .i, shape: .madiMalum)
        let comparison = try compareMudaaf(OneWordReplaced(
            standIn: CorpusConjugator(corpus: corpus), spec: spec, slot: .p1s, replacement: "خَطَأ"))
        #expect(comparison.blocks == 101)
        #expect(comparison.problems == ["مدد i madi malum nil p1s"])
    }

    /// مَدَّ replaced: the citation مَدَّ يَمُدُّ is built from it, so it differs too.
    @Test func aWrongPastThirdPersonIsReportedInTheCitationToo() throws {
        let spec = ConjugationSpec(root: madd, form: .i, shape: .madiMalum)
        let comparison = try compareMudaaf(OneWordReplaced(
            standIn: CorpusConjugator(corpus: corpus), spec: spec, slot: .p3ms, replacement: "خَطَأ"))
        #expect(comparison.problems == ["مدد i madi malum nil p3ms", "مدد i citation"])
    }

    /// مَادّ replaced: that noun alone differs.
    @Test func aWrongNounIsReportedAndNothingElse() throws {
        let comparison = try compareMudaaf(OneNounReplaced(
            standIn: CorpusConjugator(corpus: corpus), rootKey: "مدد", form: .i, type: .ismFail, replacement: "خَطَأ"))
        #expect(comparison.problems == ["مدد i ismFail"])
    }

    /// مَدَّ and مَادّ left out: each is reported, and the counts are still what
    /// the corpus holds, not what the engine answered.
    @Test func anAnswerLeftOutIsReportedAndStillCountedFromTheCorpus() throws {
        let spec = ConjugationSpec(root: madd, form: .i, shape: .madiMalum)
        let noWord = try compareMudaaf(OneWordReplaced(
            standIn: CorpusConjugator(corpus: corpus), spec: spec, slot: .p3ms, replacement: nil))
        #expect(noWord.problems == ["مدد i madi malum nil p3ms", "مدد i citation"])
        #expect(noWord.words == 9_622)
        #expect(noWord.citations == 101)

        let noNoun = try compareMudaaf(OneNounReplaced(
            standIn: CorpusConjugator(corpus: corpus), rootKey: "مدد", form: .i, type: .ismFail, replacement: nil))
        #expect(noNoun.problems == ["مدد i ismFail"])
        #expect(noNoun.nouns == 262)
    }

    /// مَدَّا with its shadda and fatḥa swapped is the same word to `String ==`,
    /// and a different word here.
    @Test func theSameWordWithItsMarksInAnotherOrderIsReported() throws {
        let original = try #require(corpus.roots["مدد"]?[.i]?.charts[.madiMalum]?[.p3md])
        var scalars = Array(original.unicodeScalars)
        let mark = { (scalar: Unicode.Scalar) in scalar.properties.generalCategory == .nonspacingMark }
        let first = try #require(scalars.indices.dropLast().first { mark(scalars[$0]) && mark(scalars[$0 + 1]) })
        scalars.swapAt(first, first + 1)
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars)
        let reordered = String(view)
        #expect(reordered == original)

        let spec = ConjugationSpec(root: madd, form: .i, shape: .madiMalum)
        let comparison = try compareMudaaf(OneWordReplaced(
            standIn: CorpusConjugator(corpus: corpus), spec: spec, slot: .p3md, replacement: reordered))
        #expect(comparison.problems == ["مدد i madi malum nil p3md"])
    }

    /// A root-form the corpus doesn't hold stops the comparison, rather than
    /// being skipped.
    @Test func aRootFormMissingFromTheCorpusFailsTheTest() throws {
        let service = try ConjugationService.load()
        let empty = GoldenCorpus(rootsHash: corpus.rootsHash, roots: [:], wazn: [:])
        var comparison = CorpusComparison()
        withKnownIssue("an empty corpus holds no muḍāʿaf root-form") {
            try comparison.compareEveryRootForm(of: .mudaaf, service: service, lexicon: lexicon, corpus: empty)
        }
        #expect(comparison.blocks == 0)
    }
}
