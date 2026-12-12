// The Write the word row's tips on real questions: a word typed wrong at the end, in its vowels and in its letters, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("ProduceTips on real questions")
struct ProduceTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    // MARK: A miss at the end

    /// يَكْتُبَ for يَكْتُبُ gets the marfūʿ's ḍamma.
    @Test func aMarfuEndingVowel() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يَكْتُبَ") == .named("produce-raf-damma"))
    }

    /// يَكْتُبْ for يَكْتُبُونَ leaves letters off the end, and gets the nūn the marfūʿ keeps.
    @Test func aMarfuEndingLeftShort() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3mp, typed: "يَكْتُبْ") == .named("produce-nun-kept"))
    }

    /// يَرْمِي for لَمْ يَرْمِ runs past the end, and gets the defective verb's majzūm.
    @Test func aMajzumEndingRunOn() throws {
        #expect(try tip("رمي", .i, .mudari, .malum, .jazm, .p3ms, typed: "يَرْمِي") == .named("produce-jazm-naqis-drops"))
    }

    /// كَتَبْتُمْ for كَتَبْتُمَا gets the doer row's tip for أَنْتُمَا, which names its ending.
    @Test func aMadiDualEndingGetsTheDoerTip() throws {
        #expect(try tip("كتب", .i, .madi, .malum, nil, .p2md, typed: "كَتَبْتُمْ") == .named("doer-madi-antuma"))
    }

    // MARK: Other vowels before the end

    /// يُكْتِبُ for يَكْتُبُ gets Form I's muḍāriʿ vowels.
    @Test func formIMudariVowels() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يُكْتِبُ") == .named("produce-mudari-form-i-vowels"))
    }

    /// اِكْتُبْ for اُكْتُبْ gets the amr's opening alif.
    @Test func formIAmrVowels() throws {
        #expect(try tip("كتب", .i, .amr, .malum, nil, .p2ms, typed: "اِكْتُبْ") == .named("produce-amr-form-i-vowels"))
    }

    // MARK: Other letters

    /// يَكْتُبُ for يُكَاتِبُ gets the alif Form III adds.
    @Test func formIIILetters() throws {
        #expect(try tip("كتب", .iii, .mudari, .malum, .raf, .p3ms, typed: "يَكْتُبُ") == .named("produce-form-iii-letters"))
    }

    /// يَكْبُتُ for يَكْتُبُ gets no tip: Form I adds no letters to name.
    @Test func formILettersGetNoTip() throws {
        #expect(try tip("كتب", .i, .mudari, .malum, .raf, .p3ms, typed: "يَكْبُتُ") == nil)
    }

    // MARK: By verb type

    /// دَعَوْ typed for دَعَوْا and دَعَا for دَعَتْ get the nāqiṣ endings' tips.
    @Test func naqisMadiEndings() throws {
        #expect(try tip("دعو", .i, .madi, .malum, nil, .p3mp, typed: "دَعَوْ") == .named("produce-madi-hum-naqis"))
        #expect(try tip("دعو", .i, .madi, .malum, nil, .p3fs, typed: "دَعَا") == .named("produce-madi-hiya-naqis"))
    }

    /// A muḍāʿaf Form IV with other vowels gets the kasra that moves back.
    @Test func mudaafFormIVVowels() throws {
        #expect(try tip("حبب", .iv, .mudari, .malum, .raf, .p3ms, typed: "يَحُبُّ") == .named("produce-mudari-mudaaf-kasra"))
        #expect(try tip("حبب", .iv, .madi, .majhul, nil, .p3ms, typed: "أَحَبَّ") == .named("produce-madi-majhul-mudaaf"))
    }

    /// Form I's letters typed for another form get what that form does in this verb type.
    @Test func addedLettersByVerbType() throws {
        #expect(try tip("خوف", .ii, .madi, .malum, nil, .p3ms, typed: "خَافَ") == .named("produce-form-ii-letters-ajwaf"))
        #expect(try tip("خوف", .iv, .madi, .malum, nil, .p3ms, typed: "خَافَ") == .named("produce-form-iv-letters-ajwaf"))
        #expect(try tip("يقن", .iv, .mudari, .malum, .raf, .p3ms, typed: "يَيْقَنُ") == .named("produce-form-iv-letters-mithal-ya"))
    }

    /// The tip for this word typed as given.
    private func tip(_ rootKey: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                     _ slot: PronounSlot, typed: String) throws -> Tip? {
        let drawn = try questions.drawn(rootKey, form, tense, voice, mood, slot)
        let pool = questions.everyChart(of: .produce, verbTypes: [drawn.conjugationSpec.root.verbType], forms: [form])
        return try TipQuestions.tip(answering: produceQuestion(about: drawn, in: pool), with: .typed(text: typed))
    }
}
