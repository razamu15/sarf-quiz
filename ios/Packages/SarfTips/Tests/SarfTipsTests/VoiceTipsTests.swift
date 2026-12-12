// The Voice row's tips on the settled words: each missed either way round, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Voice tips")
struct VoiceTipsTests {
    private let cards: TipCards

    init() throws {
        cards = try TipCards()
    }

    /// أُكْتِبَ is past majhūl and present maʿrūf manṣūb, so its Voice row takes
    /// both; picking one gets the two-tense tip.
    @Test func ukhtibaGetsTheTwoTenseTip() throws {
        let card = try cards.card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(cards.word(of: card) == "أُكْتِبَ")
        #expect(try voiceTip(card, picked: .majhul) == .named("voice-two-tenses"))
    }

    /// بِعْتُ is both voices of the past; picking one gets the written-the-same tip.
    @Test func bituGetsTheWrittenTheSameTip() throws {
        let card = try cards.card("بيع", .i, .madi, .malum, nil, .p1s)
        #expect(cards.word(of: card) == "بِعْتُ")
        #expect(try voiceTip(card, picked: .malum) == .named("voice-written-the-same"))
    }

    /// قِيلَ · قَالَ, mixed up either way, get the hollow tip.
    @Test func qilaGetsTheHollowTip() throws {
        let qila = try cards.card("قول", .i, .madi, .majhul, nil, .p3ms)
        let qala = try cards.card("قول", .i, .madi, .malum, nil, .p3ms)
        #expect(cards.word(of: qila) == "قِيلَ")
        #expect(try voiceTip(qila, picked: .malum) == .named("voice-hollow-first-vowel"))
        #expect(try voiceTip(qala, picked: .majhul) == .named("voice-hollow-first-vowel"))
    }

    /// قُلْتُ · قِلْتُ get no tip: the maʿrūf opens on a ḍamma here.
    @Test func qultuGetsNoTip() throws {
        let qultu = try cards.card("قول", .i, .madi, .malum, nil, .p1s)
        #expect(cards.word(of: qultu) == "قُلْتُ")
        #expect(try voiceTip(qultu, picked: .majhul) == nil)
        #expect(try voiceTip(try cards.card("قول", .i, .madi, .majhul, nil, .p1s), picked: .malum) == nil)
    }

    /// مُدَّ · مَدَّ, mixed up either way, get the doubled tip; مُدِدْتُ keeps the
    /// past's ḍamma-then-kasra tip.
    @Test func muddaGetsTheDoubledTip() throws {
        let mudda = try cards.card("مدد", .i, .madi, .majhul, nil, .p3ms)
        #expect(cards.word(of: mudda) == "مُدَّ")
        #expect(try voiceTip(mudda, picked: .malum) == .named("voice-doubled-damma"))
        #expect(try voiceTip(try cards.card("مدد", .i, .madi, .malum, nil, .p3ms), picked: .majhul) == .named("voice-doubled-damma"))
        let mudidtu = try cards.card("مدد", .i, .madi, .majhul, nil, .p1s)
        #expect(cards.word(of: mudidtu) == "مُدِدْتُ")
        #expect(try voiceTip(mudidtu, picked: .malum) == .named("voice-damma-then-kasra"))
    }

    /// اُشْتُقَّ · اِشْتَقَّ get no tip: the kasra is lost in the shadda, and Form
    /// VIII opens on a kasra.
    @Test func ushtuqqaGetsNoTip() throws {
        let ushtuqqa = try cards.card("شقق", .viii, .madi, .majhul, nil, .p3ms)
        #expect(cards.word(of: ushtuqqa) == "اُشْتُقَّ")
        #expect(try voiceTip(ushtuqqa, picked: .malum) == nil)
        #expect(try voiceTip(try cards.card("شقق", .viii, .madi, .malum, nil, .p3ms), picked: .majhul) == nil)
    }

    /// دُعُوا · دَعَوْا get no tip: there is no kasra before the last letter.
    @Test func duuGetsNoTip() throws {
        let duu = try cards.card("دعو", .i, .madi, .majhul, nil, .p3mp)
        #expect(cards.word(of: duu) == "دُعُوا")
        #expect(try voiceTip(duu, picked: .malum) == nil)
        #expect(try voiceTip(try cards.card("دعو", .i, .madi, .malum, nil, .p3mp), picked: .majhul) == nil)
    }

    /// يُكْتِبُ · يُكْتَبُ, Form IV's present, get the before-the-last-letter tip.
    @Test func aFormIVPresentGetsTheBeforeTheLastLetterTip() throws {
        let yuktibu = try cards.card("كتب", .iv, .mudari, .malum, .raf, .p3ms)
        let yuktabu = try cards.card("كتب", .iv, .mudari, .majhul, .raf, .p3ms)
        #expect(cards.word(of: yuktibu) == "يُكْتِبُ")
        #expect(cards.word(of: yuktabu) == "يُكْتَبُ")
        #expect(try voiceTip(yuktibu, picked: .majhul) == .named("voice-before-the-last-letter"))
        #expect(try voiceTip(yuktabu, picked: .malum) == .named("voice-before-the-last-letter"))
    }

    /// يَكْتُبُ, Form I's present, gets the prefix tip.
    @Test func aFormIPresentGetsThePrefixTip() throws {
        let yaktubu = try cards.card("كتب", .i, .mudari, .malum, .raf, .p3ms)
        #expect(cards.word(of: yaktubu) == "يَكْتُبُ")
        #expect(try voiceTip(yaktubu, picked: .majhul) == .named("voice-prefix-damma"))
        #expect(try voiceTip(try cards.card("كتب", .i, .mudari, .majhul, .raf, .p3ms), picked: .malum) == .named("voice-prefix-damma"))
    }

    // MARK: By verb type

    /// Each word gets its verb type's own tip, whichever voice was the right one.
    @Test(arguments: [
        ("دعو", VerbForm.i, PronounSlot.p3ms, "دُعِيَ", "voice-naqis-damma-then-kasra"),
        ("قضي", .iii, .p3ms, "قُوضِيَ", "voice-naqis-alif-turns-into-waw"),
        ("وعد", .iii, .p3ms, "وُوعِدَ", "voice-alif-turns-into-waw"),
        ("يقن", .iv, .p3fs, "أُوقِنَتْ", "voice-mithal-ya-damma-then-kasra"),
        ("خوف", .iv, .p3fs, "أُخِيفَتْ", "voice-ajwaf-damma-then-kasra"),
        ("حبب", .iv, .p3fs, "أُحِبَّتْ", "voice-mudaaf-damma-then-kasra"),
        ("حبب", .iv, .p1s, "أُحْبِبْتُ", "voice-damma-then-kasra"),
    ])
    func aPastMajhulGetsItsVerbTypesTip(key: String, form: VerbForm, slot: PronounSlot, word: String, tip: String) throws {
        let majhul = try cards.card(key, form, .madi, .majhul, nil, slot)
        #expect(cards.word(of: majhul) == word)
        #expect(try voiceTip(majhul, picked: .malum) == .named(tip))
        #expect(try voiceTip(try cards.card(key, form, .madi, .malum, nil, slot), picked: .majhul) == .named(tip))
    }

    @Test(arguments: [
        ("وعد", VerbForm.i, PronounSlot.p3ms, "يُوعَدُ", "voice-prefix-damma-mithal-waw"),
        ("يمن", .i, .p3ms, "يُومَنُ", "voice-prefix-damma-mithal-ya"),
        ("قول", .i, .p3ms, "يُقَالُ", "voice-prefix-damma-ajwaf"),
        ("دعو", .i, .p3ms, "يُدْعَى", "voice-prefix-damma-naqis"),
        ("قضي", .iii, .p3ms, "يُقَاضَى", "voice-before-the-last-letter-naqis"),
        ("خوف", .iv, .p3ms, "يُخَافُ", "voice-before-the-last-letter-iv-ajwaf"),
        ("حبب", .iv, .p3ms, "يُحَبُّ", "voice-before-the-last-letter-iv-mudaaf"),
        ("حبب", .iv, .p3fp, "يُحْبَبْنَ", "voice-before-the-last-letter"),
    ])
    func aPresentMajhulGetsItsVerbTypesTip(key: String, form: VerbForm, slot: PronounSlot, word: String, tip: String) throws {
        let majhul = try cards.card(key, form, .mudari, .majhul, .raf, slot)
        #expect(cards.word(of: majhul) == word)
        #expect(try voiceTip(majhul, picked: .malum) == .named(tip))
        #expect(try voiceTip(try cards.card(key, form, .mudari, .malum, .raf, slot), picked: .majhul) == .named(tip))
    }

    /// The Voice row's tip, picked as given and every other row right, through
    /// both public calls, which must agree.
    private func voiceTip(_ card: Question, picked voice: Voice) throws -> Tip? {
        let answer = try cards.answer(card, picking: [.voice: [.voice(voice)]])
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice }, "the Voice row was missed")
        let tip = Tip.answering(confusion, in: card)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []))
        return tip
    }
}
