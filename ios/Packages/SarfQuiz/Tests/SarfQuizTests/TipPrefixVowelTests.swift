// A muḍāriʿ's voice missed: the prefix's fatḥa in Forms I and V–X, the vowel before the last in II–IV.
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
        let yuktibu = try card("كتب", .iv, .malum)
        #expect(yuktibu.prompt == .word(text: "يُكْتِبُ", gloss: try gloss("كتب", .iv)))
        #expect(try voiceTips(yuktibu, picked: .majhul) == ["forms-ii-to-iv-damma-in-both-voices"])
        let row = try #require(TriggeredTip.all.first { $0.tip.id == "forms-ii-to-iv-damma-in-both-voices" })
        #expect(row.category == .voice)
        #expect(row.tip.english == "In Forms II–IV both voices take a ḍamma on the prefix; the vowel before the last "
            + "letter tells them apart: a kasra in the maʿlūm, a fatḥa in the majhūl.")
        #expect(row.tip.arabicExample == "يُكْتِبُ · يُكْتَبُ")
    }

    /// يَكْتُبُ (Form I) and يَسْتَكْتِبُ (Form X) answered majhūl still get the
    /// fatḥa-prefix tip.
    @Test func formsIAndXStillGetTheFathaPrefixTip() throws {
        let yaktubu = try card("كتب", .i, .malum)
        let yastaktibu = try card("كتب", .x, .malum)
        #expect(yaktubu.prompt == .word(text: "يَكْتُبُ", gloss: try gloss("كتب", .i)))
        #expect(yastaktibu.prompt == .word(text: "يَسْتَكْتِبُ", gloss: try gloss("كتب", .x)))
        #expect(try voiceTips(yaktubu, picked: .majhul) == ["malum-prefix-is-fatha"])
        #expect(try voiceTips(yastaktibu, picked: .majhul) == ["malum-prefix-is-fatha"])
    }

    /// يُخْرَجُ (Form IV majhūl; خرج has no Form I passive) answered maʿrūf gets the
    /// Forms II–IV tip first, then the majhūl muḍāriʿ's.
    @Test func aFormIVPassiveAnsweredMalumGetsTheFormsIIToIVTipFirst() throws {
        let yukhraju = try card("خرج", .iv, .majhul)
        #expect(yukhraju.prompt == .word(text: "يُخْرَجُ", gloss: try gloss("خرج", .iv)))
        #expect(try voiceTips(yukhraju, picked: .malum)
            == ["forms-ii-to-iv-damma-in-both-voices", "majhul-mudari-shows-twice"])
    }

    // MARK: Building the cards

    /// The root's gloss in this form. Used by: the tests above.
    private func gloss(_ key: String, _ form: VerbForm) throws -> String {
        try #require(lexicon.root(forKey: key)?.forms[form]?.gloss)
    }

    /// The card the maker builds for the root's present marfūʿ هُوَ in this form
    /// and voice, asking the pool's live rows, from a seeded source.
    ///
    /// Used by: the tests above.
    private func card(_ key: String, _ form: VerbForm, _ voice: Voice) throws -> Question {
        let pool = WordPool(plan: formsIIVAndX, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: []) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: .mudari, voice: voice, mood: .raf))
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
