// The Voice and Iʿrāb rows of a word spelt alike in two tenses: they name every reading's value, as the doer row does.
//
// Expected values are from web-prototype/js/quiz/parse-axes.js, run on the same words (smoke.mjs).

import SarfCore
import Testing
@testable import SarfQuiz

/// Form IV's past and present, both voices, rafʿ and naṣb: أُكْتِبَ is past
/// majhūl هُوَ and present maʿrūf manṣūb أَنَا. Used by: the tests below.
private let formIVWithNasb = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb], forms: [.iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The same with rafʿ alone, where أُكْتِبَ is past alone. Used by: the tests below.
private let formIVRafOnly = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// Doubled verbs in Form IV, every mood: أُحِبَّ is past majhūl and present
/// maʿrūf manṣūb and majzūm. Used by: the tests below.
private let doubledFormIV = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
    forms: [.iv], verbTypes: [.mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// Doubled verbs' past and command, both voices: مُدَّ is past majhūl هُوَ and
/// the command أَنْتَ. Used by: the tests below.
private let doubledPastAndCommand = QuizPlan(
    quizType: .identify, tenses: [.madi, .amr], voices: [.malum, .majhul], moods: [.raf], forms: [.i],
    verbTypes: [.mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

@Suite("Parse rows for a word spelt alike in two tenses")
struct ParseAxisRuleTwoTenseRowTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the walk makes for this plan. Used by: the tests below.
    private func pool(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// This axis's row for the word, from a seeded source. Used by: the tests below.
    private func row(_ axis: ParseAxis, for drawn: DrawnWord, in pool: WordPool) throws -> AxisRow {
        let rule = try #require(ParseAxisRule.all.first { $0.axis == axis })
        var random = SeededRandomSource(seed: 0)
        return rule.row(for: drawn, in: pool, using: &random)
    }

    /// أُكْتِبَ drawn as the past and as the present. Used by: the tests below.
    private func ukItibaBothWays() throws -> [DrawnWord] {
        let past = try drawn("كتب", .iv, .madi, .majhul, nil, .p3ms)
        let present = try drawn("كتب", .iv, .mudari, .malum, .nasb, .p1s)
        #expect(past.word == "أُكْتِبَ" && present.word == past.word)
        return [past, present]
    }

    /// أُكْتِبَ's Voice row wants majhūl and maʿrūf, whichever tense it was
    /// drawn as, and stays select-all.
    @Test func theVoiceRowNamesEveryReadingsVoice() throws {
        let formIV = pool(formIVWithNasb)
        for ukItiba in try ukItibaBothWays() {
            let voice = try row(.voice, for: ukItiba, in: formIV)
            #expect(voice.selectionRule == .many)
            #expect(voice.options.map(\.key) == [.voice(.malum), .voice(.majhul)])
            #expect(voice.correctKeys == [.voice(.malum), .voice(.majhul)], "drawn as \(ukItiba.conjugationSpec.tense)")
        }
    }

    /// أُكْتِبَ's Iʿrāb row wants manṣūb and mabnī, whichever tense it was drawn
    /// as, and stays select-all.
    @Test func theIrabRowNamesEveryReadingsState() throws {
        let formIV = pool(formIVWithNasb)
        for ukItiba in try ukItibaBothWays() {
            let mood = try row(.mood, for: ukItiba, in: formIV)
            #expect(mood.selectionRule == .many)
            #expect(mood.options.map(\.key) == [.irabState(.raf), .irabState(.nasb), .irabState(.mabni)])
            #expect(mood.correctKeys == [.irabState(.nasb), .irabState(.mabni)],
                    "drawn as \(ukItiba.conjugationSpec.tense)")
        }
    }

    /// The four rows agree on أُكْتِبَ's two readings: past or present, manṣūb
    /// and mabnī, both voices, أَنَا and هُوَ.
    @Test func theFourRowsNameTheSameReadings() throws {
        let formIV = pool(formIVWithNasb)
        for ukItiba in try ukItibaBothWays() {
            #expect(try row(.tense, for: ukItiba, in: formIV).correctKeys == [.tense(.madi), .tense(.mudari)])
            #expect(try row(.mood, for: ukItiba, in: formIV).correctKeys == [.irabState(.nasb), .irabState(.mabni)])
            #expect(try row(.voice, for: ukItiba, in: formIV).correctKeys == [.voice(.malum), .voice(.majhul)])
            #expect(Set(try row(.doer, for: ukItiba, in: formIV).correctKeys)
                == [.pronounSlot(.p3ms), .pronounSlot(.p1s)])
        }
    }

    /// Only a reading the card offers counts: in a quiz without naṣb, أُكْتِبَ is
    /// majhūl and mabnī alone.
    @Test func onlyAReadingTheCardOffersCounts() throws {
        let rafOnly = pool(formIVRafOnly)
        let ukItiba = try drawn("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(try row(.voice, for: ukItiba, in: rafOnly).correctKeys == [.voice(.majhul)])
        #expect(try row(.mood, for: ukItiba, in: rafOnly).correctKeys == [.irabState(.mabni)])
    }

    /// أُحِبَّ is past majhūl هُوَ and present maʿrūf أَنَا in naṣb and jazm alike,
    /// so its Iʿrāb row wants three states.
    @Test func everyStateOfAnotherTenseIsNamed() throws {
        let uhibba = try drawn("حبب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(uhibba.word == "أُحِبَّ")
        let mood = try row(.mood, for: uhibba, in: pool(doubledFormIV))
        #expect(mood.correctKeys == [.irabState(.nasb), .irabState(.jazm), .irabState(.mabni)])
    }

    /// مُدَّ is past majhūl هُوَ and the command أَنْتَ, so its Voice row wants
    /// both, whichever it was drawn as. Both readings are mabnī, so its Iʿrāb
    /// row wants mabnī alone.
    @Test func aCommandReadingNamesItsVoice() throws {
        let doubled = pool(doubledPastAndCommand)
        let past = try drawn("مدد", .i, .madi, .majhul, nil, .p3ms)
        let command = try drawn("مدد", .i, .amr, .malum, nil, .p2ms)
        #expect(past.word == "مُدَّ" && command.word == past.word)
        for mudda in [past, command] {
            #expect(try row(.voice, for: mudda, in: doubled).correctKeys == [.voice(.malum), .voice(.majhul)],
                    "drawn as \(mudda.conjugationSpec.tense)")
            #expect(try row(.mood, for: mudda, in: doubled).correctKeys == [.irabState(.mabni)])
        }
    }

    /// A word of one tense keeps its own: كُتِبَ (Form I) is majhūl and mabnī alone.
    @Test func aWordOfOneTenseKeepsItsOwn() throws {
        let kutiba = try drawn("كتب", .i, .madi, .majhul, nil, .p3ms)
        let everyChart = pool(QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
            moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
        #expect(try row(.voice, for: kutiba, in: everyChart).correctKeys == [.voice(.majhul)])
        #expect(try row(.mood, for: kutiba, in: everyChart).correctKeys == [.irabState(.mabni)])
    }
}
