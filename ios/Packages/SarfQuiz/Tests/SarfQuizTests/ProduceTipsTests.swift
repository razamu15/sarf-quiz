// The Write the word row's tips on real questions: a word typed wrong at the end, in its vowels and in its letters, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("ProduceTips on real questions")
struct ProduceTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    // MARK: A miss at the end

    /// يَكْتُبَ for يَكْتُبُ gets the marfūʿ's ḍamma.
    @Test func aMarfuEndingVowel() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يَكْتُبَ") == .produceRafDamma)
    }

    /// يَكْتُبْ for يَكْتُبُونَ leaves letters off the end, and gets the nūn the marfūʿ keeps.
    @Test func aMarfuEndingLeftShort() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3mp, typed: "يَكْتُبْ") == .produceNunKept)
    }

    /// يَرْمِي for لَمْ يَرْمِ runs past the end, and gets the defective verb's majzūm.
    @Test func aMajzumEndingRunOn() throws {
        #expect(try tip("رمي", .i, .mudari, .malum, .jazm, .p3ms, typed: "يَرْمِي") == .produceJazmNaqisDrops)
    }

    /// كَتَبْتُمْ for كَتَبْتُمَا gets the doer row's tip for أَنْتُمَا, which names its ending.
    @Test func aMadiDualEndingGetsTheDoerTip() throws {
        #expect(try tip("كتب", .i, .madi, .malum, nil, .p2md, typed: "كَتَبْتُمْ") == .doerMadiAntuma)
    }

    // MARK: Other vowels before the end

    /// يُكْتِبُ for يَكْتُبُ gets Form I's muḍāriʿ vowels.
    @Test func formIMudariVowels() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يُكْتِبُ") == .produceMudariFormIVowels)
    }

    /// اِكْتُبْ for اُكْتُبْ gets the amr's opening alif.
    @Test func formIAmrVowels() throws {
        #expect(try tip("كتب", .i, .amr, .malum, nil, .p2ms, typed: "اِكْتُبْ") == .produceAmrFormIVowels)
    }

    // MARK: Other letters

    /// يَكْتُبُ for يُكَاتِبُ gets the alif Form III adds.
    @Test func formIIILetters() throws {
        #expect(try tip("كتب", .iii, .mudari, .malum, .raf, .p3ms, typed: "يَكْتُبُ") == .produceFormIIILetters)
    }

    /// يَكْبُتُ for يَكْتُبُ gets no tip: Form I adds no letters to name.
    @Test func formILettersGetNoTip() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يَكْبُتُ") == nil)
    }

    /// The tip for this word typed as given.
    private func tip(_ rootKey: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                     _ slot: PronounSlot, typed: String) throws -> Tip? {
        let drawn = try questions.drawn(rootKey, form, tense, voice, mood, slot)
        let pool = questions.everyChart(of: .produce, verbTypes: [drawn.conjugationSpec.root.verbType], forms: [form])
        return try TipQuestions.tip(answering: produceQuestion(about: drawn, in: pool), with: .typed(text: typed))
    }
}
