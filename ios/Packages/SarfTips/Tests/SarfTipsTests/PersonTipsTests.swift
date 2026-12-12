// The Person row's tips on real words, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Person tips")
struct PersonTipsTests {
    /// تَكْتُبُ is 2nd and 3rd; 3rd alone gets the 2nd person's prefix.
    @Test func taktubu() throws {
        let cards = try DoerTipCards(asking: .genderPersonNumber)
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fs)
        #expect(try cards.rightKeys(of: card, .person) == [.grammaticalPerson(.second), .grammaticalPerson(.third)])
        #expect(try cards.tip(card, .person, picking: [.grammaticalPerson(.third)]) == .named("person-second-mudari"))
    }

    /// كَتَبْتُ with 2nd picked gets the 1st person's endings.
    @Test func katabtu() throws {
        let cards = try DoerTipCards(asking: .genderPersonNumber)
        let card = try cards.card("كتب", .i, .madi, nil, .p1s)
        #expect(try cards.tip(card, .person, picking: [.grammaticalPerson(.second)]) == .named("person-first-madi"))
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ, so 3rd and 2nd, from two
    /// tenses: the two-tense tip. Its Gender row takes masculine alone, so it
    /// gets the māḍī's masculine endings instead.
    @Test func takatabu() throws {
        let cards = try DoerTipCards(tenses: [.madi, .amr], asking: .genderPersonNumber)
        let card = try cards.card("كتب", .vi, .madi, nil, .p3mp)
        #expect(cards.word(of: card) == "تَكَاتَبُوا")
        #expect(try cards.tip(card, .person, picking: [.grammaticalPerson(.third)]) == .named("doer-two-tenses"))
        #expect(try cards.tip(card, .gender, picking: [.grammaticalGender(.feminine)]) == .named("gender-masculine-madi"))
    }
}
