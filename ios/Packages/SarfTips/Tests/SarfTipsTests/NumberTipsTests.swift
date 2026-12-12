// The Number row's tips on real words, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Number tips")
struct NumberTipsTests {
    private let cards: DoerTipCards

    init() throws {
        cards = try DoerTipCards(asking: .genderPersonNumber)
    }

    /// يَكْتُبَانِ with plural picked gets the dual ending.
    @Test func aDual() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3md)
        #expect(try cards.tip(card, .number, picking: [.grammaticalNumber(.plural)]) == .named("number-dual-mudari"))
    }

    /// يَكْتُبْنَ, nūn al-niswa, with singular picked gets the plural endings.
    @Test func nunAlNiswa() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fp)
        #expect(try cards.tip(card, .number, picking: [.grammaticalNumber(.singular)]) == .named("number-plural-mudari"))
    }

    /// تَرْمِينَ is أَنْتِ and أَنْتُنَّ, so singular and plural; either alone
    /// gets the tip that both are right.
    @Test func tarmina() throws {
        let card = try cards.card("رمي", .i, .mudari, .raf, .p2fp)
        #expect(cards.word(of: card) == "تَرْمِينَ")
        #expect(try cards.rightKeys(of: card, .number) == [.grammaticalNumber(.singular), .grammaticalNumber(.plural)])
        #expect(try cards.tip(card, .number, picking: [.grammaticalNumber(.plural)]) == .named("number-anti-antunna-both"))
        #expect(try cards.tip(card, .number, picking: [.grammaticalNumber(.singular)]) == .named("number-anti-antunna-both"))
    }

    /// تَدْعُونَ is أَنْتُمْ and أَنْتُنَّ, both plural; singular gets the plural endings.
    @Test func taduna() throws {
        let card = try cards.card("دعو", .i, .mudari, .raf, .p2mp)
        #expect(try cards.tip(card, .number, picking: [.grammaticalNumber(.singular)]) == .named("number-plural-mudari"))
    }
}
