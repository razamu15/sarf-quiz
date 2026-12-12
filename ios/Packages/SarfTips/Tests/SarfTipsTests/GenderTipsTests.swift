// The Gender row's tips on real words, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Gender tips")
struct GenderTipsTests {
    private let cards: DoerTipCards

    init() throws {
        cards = try DoerTipCards(asking: .genderPersonNumber)
    }

    /// كَتَبَتْ with masculine picked gets the feminine endings of the māḍī.
    @Test func katabat() throws {
        let card = try cards.card("كتب", .i, .madi, nil, .p3fs)
        #expect(cards.word(of: card) == "كَتَبَتْ")
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.masculine)]) == .named("gender-feminine-madi"))
    }

    /// تَكْتُبُ is هِيَ and أَنْتَ, so both genders; feminine alone gets the tip
    /// that says so.
    @Test func taktubu() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fs)
        #expect(try cards.rightKeys(of: card, .gender) == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.feminine)]) == .named("gender-hiya-anta-both"))
    }

    /// يَكْتُبْنَ, nūn al-niswa, with masculine picked gets the feminine endings.
    @Test func nunAlNiswa() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fp)
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.masculine)]) == .named("gender-feminine-mudari"))
    }

    /// يَدْعُونَ is هُمْ and هُنَّ; either gender alone gets the tip that they are
    /// written the same, whichever of the two the card drew.
    @Test func yaduna() throws {
        for slot in [PronounSlot.p3mp, .p3fp] {
            let card = try cards.card("دعو", .i, .mudari, .raf, slot)
            #expect(cards.word(of: card) == "يَدْعُونَ")
            #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.masculine)]) == .named("doer-same-hum-hunna"))
            #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.feminine)]) == .named("doer-same-hum-hunna"))
        }
    }

    /// لَنْ تَرْمِي is أَنْتِ, and its letters are the marfūʿ هِيَ and أَنْتَ too: feminine
    /// alone gets the tip that says so.
    @Test func lanTarmi() throws {
        let card = try cards.card("رمي", .i, .mudari, .nasb, .p2fs)
        #expect(cards.word(of: card) == "تَرْمِي")
        #expect(try cards.rightKeys(of: card, .gender) == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.feminine)]) == .named("irab-marfu-and-dropped-nun-alike"))
    }

    /// كَتَبْتُ carries no sign of gender: one gender alone gets the tip that both are right.
    @Test func katabtuIsBoth() throws {
        let card = try cards.card("كتب", .i, .madi, nil, .p1s)
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.masculine)]) == .named("gender-first-person-both"))
    }
}
