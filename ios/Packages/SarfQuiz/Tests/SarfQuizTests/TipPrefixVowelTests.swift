// A maʿrūf muḍāriʿ answered majhūl: the prefix's fatḥa in Forms I and V–X, the vowel before the last in II–IV.
//
// Expected tips are web-prototype/js/tips/tips.js's on the same cards (smoke.mjs).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The past and present of Forms I, IV and X, both voices, rafʿ. Used by: the tests below.
private let formsIIVAndX = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iv, .x],
    verbTypes: [.salim], length: .fixed(10))

@Suite("The prefix vowel's tip, by form")
struct TipPrefixVowelTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// يُكْتِبُ (Form IV) answered majhūl gets the Forms II–IV tip, in the owner's
    /// words, and not the fatḥa-prefix one.
    @Test func aFormIVPresentAnsweredMajhulGetsTheFormsIIToIVTip() throws {
        let yuktibu = try card(.iv)
        #expect(yuktibu.prompt == .word(text: "يُكْتِبُ", gloss: try gloss(.iv)))
        #expect(try voiceTips(yuktibu) == ["forms-ii-to-iv-damma-in-both-voices"])
        let tip = try #require(Tip.all.first { $0.id == "forms-ii-to-iv-damma-in-both-voices" })
        #expect(tip.category == .voice)
        #expect(tip.english == "In Forms II–IV both voices take a ḍamma on the prefix; the vowel before the last "
            + "letter tells them apart: a kasra in the maʿlūm, a fatḥa in the majhūl.")
        #expect(tip.arabicExample == "يُكْتِبُ · يُكْتَبُ")
    }

    /// يَكْتُبُ (Form I) and يَسْتَكْتِبُ (Form X) answered majhūl still get the
    /// fatḥa-prefix tip.
    @Test func formsIAndXStillGetTheFathaPrefixTip() throws {
        let yaktubu = try card(.i)
        let yastaktibu = try card(.x)
        #expect(yaktubu.prompt == .word(text: "يَكْتُبُ", gloss: try gloss(.i)))
        #expect(yastaktibu.prompt == .word(text: "يَسْتَكْتِبُ", gloss: try gloss(.x)))
        #expect(try voiceTips(yaktubu) == ["malum-prefix-is-fatha"])
        #expect(try voiceTips(yastaktibu) == ["malum-prefix-is-fatha"])
    }

    // MARK: Building the cards

    /// كتب's gloss in this form. Used by: the tests above.
    private func gloss(_ form: VerbForm) throws -> String {
        try #require(lexicon.root(forKey: "كتب")?.forms[form]?.gloss)
    }

    /// The card the maker builds for كتب's present maʿrūf marfūʿ هُوَ in this form,
    /// asking the pool's live rows, from a seeded source.
    ///
    /// Used by: the tests above.
    private func card(_ form: VerbForm) throws -> Question {
        let pool = WordPool(plan: formsIIVAndX, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: "كتب"))
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .raf))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: .p3ms), "كتب \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: .p3ms, word: word), in: pool, using: &random)
    }

    /// Every tip the Voice row gets, picked majhūl and the other rows right.
    ///
    /// Used by: the tests above.
    private func voiceTips(_ card: Question) throws -> [String] {
        guard case .parse(let rows) = card.response else {
            Issue.record("a parse card's response is its rows")
            return []
        }
        var picks = rightPicks(for: rows)
        picks[.voice] = [.voice(.majhul)]
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice })
        return Tip.fitting(confusion, in: card).map(\.id)
    }
}
