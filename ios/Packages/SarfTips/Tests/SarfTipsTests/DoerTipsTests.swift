// The doer row's tips on real words, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Doer tips")
struct DoerTipsTests {
    private let cards: DoerTipCards

    init() throws {
        cards = try DoerTipCards()
    }

    /// تَكْتُبُ is هِيَ and أَنْتَ. هِيَ alone gets the written-the-same tip, and a
    /// wrong pronoun gets the tip for the two it mixed up.
    @Test func taktubu() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fs)
        #expect(cards.word(of: card) == "تَكْتُبُ")
        #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fs)]) == .named("doer-same-hiya-anta"))
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2md)])
                == .named("pronoun-mudari-hiya-anta-huma-f-antuma"))
    }

    /// لَنْ يَدْعُوَا with أَنْتُمَا picked: only the prefix tells the two apart, as in any verb, so it gets the tip
    /// يَكْتُبَانِ gets. PronounTipsTests has the pairs where a nāqiṣ verb gets its own.
    @Test func aDefectiveDualDiffersInItsPrefix() throws {
        let card = try cards.card("دعو", .i, .mudari, .nasb, .p3md)
        #expect(cards.word(of: card) == "يَدْعُوَا")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-mudari-huma-huma-f-antuma"))
    }

    /// يَكْتُبَانِ with أَنْتُمَا picked gets the tip for the two duals. With أَنْتُمَا and أَنَا
    /// picked no one mix-up explains it, so it gets the sign of هُمَا alone.
    @Test func aDualGetsTheTipForTheTwoAndItsSignWhenSeveralAreWrong() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3md)
        #expect(cards.word(of: card) == "يَكْتُبَانِ")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-mudari-huma-huma-f-antuma"))
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2md), .pronounSlot(.p1s)]) == .named("doer-mudari-huma"))
    }

    /// تَكْتُبَانِ is هُمَا (f) and both أَنْتُمَا; one of them alone gets the
    /// written-the-same tip.
    @Test func theFeminineDualSharesItsSpelling() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fd)
        #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p3fd), .pronounSlot(.p2md), .pronounSlot(.p2fd)])
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2md)]) == .named("doer-same-huma-antuma"))
    }

    /// كَتَبْتُمَا is أَنْتُمَا for two men or two women.
    @Test func katabtuma() throws {
        let card = try cards.card("كتب", .i, .madi, nil, .p2md)
        #expect(cards.word(of: card) == "كَتَبْتُمَا")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2fd)]) == .named("doer-same-antuma"))
    }

    /// يَكْتُبْنَ and كَتَبْنَ, nūn al-niswa, with أَنْتُمَا picked get their tense's tip for the two.
    @Test func nunAlNiswa() throws {
        let present = try cards.card("كتب", .i, .mudari, .raf, .p3fp)
        #expect(cards.word(of: present) == "يَكْتُبْنَ")
        #expect(try cards.tip(present, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-mudari-huma-f-antuma-hunna"))
        let past = try cards.card("كتب", .i, .madi, nil, .p3fp)
        #expect(cards.word(of: past) == "كَتَبْنَ")
        #expect(try cards.tip(past, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-madi-hunna-antuma"))
    }

    /// تَرْمِينَ is أَنْتِ and أَنْتُنَّ. أَنْتِ alone gets the written-the-same
    /// tip, and هُنَّ gets the tip for it and the one the card drew, أَنْتِ.
    @Test func tarmina() throws {
        let card = try cards.card("رمي", .i, .mudari, .raf, .p2fs)
        #expect(cards.word(of: card) == "تَرْمِينَ")
        #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p2fs), .pronounSlot(.p2fp)])
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2fs)]) == .named("doer-same-anti-antunna-yai"))
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fp)])
                == .named("pronoun-mudari-hunna-anti-naqis"))
    }

    /// تَرْمِي is marfūʿ هِيَ and أَنْتَ, and manṣūb أَنْتِ: one of them alone gets the
    /// tip that says so, whichever it was drawn as.
    @Test func tarmi() throws {
        for (mood, slot) in [(Mood.raf, PronounSlot.p3fs), (.raf, .p2ms), (.nasb, .p2fs)] {
            let card = try cards.card("رمي", .i, .mudari, mood, slot)
            #expect(cards.word(of: card) == "تَرْمِي")
            #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p2fs)])
            #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fs)]) == .named("irab-marfu-and-dropped-nun-alike"))
        }
    }

    /// تَدْعُونَ is أَنْتُمْ and أَنْتُنَّ, and تَدْعِينَ is أَنْتِ alone.
    @Test func tadunaAndTadina() throws {
        let taduna = try cards.card("دعو", .i, .mudari, .raf, .p2fp)
        #expect(cards.word(of: taduna) == "تَدْعُونَ")
        #expect(try cards.rightKeys(of: taduna, .doer) == [.pronounSlot(.p2mp), .pronounSlot(.p2fp)])
        #expect(try cards.tip(taduna, .doer, picking: [.pronounSlot(.p2fp)]) == .named("doer-same-antum-antunna"))
        #expect(try cards.tip(taduna, .doer, picking: [.pronounSlot(.p3fp)])
                == .named("pronoun-mudari-hunna-antunna"))
        let tadina = try cards.card("دعو", .i, .mudari, .raf, .p2fs)
        #expect(cards.word(of: tadina) == "تَدْعِينَ")
        #expect(try cards.rightKeys(of: tadina, .doer) == [.pronounSlot(.p2fs)])
        #expect(try cards.tip(tadina, .doer, picking: [.pronounSlot(.p2ms)])
                == .named("pronoun-mudari-hiya-anta-anti-naqis-waw"))
    }

    /// يَدْعُونَ is هُمْ and هُنَّ; هُنَّ alone gets the written-the-same tip.
    @Test func yaduna() throws {
        let card = try cards.card("دعو", .i, .mudari, .raf, .p3mp)
        #expect(cards.word(of: card) == "يَدْعُونَ")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fp)]) == .named("doer-same-hum-hunna"))
    }

    /// دَعَا with أَنْتُمَا picked gets the nāqiṣ tip for the two, and so does دَعَوَا with هِيَ picked. دَعَوَا against
    /// دَعَوْتُمَا keeps its wāw in both, so it gets the same tip as any verb.
    @Test func aDefectivePast() throws {
        let daa = try cards.card("دعو", .i, .madi, nil, .p3ms)
        #expect(cards.word(of: daa) == "دَعَا")
        #expect(try cards.tip(daa, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-madi-huwa-antuma-naqis"))
        let daawa = try cards.card("دعو", .i, .madi, nil, .p3md)
        #expect(cards.word(of: daawa) == "دَعَوَا")
        #expect(try cards.tip(daawa, .doer, picking: [.pronounSlot(.p3fs)]) == .named("pronoun-madi-huma-hiya-naqis"))
        #expect(try cards.tip(daawa, .doer, picking: [.pronounSlot(.p2md)]) == .named("pronoun-madi-huma-antuma"))
    }

    /// كَتَبْتُ with أَنَا and أَنْتَ both picked: the mix-up is أَنْتَ for أَنَا, though أَنَا was picked too.
    @Test func aWrongPronounPickedBesideTheRightOne() throws {
        let card = try cards.card("كتب", .i, .madi, nil, .p1s)
        #expect(cards.word(of: card) == "كَتَبْتُ")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p1s), .pronounSlot(.p2ms)])
                == .named("pronoun-madi-anta-ana"))
    }

    /// اُدْعُونَ, an amr, with أَنْتُمَا picked gets the nāqiṣ tip for it and أَنْتُنَّ.
    @Test func aDefectiveCommand() throws {
        let commands = try DoerTipCards(tenses: [.amr])
        let card = try commands.card("دعو", .i, .amr, nil, .p2fp)
        #expect(commands.word(of: card) == "اُدْعُونَ")
        #expect(try commands.tip(card, .doer, picking: [.pronounSlot(.p2fd)])
                == .named("pronoun-amr-antuma-antunna-naqis"))
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ, so its row gets the two-tense tip.
    @Test func takatabuGetsTheTwoTenseTip() throws {
        let pastAndCommand = try DoerTipCards(tenses: [.madi, .amr])
        let card = try pastAndCommand.card("كتب", .vi, .madi, nil, .p3mp)
        #expect(pastAndCommand.word(of: card) == "تَكَاتَبُوا")
        #expect(try pastAndCommand.rightKeys(of: card, .doer) == [.pronounSlot(.p3mp), .pronounSlot(.p2mp)])
        #expect(try pastAndCommand.tip(card, .doer, picking: [.pronounSlot(.p3mp)]) == .named("doer-two-tenses"))
    }
}
