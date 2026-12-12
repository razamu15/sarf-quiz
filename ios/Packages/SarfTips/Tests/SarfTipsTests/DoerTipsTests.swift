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

    /// تَكْتُبُ is هِيَ and أَنْتَ. هِيَ alone gets the written-the-same tip, and
    /// so does a wrong pronoun.
    @Test func taktubu() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3fs)
        #expect(cards.word(of: card) == "تَكْتُبُ")
        #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fs)]) == .named("doer-same-hiya-anta"))
        #expect(try cards.tip(card, .doer, picking: [try cards.wrongKey(of: card, .doer)]) == .named("doer-same-hiya-anta"))
    }

    /// لَنْ يَدْعُوَا with a wrong pronoun picked gets the nāqiṣ sign of هُمَا, which names the fatḥa.
    @Test func aDefectiveDualGetsItsOwnSign() throws {
        let card = try cards.card("دعو", .i, .mudari, .nasb, .p3md)
        #expect(cards.word(of: card) == "يَدْعُوَا")
        #expect(try cards.tip(card, .doer, picking: [try cards.wrongKey(of: card, .doer)]) == .named("doer-mudari-huma-defective"))
    }

    /// يَكْتُبَانِ with a wrong pronoun picked gets the sign of هُمَا.
    @Test func aDualGetsTheDualSign() throws {
        let card = try cards.card("كتب", .i, .mudari, .raf, .p3md)
        #expect(cards.word(of: card) == "يَكْتُبَانِ")
        #expect(try cards.tip(card, .doer, picking: [try cards.wrongKey(of: card, .doer)]) == .named("doer-mudari-huma"))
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

    /// يَكْتُبْنَ and كَتَبْنَ, nūn al-niswa, with a wrong pronoun picked get the sign of هُنَّ.
    @Test func nunAlNiswa() throws {
        let present = try cards.card("كتب", .i, .mudari, .raf, .p3fp)
        #expect(cards.word(of: present) == "يَكْتُبْنَ")
        #expect(try cards.tip(present, .doer, picking: [try cards.wrongKey(of: present, .doer)]) == .named("doer-mudari-hunna"))
        let past = try cards.card("كتب", .i, .madi, nil, .p3fp)
        #expect(cards.word(of: past) == "كَتَبْنَ")
        #expect(try cards.tip(past, .doer, picking: [try cards.wrongKey(of: past, .doer)]) == .named("doer-madi-hunna"))
    }

    /// تَرْمِينَ is أَنْتِ and أَنْتُنَّ. أَنْتِ alone gets the written-the-same
    /// tip, and a wrong pronoun gets the sign of the one the card drew, أَنْتِ.
    @Test func tarmina() throws {
        let card = try cards.card("رمي", .i, .mudari, .raf, .p2fs)
        #expect(cards.word(of: card) == "تَرْمِينَ")
        #expect(try cards.rightKeys(of: card, .doer) == [.pronounSlot(.p2fs), .pronounSlot(.p2fp)])
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p2fs)]) == .named("doer-same-anti-antunna-yai"))
        #expect(try cards.tip(card, .doer, picking: [try cards.wrongKey(of: card, .doer)])
                == .named("doer-mudari-anti-defective-yai"))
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
        #expect(try cards.tip(taduna, .doer, picking: [try cards.wrongKey(of: taduna, .doer)])
                == .named("doer-mudari-antunna-defective"))
        let tadina = try cards.card("دعو", .i, .mudari, .raf, .p2fs)
        #expect(cards.word(of: tadina) == "تَدْعِينَ")
        #expect(try cards.rightKeys(of: tadina, .doer) == [.pronounSlot(.p2fs)])
        #expect(try cards.tip(tadina, .doer, picking: [try cards.wrongKey(of: tadina, .doer)]) == .named("doer-mudari-anti"))
    }

    /// يَدْعُونَ is هُمْ and هُنَّ; هُنَّ alone gets the written-the-same tip.
    @Test func yaduna() throws {
        let card = try cards.card("دعو", .i, .mudari, .raf, .p3mp)
        #expect(cards.word(of: card) == "يَدْعُونَ")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p3fp)]) == .named("doer-same-hum-hunna"))
    }

    /// دَعَا and دَعَوَا get the defective signs of هُوَ and هُمَا.
    @Test func aDefectivePast() throws {
        let daa = try cards.card("دعو", .i, .madi, nil, .p3ms)
        #expect(cards.word(of: daa) == "دَعَا")
        #expect(try cards.tip(daa, .doer, picking: [try cards.wrongKey(of: daa, .doer)]) == .named("doer-madi-huwa-defective"))
        let daawa = try cards.card("دعو", .i, .madi, nil, .p3md)
        #expect(cards.word(of: daawa) == "دَعَوَا")
        #expect(try cards.tip(daawa, .doer, picking: [try cards.wrongKey(of: daawa, .doer)]) == .named("doer-madi-huma-defective"))
    }

    /// كَتَبْتُ with أَنَا and a wrong pronoun both picked: nothing was left out,
    /// so the sign is that of أَنَا, the one right pronoun.
    @Test func aWrongPronounPickedBesideTheRightOne() throws {
        let card = try cards.card("كتب", .i, .madi, nil, .p1s)
        #expect(cards.word(of: card) == "كَتَبْتُ")
        #expect(try cards.tip(card, .doer, picking: [.pronounSlot(.p1s), try cards.wrongKey(of: card, .doer)])
                == .named("doer-madi-ana"))
    }

    /// اُدْعُونَ, an amr, gets the defective sign of أَنْتُنَّ.
    @Test func aDefectiveCommand() throws {
        let commands = try DoerTipCards(tenses: [.amr])
        let card = try commands.card("دعو", .i, .amr, nil, .p2fp)
        #expect(commands.word(of: card) == "اُدْعُونَ")
        #expect(try commands.tip(card, .doer, picking: [try commands.wrongKey(of: card, .doer)]) == .named("doer-amr-antunna-defective"))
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
