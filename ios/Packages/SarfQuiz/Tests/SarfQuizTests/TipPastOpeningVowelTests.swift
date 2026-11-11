// A māḍī's voice missed: its first vowel, a fatḥa in Forms I–VI and a kasra in VII–X.
//
// Expected tips are web-prototype/js/tips/tips.js's on the same cards (smoke.mjs).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The past and present of Forms I and VIII, both voices, rafʿ. Used by: the tests below.
private let formsIAndVIII = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .viii],
    verbTypes: [.salim], length: .fixed(10))

@Suite("The past's first vowel's tip, by form")
struct TipPastOpeningVowelTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// اِنْتَظَرَ (Form VIII) answered majhūl gets the Forms VII–X tip, in the
    /// owner's words, and not the fatḥa one. كتب has no Form VIII passive here, so
    /// the word is نظر's.
    @Test func aFormVIIIPastAnsweredMajhulGetsTheFormsVIIToXTip() throws {
        let intazara = try card("نظر", .viii, .malum)
        #expect(intazara.prompt == .word(text: "اِنْتَظَرَ", gloss: try gloss("نظر", .viii)))
        #expect(try voiceTips(intazara, picked: .majhul) == ["forms-vii-to-x-past-opens-on-a-kasra"])
        let tip = try #require(Tip.all.first { $0.id == "forms-vii-to-x-past-opens-on-a-kasra" })
        #expect(tip.category == .voice)
        #expect(tip.english
            == "In Forms VII–X the first vowel decides: a maʿlūm māḍī opens on a kasra, its majhūl on a ḍamma.")
        #expect(tip.arabicExample == "اِكْتَتَبَ · اُكْتُتِبَ")
    }

    /// كَتَبَ (Form I) answered majhūl still gets the fatḥa tip.
    @Test func formIStillGetsTheFathaTip() throws {
        let kataba = try card("كتب", .i, .malum)
        #expect(kataba.prompt == .word(text: "كَتَبَ", gloss: try gloss("كتب", .i)))
        #expect(try voiceTips(kataba, picked: .majhul) == ["malum-madi-opens-on-a-fatha"])
    }

    /// اُنْتُظِرَ answered maʿrūf gets the majhūl māḍī's tip, which is true in Form
    /// VIII: a ḍamma first and a kasra before the last.
    @Test func aFormVIIIPassiveAnsweredMalumGetsTheMajhulPastsTip() throws {
        let untuzira = try card("نظر", .viii, .majhul)
        #expect(untuzira.prompt == .word(text: "اُنْتُظِرَ", gloss: try gloss("نظر", .viii)))
        #expect(try voiceTips(untuzira, picked: .malum) == ["majhul-madi-first-and-last"])
    }

    // MARK: Building the cards

    /// The root's gloss in this form. Used by: the tests above.
    private func gloss(_ key: String, _ form: VerbForm) throws -> String {
        try #require(lexicon.root(forKey: key)?.forms[form]?.gloss)
    }

    /// The card the maker builds for the root's past هُوَ in this form and voice,
    /// asking the pool's live rows, from a seeded source.
    ///
    /// Used by: the tests above.
    private func card(_ key: String, _ form: VerbForm, _ voice: Voice) throws -> Question {
        let pool = WordPool(plan: formsIAndVIII, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: .madi, voice: voice, mood: nil))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: .p3ms), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: .p3ms, word: word), in: pool, using: &random)
    }

    /// Every tip the Voice row gets, picked as given and the other rows right.
    ///
    /// Used by: the tests above.
    private func voiceTips(_ card: Question, picked voice: Voice) throws -> [String] {
        guard case .parse(let rows) = card.response else {
            Issue.record("a parse card's response is its rows")
            return []
        }
        var picks = rightPicks(for: rows)
        picks[.voice] = [.voice(voice)]
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice })
        return Tip.fitting(confusion, in: card).map(\.id)
    }
}
