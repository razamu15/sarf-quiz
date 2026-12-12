// The word a missed row's pick would have made, on real cards through the real conjugation service.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The word a missed row's pick would have made")
struct AnswerPickedWordPairTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    /// Every chart of sound verbs in Forms I, II and X, so every row offers every chip.
    private let plan = QuizPlan(
        quizType: .identify, tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases),
        forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    @Test func voiceMaʿrūfPickedForYuktabuIsYaktubu() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .majhul, .raf, .p3ms, in: .voice, [.voice(.malum)]))
        #expect(pair.pickedWord == "يَكْتُبُ")
        #expect(pair.cardWord == "يُكْتَبُ")
        #expect(pair.pickedWordDiffering == [0, 2])
        #expect(pair.cardWordDiffering == [0, 2])
    }

    @Test func iʿrābManṣūbPickedForYaktubuIsYaktuba() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .mood, [.irabState(.nasb)]))
        #expect(pair.pickedWord == "يَكْتُبَ")
        #expect(pair.cardWord == "يَكْتُبُ")
        #expect(pair.pickedWordDiffering == [3])
    }

    /// Mabnī is no chart's mood, so a muḍāriʿ with mabnī picked has no word.
    @Test func mabnīPickedForAMuḍāriʿHasNoWord() throws {
        #expect(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .mood, [.irabState(.mabni)]) == nil)
    }

    /// A past has no mood, so marfūʿ picked for كَتَبَ has no word.
    @Test func aMoodPickedForAPastHasNoWord() throws {
        #expect(try pairPicking("كتب", .i, .madi, .malum, nil, .p3ms, in: .mood, [.irabState(.raf)]) == nil)
    }

    @Test func aDoerPickedForYaktubuIsThatPronounsWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        let row = try #require(parseRows(of: card)?.first { $0.axis == .doer })
        let wrongSlot = try #require(row.options.first { !$0.isCorrect }?.key)
        let pair = try #require(try pair(of: answer(card, picking: [.doer: [wrongSlot]]), in: .doer, "كتب"))
        guard case .pronounSlot(let slot) = wrongSlot else { Issue.record("a doer chip is a slot"); return }
        #expect(pair.pickedWord == Self.yaktubuBySlot[slot])
        #expect(pair.cardWord == "يَكْتُبُ")
    }

    @Test func pastPickedForYaktubuIsKataba() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .tense, [.tense(.madi)]))
        #expect(pair.pickedWord == "كَتَبَ")
        #expect(pair.cardWordDiffering == [0, 1, 2, 3])
    }

    @Test func commandPickedForTaktubuAsYouIsUktub() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p2ms, in: .tense, [.tense(.amr)]))
        #expect(pair.pickedWord == "اُكْتُبْ")
    }

    /// The command has only "you", so يَكْتُبُ as he has no command.
    @Test func commandPickedForYaktubuAsHeHasNoWord() throws {
        #expect(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .tense, [.tense(.amr)]) == nil)
    }

    /// A present needs a mood the past has not, so كَتَبَ with present picked has no word.
    @Test func presentPickedForAPastHasNoWord() throws {
        #expect(try pairPicking("كتب", .i, .madi, .malum, nil, .p3ms, in: .tense, [.tense(.mudari)]) == nil)
    }

    /// نصر has no Form II.
    @Test func aFormTheRootLacksHasNoWord() throws {
        #expect(try pairPicking("نصر", .i, .mudari, .malum, .raf, .p3ms, in: .form, [.form(.ii)]) == nil)
    }

    @Test func aFormTheRootHasIsItsWord() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .form, [.form(.ii)]))
        #expect(pair.pickedWord == "يُكَتِّبُ")
    }

    @Test func twoWrongChipsHaveNoWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        let row = try #require(parseRows(of: card)?.first { $0.axis == .doer })
        let wrongSlots = row.options.filter { !$0.isCorrect }.map(\.key).prefix(2)
        try #require(wrongSlots.count == 2)
        #expect(try pair(of: answer(card, picking: [.doer: Set(wrongSlots)]), in: .doer, "كتب") == nil)
    }

    /// A right chip left out, with no wrong one picked: the row is missed but nothing was picked wrongly.
    @Test func aRightChipLeftOutHasNoWord() throws {
        // تَكْتُبُ is she and you (m); she alone misses the row.
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3fs, asking: ParseAxisRule.all)
        #expect(try pair(of: answer(card, picking: [.doer: [.pronounSlot(.p3fs)]]), in: .doer, "كتب") == nil)
    }

    /// يَكْتُبْنَ is the same in every mood's chart, so manṣūb picked for it spells the card's word.
    @Test func aWordSpeltLikeTheCardsHasNoPair() throws {
        #expect(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3fp, in: .mood, [.irabState(.nasb)]) == nil)
    }

    @Test func aRightRowHasNoWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        #expect(try pair(of: answer(card, picking: [.voice: [.voice(.majhul)]]), in: .form, "كتب") == nil)
    }

    @Test func firstPersonPickedForYaktubuIsAktubu() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .person,
                                                [.grammaticalPerson(.first)], asking: ParseAxisRule.allSplittingTheDoer))
        #expect(pair.pickedWord == "أَكْتُبُ")
    }

    @Test func femininePickedForYaktubuIsTaktubu() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .gender,
                                                [.grammaticalGender(.feminine)], asking: ParseAxisRule.allSplittingTheDoer))
        #expect(pair.pickedWord == "تَكْتُبُ")
    }

    @Test func dualPickedForYaktubuIsYaktubani() throws {
        let pair = try #require(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .number,
                                                [.grammaticalNumber(.dual)], asking: ParseAxisRule.allSplittingTheDoer))
        #expect(pair.pickedWord == "يَكْتُبَانِ")
    }

    /// أَكْتُبُ with 3rd picked is he or she, so no one word.
    @Test func thirdPickedForAktubuHasNoWord() throws {
        #expect(try pairPicking("كتب", .i, .mudari, .malum, .raf, .p1s, in: .person,
                                [.grammaticalPerson(.third)], asking: ParseAxisRule.allSplittingTheDoer) == nil)
    }

    // MARK: - Cards

    /// كتب I's present maʿrūf marfūʿ, one word per slot, as the engine writes them.
    private static let yaktubuBySlot: [PronounSlot: String] = [
        .p3ms: "يَكْتُبُ", .p3md: "يَكْتُبَانِ", .p3mp: "يَكْتُبُونَ",
        .p3fs: "تَكْتُبُ", .p3fd: "تَكْتُبَانِ", .p3fp: "يَكْتُبْنَ",
        .p2ms: "تَكْتُبُ", .p2md: "تَكْتُبَانِ", .p2mp: "تَكْتُبُونَ",
        .p2fs: "تَكْتُبِينَ", .p2fd: "تَكْتُبَانِ", .p2fp: "تَكْتُبْنَ",
        .p1s: "أَكْتُبُ", .p1p: "نَكْتُبُ",
    ]

    /// The pair for one row of the card for this cell, that row answered with `picked`
    /// and every other row right.
    private func pairPicking(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                             _ slot: PronounSlot, in axis: ParseAxis, _ picked: Set<OptionKey>,
                             asking rules: [ParseAxisRule] = ParseAxisRule.all) throws -> PickedWordPair? {
        let card = try card(key, form, tense, voice, mood, slot, asking: rules)
        let answer = try answer(card, picking: [axis: picked])
        let judgement = try #require(rowJudgements(of: answer)?.first { $0.axis == axis })
        try #require(!judgement.isCorrect, "the \(axis) row was answered right")
        return try pair(of: answer, in: axis, key)
    }

    private func pair(of answer: Answer, in axis: ParseAxis, _ key: String) throws -> PickedWordPair? {
        answer.pickedWordPair(in: axis, root: try #require(lexicon.root(forKey: key)), conjugation: conjugation)
    }

    /// The card for this cell, asking these rows, from a seeded source.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot, asking rules: [ParseAxisRule]) throws -> Question {
        let root = try #require(lexicon.root(forKey: key))
        let spec = ConjugationSpec(root: root, form: form, shape: try #require(ChartShape(tense: tense, voice: voice, mood: mood)))
        let word = try #require(conjugation.conjugate(spec, slot: slot))
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: rules, about: DrawnWord(conjugationSpec: spec, slot: slot, word: word),
                             in: WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation), using: &random)
    }

    /// The card answered right on every row but those given.
    private func answer(_ card: Question, picking changed: [ParseAxis: Set<OptionKey>]) throws -> Answer {
        let rows = try #require(parseRows(of: card))
        return grade(card, .parse(picked: rightPicks(for: rows).merging(changed) { _, new in new }),
                     answeredAt: Date(timeIntervalSince1970: 0))
    }
}
