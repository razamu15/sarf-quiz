// The one word a wrong card's picks make together, on real cards through the real conjugation service, and when there is none.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The word every pick on a card makes together")
struct AnswerWholeAnswerWordsTests {
    private static let shared = Result {
        let lexicon = try LexiconService.load(.importedLexicon)
        let pool = WordPool(
            plan: QuizPlan(
                quizType: .identify, tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases),
                forms: Set(VerbForm.allCases.filter { $0 != .ix }), verbTypes: [.salim],
                derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
            lexicon: lexicon, conjugation: try ConjugationService.load(for: .importedLexicon))
        return (pool: pool, lexicon: lexicon)
    }

    private let pool: WordPool
    private let lexicon: LexiconService

    init() throws { (pool, lexicon) = try Self.shared.get() }

    /// كتب I, يَكْتُبُ: he, present maʿrūf marfūʿ.
    private func yaktubu(_ picked: [ParseAxis: Set<OptionKey>],
                         asking rules: [ParseAxisRule] = ParseAxisRule.all) throws -> WrongPickWords? {
        try whole("كتب", .i, .mudari, .malum, .raf, .p3ms, picked, asking: rules)
    }

    @Test func everyWrongPickIsInTheOneWord() throws {
        let words = try #require(try yaktubu([.form: [.form(.ii)], .voice: [.voice(.majhul)]]))
        #expect(try pair(words) == "يُكَتَّبُ")
        #expect(words.cardWord == "يَكْتُبُ")
        #expect(words.cardWordAfter == nil)
    }

    @Test func aWrongIʿrābBringsItsParticle() throws {
        let words = try #require(try yaktubu([.voice: [.voice(.majhul)], .mood: [.irabState(.nasb)]]))
        guard case .word(let pair, after: let particle) = words.pickedWord else { Issue.record("no word"); return }
        #expect(pair.pickedWord == "يُكْتَبَ")
        #expect(particle == .lan)
    }

    @Test func theRightWordKeepsItsParticleOnlyWhenIʿrābWasMissed() throws {
        let missed = try #require(try whole("كتب", .i, .mudari, .malum, .nasb, .p3ms,
                                            [.voice: [.voice(.majhul)], .mood: [.irabState(.raf)]]))
        #expect(missed.cardWordAfter == .lan)
        let right = try #require(try whole("كتب", .i, .mudari, .malum, .nasb, .p3ms,
                                           [.voice: [.voice(.majhul)], .form: [.form(.ii)]]))
        #expect(right.cardWordAfter == nil)
        #expect(try pair(right) == "يُكَتَّبَ")
    }

    // MARK: A changed tense

    @Test func aPastPickedWithTheRightIʿrābIsThePast() throws {
        #expect(try pair(yaktubu([.tense: [.tense(.madi)], .voice: [.voice(.majhul)]])) == "كُتِبَ")
    }

    @Test func aPastGoesWithMabnīAndWithNoOtherIʿrāb() throws {
        #expect(try pair(yaktubu([.tense: [.tense(.madi)], .mood: [.irabState(.mabni)]])) == "كَتَبَ")
        #expect(try yaktubu([.tense: [.tense(.madi)], .mood: [.irabState(.nasb)]]) == nil)
    }

    @Test func aPresentPickedForAPastTakesTheIʿrābPicked() throws {
        let words = try #require(try whole("كتب", .i, .madi, .malum, nil, .p3ms,
                                           [.tense: [.tense(.mudari)], .mood: [.irabState(.jazm)]]))
        #expect(try pair(words) == "يَكْتُبْ")
        #expect(try pair(whole("كتب", .i, .madi, .malum, nil, .p3ms,
                               [.tense: [.tense(.mudari)], .voice: [.voice(.majhul)]])) == "يُكْتَبُ")
    }

    @Test func aCommandIsOnlyMaʿrūfAndOnlyForYou() throws {
        #expect(try yaktubu([.tense: [.tense(.amr)], .form: [.form(.ii)]]) == nil)
        let taktubu: [ParseAxis: Set<OptionKey>] = [.tense: [.tense(.amr)], .voice: [.voice(.majhul)]]
        #expect(try whole("كتب", .i, .mudari, .malum, .raf, .p2ms, taktubu) == nil)
    }

    // MARK: Picks with no one word

    @Test func mabnīAndAMuʿrabPresentMakeNoWord() throws {
        #expect(try yaktubu([.mood: [.irabState(.mabni)], .voice: [.voice(.majhul)]]) == nil)
    }

    @Test func aRightAnswerHasNone() throws {
        #expect(try yaktubu([:]) == nil)
    }

    /// تَكْتُبُ is she and you (m): one of the two left out changes no letter.
    @Test func aRightChipLeftOutAloneHasNone() throws {
        #expect(try whole("كتب", .i, .mudari, .malum, .raf, .p3fs, [.doer: [.pronounSlot(.p3fs)]]) == nil)
    }

    @Test func twoWrongPicksInARowHaveNone() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        let doer = try #require(parseRows(of: card)?.first { $0.axis == .doer })
        let wrong = doer.options.filter { !$0.isCorrect }.map(\.key).prefix(2)
        #expect(try yaktubu([.doer: Set(wrong), .voice: [.voice(.majhul)]]) == nil)
    }

    // MARK: The doer

    /// you (m) alone picked for تَكْتُبُ, with past: the word is your كَتَبْتَ, not her كَتَبَتْ.
    @Test func aRightPronounPickedAloneIsTheOneTheWordIsReadBy() throws {
        let words = try whole("كتب", .i, .mudari, .malum, .raf, .p3fs,
                              [.doer: [.pronounSlot(.p2ms)], .tense: [.tense(.madi)]])
        #expect(try pair(words) == "كَتَبْتَ")
    }

    @Test func genderPersonAndNumberMakeOnePronoun() throws {
        let split = ParseAxisRule.allSplittingTheDoer
        #expect(try pair(yaktubu([.person: [.grammaticalPerson(.second)], .number: [.grammaticalNumber(.plural)]],
                                 asking: split)) == "تَكْتُبُونَ")
        // 1st person dual is no pronoun.
        #expect(try yaktubu([.person: [.grammaticalPerson(.first)], .number: [.grammaticalNumber(.dual)]],
                            asking: split) == nil)
    }

    // MARK: A form the verb isn't listed in

    @Test func anUnlistedFormIsMarkedAsMadeUp() throws {
        let words = try #require(try whole("دلو", .ii, .mudari, .majhul, .raf, .p3ms,
                                           [.form: [.form(.iii)], .voice: [.voice(.malum)]]))
        guard case .asIfInUnlistedForm(let pair, let form) = words.pickedWord else {
            Issue.record("not a made-up word: \(words.pickedWord)")
            return
        }
        #expect(form == .iii)
        #expect(pair.pickedWord == "يُدَالِي")
    }

    // MARK: - Cards

    private func pair(_ words: WrongPickWords?) throws -> String {
        guard case .word(let pair, after: _) = try #require(words).pickedWord else {
            Issue.record("not a word of the verb")
            throw CancellationError()
        }
        return pair.pickedWord
    }

    private func whole(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot, _ picked: [ParseAxis: Set<OptionKey>],
                       asking rules: [ParseAxisRule] = ParseAxisRule.all) throws -> WrongPickWords? {
        let card = try card(key, form, tense, voice, mood, slot, asking: rules)
        let rows = try #require(parseRows(of: card))
        let answer = grade(card, .parse(picked: rightPicks(for: rows).merging(picked) { _, new in new }),
                           answeredAt: Date(timeIntervalSince1970: 0))
        return answer.wholeAnswerWords(root: try #require(lexicon.root(forKey: key)), conjugation: pool.conjugation)
    }

    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot, asking rules: [ParseAxisRule]) throws -> Question {
        let root = try #require(lexicon.root(forKey: key))
        let spec = ConjugationSpec(root: root, form: form, shape: try #require(ChartShape(tense: tense, voice: voice, mood: mood)))
        let word = try #require(pool.conjugation.conjugate(spec, slot: slot))
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: rules, about: DrawnWord(conjugationSpec: spec, slot: slot, word: word),
                             in: pool, using: &random)
    }
}
