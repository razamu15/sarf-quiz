// The Iʿrāb row's tips on real words: one test for each kind of mistake, read through the public lookup.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("Iʿrāb tips")
struct IrabTipsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    // MARK: Before the grids

    /// أُكْتِبَ is past mabnī and present manṣūb, so its row takes both; picking
    /// one gets the two-tense tip.
    @Test func ukhtibaGetsTheTwoTenseTip() throws {
        let card = try card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(word(of: card) == "أُكْتِبَ")
        #expect(try irabTip(card, picked: [.nasb]) == .named("irab-two-tenses"))
        #expect(try irabTip(card, picked: [.mabni, .jazm]) == .named("irab-two-tenses"))
    }

    /// نَصَرَ picked mabnī and majzūm, and اُنْصُرْ picked majzūm: a māḍī or an amr is mabnī.
    @Test func aPastOrCommandAnsweredAsAStateGetsTheMabniTip() throws {
        let nasara = try card("نصر", .i, .madi, .malum, nil, .p3ms)
        #expect(word(of: nasara) == "نَصَرَ")
        #expect(try irabTip(nasara, picked: [.mabni, .jazm]) == .named("irab-past-and-command-mabni"))
        let unsur = try card("نصر", .i, .amr, .malum, nil, .p2ms)
        #expect(word(of: unsur) == "اُنْصُرْ")
        #expect(try irabTip(unsur, picked: [.jazm]) == .named("irab-past-and-command-mabni"))
    }

    /// يَكْتُبْنَ picked marfūʿ gets the nūn al-niswa tip; تَرْمِينَ for أَنْتُنَّ is
    /// أَنْتِ's marfūʿ too, so marfūʿ alone gets the tip that both are right.
    @Test func nunAlNiswaAnsweredAsAStateGetsItsTip() throws {
        let yaktubna = try card("كتب", .i, .mudari, .malum, .raf, .p3fp)
        #expect(word(of: yaktubna) == "يَكْتُبْنَ")
        #expect(try irabTip(yaktubna, picked: [.raf]) == .named("irab-nun-al-niswa-mabni"))
        let tarmina = try card("رمي", .i, .mudari, .malum, .raf, .p2fp)
        #expect(word(of: tarmina) == "تَرْمِينَ")
        #expect(try irabTip(tarmina, picked: [.raf]) == .named("irab-marfu-and-mabni-alike"))
    }

    /// يَكْتُبُ picked mabnī gets the takes-iʿrāb tip; تَرْمِينَ for أَنْتِ is
    /// أَنْتُنَّ's too, so mabnī alone gets the tip that both are right.
    @Test func mabniSaidForAStateGetsTheTakesIrabTip() throws {
        let yaktubu = try card("كتب", .i, .mudari, .malum, .raf, .p3ms)
        #expect(try irabTip(yaktubu, picked: [.mabni]) == .named("irab-mudari-takes-irab"))
        #expect(try irabTip(yaktubu, picked: [.raf, .mabni]) == .named("irab-mudari-takes-irab"))
        let tarmina = try card("رمي", .i, .mudari, .malum, .raf, .p2fs)
        #expect(word(of: tarmina) == "تَرْمِينَ")
        #expect(try irabTip(tarmina, picked: [.mabni]) == .named("irab-marfu-and-mabni-alike"))
        #expect(try irabTip(tarmina, picked: [.nasb]) == .named("irab-marfu-and-mabni-alike"))
    }

    /// تَرْمِي is marfūʿ هِيَ and أَنْتَ, and manṣūb and majzūm أَنْتِ: whatever was
    /// missed, from whichever chart, its row gets the tip that says so.
    @Test func aMarfuWordThatIsAlsoAntiWithoutItsNunGetsItsTip() throws {
        let cells: [(Mood, PronounSlot)] = [(.raf, .p3fs), (.raf, .p2ms), (.nasb, .p2fs), (.jazm, .p2fs)]
        for (mood, slot) in cells {
            let tarmi = try card("رمي", .i, .mudari, .malum, mood, slot)
            #expect(word(of: tarmi) == "تَرْمِي")
            #expect(try irabTip(tarmi, picked: [.raf]) == .named("irab-marfu-and-dropped-nun-alike"))
            #expect(try irabTip(tarmi, picked: [.nasb, .jazm]) == .named("irab-marfu-and-dropped-nun-alike"))
            #expect(try irabTip(tarmi, picked: [.mabni]) == .named("irab-marfu-and-dropped-nun-alike"))
        }
        // Without jazm it is marfūʿ and manṣūb, as تَنْسَى is, whose tip names its alif.
        let withoutJazm = try card("رمي", .i, .mudari, .malum, .nasb, .p2fs, moods: [.raf, .nasb])
        #expect(try irabTip(withoutJazm, picked: [.raf]) == .named("irab-marfu-and-dropped-nun-alike"))
        let tansa = try card("نسي", .i, .mudari, .malum, .raf, .p3fs, moods: [.raf, .nasb])
        #expect(try irabTip(tansa, picked: [.raf]) == .named("irab-naqis-alif"))
        // Without rafʿ it is أَنْتِ alone.
        let withoutRaf = try card("رمي", .i, .mudari, .malum, .nasb, .p2fs, moods: [.nasb, .jazm])
        #expect(try irabTip(withoutRaf, picked: [.nasb]) == .named("irab-nun-dropped-in-both"))
    }

    /// تَرْمِينَ drawn from the manṣūb chart is marfūʿ أَنْتِ too, and in a quiz
    /// without rafʿ it is أَنْتُنَّ alone.
    @Test func nunAlNiswaFromAnotherMoodsChart() throws {
        let tarmina = try card("رمي", .i, .mudari, .malum, .nasb, .p2fp)
        #expect(try irabTip(tarmina, picked: [.mabni]) == .named("irab-marfu-and-mabni-alike"))
        let withoutRaf = try card("رمي", .i, .mudari, .malum, .nasb, .p2fp, moods: [.nasb, .jazm])
        #expect(try irabTip(withoutRaf, picked: [.nasb]) == .named("irab-nun-al-niswa-mabni"))
    }

    // MARK: The grids

    /// يَكْتُبُوا picked marfūʿ, alone or beside the right two, and يَكْتُبُونَ picked
    /// manṣūb, get the nūn tip.
    @Test func marfuSaidWhereTheNunDroppedGetsTheNunTip() throws {
        let yaktubu = try card("كتب", .i, .mudari, .malum, .nasb, .p3mp)
        #expect(word(of: yaktubu) == "يَكْتُبُوا")
        #expect(try irabTip(yaktubu, picked: [.raf]) == .named("irab-nun-kept-or-dropped"))
        #expect(try irabTip(yaktubu, picked: [.raf, .nasb, .jazm]) == .named("irab-nun-kept-or-dropped"))
        let yaktubuna = try card("كتب", .i, .mudari, .malum, .raf, .p3mp)
        #expect(word(of: yaktubuna) == "يَكْتُبُونَ")
        #expect(try irabTip(yaktubuna, picked: [.nasb]) == .named("irab-nun-kept-or-dropped"))
    }

    /// يَكْتُبُ picked marfūʿ and manṣūb: a ḍamma is marfūʿ, a fatḥa manṣūb.
    @Test func marfuAndMansubMixedUpGetsTheDammaOrFathaTip() throws {
        let yaktubu = try card("كتب", .i, .mudari, .malum, .raf, .p3ms)
        #expect(word(of: yaktubu) == "يَكْتُبُ")
        #expect(try irabTip(yaktubu, picked: [.raf, .nasb]) == .named("irab-damma-or-fatha"))
    }

    /// يَكْتُبْ picked marfūʿ: a ḍamma is marfūʿ, a sukūn majzūm.
    @Test func marfuAndMajzumMixedUpGetsTheDammaOrSukunTip() throws {
        let yaktub = try card("كتب", .i, .mudari, .malum, .jazm, .p3ms)
        #expect(word(of: yaktub) == "يَكْتُبْ")
        #expect(try irabTip(yaktub, picked: [.raf]) == .named("irab-damma-or-sukun"))
    }

    /// يَكْتُبَ picked majzūm: a fatḥa is manṣūb, a sukūn majzūm.
    @Test func mansubAndMajzumMixedUpGetsTheFathaOrSukunTip() throws {
        let yaktuba = try card("كتب", .i, .mudari, .malum, .nasb, .p3ms)
        #expect(word(of: yaktuba) == "يَكْتُبَ")
        #expect(try irabTip(yaktuba, picked: [.jazm]) == .named("irab-fatha-or-sukun"))
    }

    /// In a defective verb: يَرْمِيَ picked marfūʿ gets the fatḥa tip; يَدْعُ picked
    /// manṣūb, and يَنْسَى picked all three, get the dropped-letter tip.
    @Test func aDefectiveVerbGetsItsOwnTips() throws {
        let yarmiya = try card("رمي", .i, .mudari, .malum, .nasb, .p3ms)
        #expect(word(of: yarmiya) == "يَرْمِيَ")
        #expect(try irabTip(yarmiya, picked: [.raf]) == .named("irab-naqis-fatha"))
        let yadu = try card("دعو", .i, .mudari, .malum, .jazm, .p3ms)
        #expect(word(of: yadu) == "يَدْعُ")
        #expect(try irabTip(yadu, picked: [.nasb]) == .named("irab-naqis-jazm-drops"))
        let yansa = try card("نسي", .i, .mudari, .malum, .raf, .p3ms)
        #expect(word(of: yansa) == "يَنْسَى")
        #expect(try irabTip(yansa, picked: [.raf, .nasb, .jazm]) == .named("irab-naqis-jazm-drops"))
    }

    /// A doubled verb: يَمُدُّ picked majzūm and يُمَدِّدْ picked marfūʿ get the
    /// doubled tip, as does يَمُدَّ picked marfūʿ where the quiz has no naṣb.
    @Test func aDoubledVerbGetsTheDoubledTip() throws {
        let yamuddu = try card("مدد", .i, .mudari, .malum, .raf, .p3ms)
        #expect(word(of: yamuddu) == "يَمُدُّ")
        #expect(try irabTip(yamuddu, picked: [.jazm]) == .named("irab-doubled-jazm"))
        let yumaddid = try card("مدد", .ii, .mudari, .malum, .jazm, .p3ms)
        #expect(word(of: yumaddid) == "يُمَدِّدْ")
        #expect(try irabTip(yumaddid, picked: [.raf]) == .named("irab-doubled-jazm"))
        let yamudda = try card("مدد", .i, .mudari, .malum, .jazm, .p3ms, moods: [.raf, .jazm])
        #expect(word(of: yamudda) == "يَمُدَّ")
        #expect(try irabTip(yamudda, picked: [.raf]) == .named("irab-doubled-jazm"))
    }

    /// يَقُلْ picked marfūʿ or manṣūb gets the ajwaf tip, which says why the wāw dropped.
    @Test func aHollowVerbGetsItsOwnMajzumTips() throws {
        let yaqul = try card("قول", .i, .mudari, .malum, .jazm, .p3ms)
        #expect(word(of: yaqul) == "يَقُلْ")
        #expect(try irabTip(yaqul, picked: [.raf]) == .named("irab-damma-or-sukun-ajwaf"))
        #expect(try irabTip(yaqul, picked: [.nasb]) == .named("irab-fatha-or-sukun-ajwaf"))
    }

    /// Several states right on one ending, one left out: the nūn dropped in both
    /// (يَكْتُبُوا), an alif that takes no fatḥa (يَنْسَى), a doubled letter in jazm (يَمُدَّ).
    @Test func severalRightWithOneLeftOutGetsTheEndingsTip() throws {
        let yaktubu = try card("كتب", .i, .mudari, .malum, .jazm, .p3mp)
        #expect(try irabTip(yaktubu, picked: [.nasb]) == .named("irab-nun-dropped-in-both"))
        let yansa = try card("نسي", .i, .mudari, .malum, .nasb, .p3ms)
        #expect(word(of: yansa) == "يَنْسَى")
        #expect(try irabTip(yansa, picked: [.raf]) == .named("irab-naqis-alif"))
        let yamudda = try card("مدد", .i, .mudari, .malum, .nasb, .p3ms)
        #expect(word(of: yamudda) == "يَمُدَّ")
        #expect(try irabTip(yamudda, picked: [.nasb]) == .named("irab-doubled-jazm"))
    }

    // MARK: Cards

    /// The card for this root's word in this cell, in a quiz of every tense,
    /// both voices and the given moods, from a seeded source.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot, moods: Set<Mood> = [.raf, .nasb, .jazm]) throws -> Question {
        let plan = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: moods,
            forms: [.i, .ii, .iv], verbTypes: [.salim, .mudaaf, .ajwafWaw, .naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let live: [ParseAxisRule]? = switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun) {
        case .parseCard(let live, _): live
        case .questionKinds:          nil
        }
        let root = try #require(lexicon.root(forKey: key))
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: try #require(live, "a parse plan asks a parse card"),
                             about: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
    }

    /// The card's word.
    private func word(of card: Question) -> String? {
        guard case .word(let text, _) = card.prompt else { return nil }
        return text
    }

    /// The Iʿrāb row's tip, the states picked as given and every other row right,
    /// through both public calls, which must agree.
    private func irabTip(_ card: Question, picked states: Set<IrabState>) throws -> Tip? {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        let picks = rightPicks(for: rows).merging([.mood: Set(states.map { OptionKey.irabState($0) })]) { _, new in new }
        let answer = grade(card, .parse(picked: picks), answeredAt: Date(timeIntervalSince1970: 0))
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .mood }, "the Iʿrāb row was missed")
        let tip = Tip.answering(confusion, in: card)
        #expect(Tip.forEachMissedRow(of: answer).map(\.tip) == (tip.map { [$0] } ?? []))
        return tip
    }
}
