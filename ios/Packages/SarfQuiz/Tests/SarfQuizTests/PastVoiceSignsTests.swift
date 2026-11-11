// How a past word's two voices are told apart: chosen words, and every past word of the lexicon against its spellings.
//
// Expected classes are web-prototype/js/tips/past-voice-signs.js's on the same cells (smoke.mjs).

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("A past word's voice signs")
struct PastVoiceSignsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// One word of each kind, and the ones beside it that are not.
    @Test func chosenWords() throws {
        #expect(try signs("كتب", .i, .p3ms) == .dammaFirstKasraBeforeLast)        // كُتِبَ
        #expect(try signs("زور", .i, .p2fs) == .hollowFirstVowel)                 // زِرْتِ
        #expect(try signs("بيع", .i, .p3ms) == .hollowFirstVowel)                 // بِيعَ
        #expect(try signs("حبب", .i, .p3ms) == .doubledKasraInShadda)             // حُبَّ
        #expect(try signs("حبب", .i, .p1s) == .dammaFirstKasraBeforeLast)         // حُبِبْتُ
        #expect(try signs("شقق", .viii, .p3ms) == .doubledKasraInShadda)          // اُشْتُقَّ
        #expect(try signs("رمي", .i, .p3mp) == .defectivePluralNoKasra)           // رُمُوا
        #expect(try signs("رمي", .i, .p3fs) == .dammaFirstKasraBeforeLast)        // رُمِيَتْ
        let present = try #require(ChartShape(tense: .mudari, voice: .majhul, mood: .raf))
        let root = try #require(lexicon.root(forKey: "كتب"))
        #expect(PastVoiceSigns(of: WordSpec(root: root, form: .i, position: .chartCell(shape: present, slot: .p3ms)))
            == nil)
    }

    /// Over every past cell with both voices, every verb type, the class says what the spellings carry: a sound
    /// word's maʿrūf opens on a fatḥa (Forms I–VI) or a kasra (VII–X) and its majhūl on a ḍamma, with a kasra
    /// after; a hollow word's majhūl opens on a kasra and, spelled apart, its maʿrūf on a fatḥa or a ḍamma; a Form
    /// I merged doubled cell opens fatḥa · ḍamma with no kasra; and every other class lacks one of the sound marks.
    /// The kasra test is a kasra on any letter after the first.
    @Test func everyPastWordsClassMatchesItsSpellings() throws {
        let fathaForms: [VerbForm] = [.i, .ii, .iii, .iv, .v, .vi]
        var checked = 0
        var wrong: [String] = []
        for root in lexicon.roots {
            for form in VerbForm.allCases where root.forms[form] != nil {
                for slot in Tense.madi.slots {
                    guard let malum = try word(root, form, .malum, slot),
                          let majhul = try word(root, form, .majhul, slot) else { continue }
                    checked += 1
                    let signs = try #require(try self.signs(root, form, slot))
                    let malumOpens = Self.firstVowel(malum), majhulOpens = Self.firstVowel(majhul)
                    let soundMarks = malumOpens == (fathaForms.contains(form) ? "a" : "i") && majhulOpens == "u"
                        && Self.hasKasraAfterTheFirstLetter(majhul)
                    let holds: Bool
                    switch signs {
                    case .dammaFirstKasraBeforeLast:
                        holds = soundMarks
                    case .hollowFirstVowel:
                        holds = !soundMarks && majhulOpens == "i"
                            && (malum == majhul || ["a", "u"].contains(malumOpens))
                    case .doubledKasraInShadda:
                        holds = !soundMarks && majhulOpens == "u" && !Self.hasKasraAfterTheFirstLetter(majhul)
                            && (!fathaForms.contains(form) || malumOpens == "a")
                    case .defectivePluralNoKasra:
                        holds = !soundMarks
                    }
                    if !holds {
                        wrong.append("\(root.key) \(form.rawValue) \(slot.rawValue) \(signs): \(malum) · \(majhul)")
                    }
                }
            }
        }
        #expect(checked > 4000)
        #expect(wrong.isEmpty, "\(wrong.count) differ, first \(wrong.prefix(5))")
    }

    // MARK: Reading the words

    /// The class of this root's past majhūl in this form and slot. Used by: chosenWords().
    private func signs(_ key: String, _ form: VerbForm, _ slot: PronounSlot) throws -> PastVoiceSigns? {
        try signs(try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon"), form, slot)
    }

    /// Used by: signs(_:_:_:) above, everyPastWordsClassMatchesItsSpellings().
    private func signs(_ root: Root, _ form: VerbForm, _ slot: PronounSlot) throws -> PastVoiceSigns? {
        let shape = try #require(ChartShape(tense: .madi, voice: .majhul, mood: nil))
        return PastVoiceSigns(of: WordSpec(root: root, form: form, position: .chartCell(shape: shape, slot: slot)))
    }

    /// The service's past word in this voice, or nil where it writes none.
    /// Used by: everyPastWordsClassMatchesItsSpellings().
    private func word(_ root: Root, _ form: VerbForm, _ voice: Voice, _ slot: PronounSlot) throws -> String? {
        let shape = try #require(ChartShape(tense: .madi, voice: voice, mood: nil))
        return conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
    }

    /// "a", "u" or "i" for the first letter's fatḥa, ḍamma or kasra, a madda counting as a fatḥa; "-" for none.
    /// Used by: everyPastWordsClassMatchesItsSpellings().
    private static func firstVowel(_ word: String) -> String {
        guard let first = ArabicText.clusters(word).first?.unicodeScalars else { return "-" }
        if first.contains("\u{0622}") || first.contains("\u{064E}") { return "a" }
        if first.contains("\u{064F}") { return "u" }
        if first.contains("\u{0650}") { return "i" }
        return "-"
    }

    /// Used by: everyPastWordsClassMatchesItsSpellings().
    private static func hasKasraAfterTheFirstLetter(_ word: String) -> Bool {
        ArabicText.clusters(word).dropFirst().contains { $0.unicodeScalars.contains("\u{0650}") }
    }
}
