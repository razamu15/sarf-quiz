// The pronoun matrix's tips where the kind of verb changes what happens to the word, on real words.

import SarfCore
import SarfQuiz
import Testing
@testable import SarfTips

@Suite("Pronoun tips by verb type")
struct PronounTipsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// One of two words mixed up: its pronoun, and the word itself.
    struct Side: Sendable {
        let slot: PronounSlot
        let word: String
    }

    /// Two words of one verb that differ only in the pronoun, and the tip for mixing them up.
    struct MixUp: Sendable, CustomTestStringConvertible {
        let root: String
        let form: VerbForm
        let shape: (tense: Tense, voice: Voice, mood: Mood?)
        let one: Side
        let other: Side
        let tip: String

        init(_ root: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
             _ slot: PronounSlot, _ word: String, _ otherSlot: PronounSlot, _ otherWord: String, _ tip: String) {
            self.root = root
            self.form = form
            shape = (tense, voice, mood)
            one = Side(slot: slot, word: word)
            other = Side(slot: otherSlot, word: otherWord)
            self.tip = tip
        }

        var testDescription: String { "\(one.word) · \(other.word)" }
    }

    /// Ajwaf drops its weak letter and muḍāʿaf separates its shadda, where the form leaves them something to do.
    @Test(arguments: [
        MixUp("قول", .i, .madi, .malum, nil, .p3ms, "قَالَ", .p2ms, "قُلْتَ", "pronoun-madi-huwa-anta-ajwaf"),
        MixUp("قول", .i, .madi, .malum, nil, .p3ms, "قَالَ", .p3mp, "قَالُوا", "pronoun-madi-huwa-hum"),
        MixUp("مدد", .i, .madi, .malum, nil, .p3fs, "مَدَّتْ", .p1s, "مَدَدْتُ", "pronoun-madi-hiya-ana-mudaaf"),
        MixUp("مدد", .ii, .madi, .malum, nil, .p3fs, "مَدَّدَتْ", .p1s, "مَدَّدْتُ", "pronoun-madi-hiya-ana"),
        MixUp("ردد", .iii, .madi, .malum, nil, .p3ms, "رَادَّ", .p2ms, "رَادَدْتَ", "pronoun-madi-huwa-anta-mudaaf"),
        MixUp("ردد", .iii, .madi, .majhul, nil, .p3ms, "رُودِدَ", .p2ms, "رُودِدْتَ", "pronoun-madi-huwa-anta"),
        MixUp("قول", .i, .mudari, .malum, .raf, .p3mp, "يَقُولُونَ", .p3fp, "يَقُلْنَ", "pronoun-mudari-hum-hunna-ajwaf"),
        MixUp("قول", .i, .mudari, .malum, .raf, .p3ms, "يَقُولُ", .p3fp, "يَقُلْنَ", "pronoun-mudari-huwa-hunna-ajwaf"),
        MixUp("قول", .i, .mudari, .malum, .jazm, .p3ms, "يَقُلْ", .p3fp, "يَقُلْنَ", "pronoun-mudari-huwa-hunna-ajwaf-majzum"),
        MixUp("مدد", .i, .mudari, .malum, .raf, .p2fs, "تَمُدِّينَ", .p2fp, "تَمْدُدْنَ", "pronoun-mudari-anti-antunna-mudaaf"),
        MixUp("قول", .i, .amr, .malum, nil, .p2ms, "قُلْ", .p2mp, "قُولُوا", "pronoun-amr-anta-antum-ajwaf"),
    ])
    func droppedOrSeparated(_ mixUp: MixUp) throws {
        try expectTip(for: mixUp)
    }

    /// Nāqiṣ: the weak letter is dropped, or looks like part of the ending.
    @Test(arguments: [
        MixUp("دعو", .i, .madi, .malum, nil, .p3ms, "دَعَا", .p3fs, "دَعَتْ", "pronoun-madi-huwa-hiya-naqis"),
        MixUp("دعو", .i, .madi, .majhul, nil, .p3ms, "دُعِيَ", .p3fs, "دُعِيَتْ", "pronoun-madi-huwa-hiya-naqis-majhul"),
        MixUp("دعو", .i, .madi, .malum, nil, .p3md, "دَعَوَا", .p3mp, "دَعَوْا", "pronoun-madi-huma-hum-naqis"),
        MixUp("دعو", .i, .mudari, .malum, .nasb, .p3ms, "يَدْعُوَ", .p3md, "يَدْعُوَا", "pronoun-mudari-huwa-huma-naqis"),
        MixUp("دعو", .i, .mudari, .malum, .nasb, .p3mp, "يَدْعُوا", .p3fp, "يَدْعُونَ", "pronoun-mudari-hum-hunna-naqis-waw"),
        MixUp("دعو", .i, .mudari, .majhul, .raf, .p3mp, "يُدْعَوْنَ", .p3fp, "يُدْعَيْنَ", "pronoun-mudari-hum-hunna-naqis"),
        MixUp("قضي", .i, .mudari, .malum, .raf, .p3mp, "يَقْضُونَ", .p3fp, "يَقْضِينَ", "pronoun-mudari-hum-hunna-naqis"),
        MixUp("قضي", .i, .mudari, .malum, .nasb, .p2fs, "تَقْضِي", .p2fp, "تَقْضِينَ", "pronoun-mudari-anti-antunna-naqis"),
        MixUp("دعو", .i, .mudari, .malum, .raf, .p2fs, "تَدْعِينَ", .p2fp, "تَدْعُونَ", "pronoun-mudari-anti-antunna-naqis-waw"),
    ])
    func aDroppedLastLetter(_ mixUp: MixUp) throws {
        try expectTip(for: mixUp)
    }

    /// Both words are what the engine writes, and each picked for the other gets the tip.
    private func expectTip(for mixUp: MixUp) throws {
        let root = try #require(lexicon.root(forKey: mixUp.root))
        let shape = try #require(ChartShape(tense: mixUp.shape.tense, voice: mixUp.shape.voice, mood: mixUp.shape.mood))
        let book = TipBook.bundled
        let grid = book.pronoun.grid(in: shape.tense)
        for (was, picked) in [(mixUp.one, mixUp.other), (mixUp.other, mixUp.one)] {
            #expect(conjugation.conjugate(ConjugationSpec(root: root, form: mixUp.form, shape: shape), slot: was.slot) == was.word)
            let cell = book.pronoun.cell(was: grid.line(of: was.slot), picked: grid.line(of: picked.slot), in: shape.tense)
            let word = WordSpec(root: root, form: mixUp.form, position: .chartCell(shape: shape, slot: was.slot))
            #expect(book.tip(in: cell, for: word) == .named(mixUp.tip))
        }
    }
}
