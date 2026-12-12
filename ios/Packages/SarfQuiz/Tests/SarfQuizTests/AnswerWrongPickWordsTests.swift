// What a missed row's wrong pick makes of the card's word, on real cards through the real conjugation service: a word, a made-up word in an unlisted form, or no word and why.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("What a missed row's wrong pick makes of the card's word")
struct AnswerWrongPickWordsTests {
    /// The app's own word list, and a pool of every chart of its sound verbs in every form
    /// with one, so every row offers every chip. Made once for the suite: it is large.
    private static let shared = Result {
        let lexicon = try LexiconService.load(.importedLexicon)
        let pool = WordPool(
            plan: QuizPlan(
                quizType: .identify, tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases),
                forms: Set(VerbForm.allCases.filter { $0 != .ix }), verbTypes: [.salim],
                derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
            lexicon: lexicon, conjugation: try ConjugationService.load(for: .importedLexicon))
        return (pool: pool, lexicon: lexicon)
    }

    private let pool: WordPool
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        (pool, lexicon) = try Self.shared.get()
        conjugation = pool.conjugation
    }

    @Test func voiceMaʿrūfPickedForYuktabuIsYaktubu() throws {
        let pair = try made(words("كتب", .i, .mudari, .majhul, .raf, .p3ms, in: .voice, .voice(.malum))).pair
        #expect(pair.pickedWord == "يَكْتُبُ")
        #expect(pair.cardWord == "يُكْتَبُ")
        #expect(pair.pickedWordDiffering == [0, 2])
        #expect(pair.cardWordDiffering == [0, 2])
    }

    @Test func iʿrābManṣūbPickedForYaktubuIsYaktuba() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .mood, .irabState(.nasb))).pair
        #expect(pair.pickedWord == "يَكْتُبَ")
        #expect(pair.cardWord == "يَكْتُبُ")
        #expect(pair.pickedWordDiffering == [3])
    }

    // MARK: The Iʿrāb row

    /// A state picked is read behind the particle that forces it, and so is the card's
    /// word when manṣūb or majzūm is its one right state.
    @Test func theIʿrābRowsWordsCarryTheirParticles() throws {
        let nasb = try words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .mood, .irabState(.nasb))
        #expect(try made(nasb).particle == .lan)
        #expect(nasb.cardWordAfter == nil)
        let jazm = try words("كتب", .i, .mudari, .malum, .nasb, .p3ms, in: .mood, .irabState(.jazm))
        #expect(try made(jazm).pair.pickedWord == "يَكْتُبْ")
        #expect(try made(jazm).particle == .lam)
        #expect(jazm.cardWord == "يَكْتُبَ")
        #expect(jazm.cardWordAfter == .lan)
        let raf = try words("كتب", .i, .mudari, .malum, .jazm, .p3ms, in: .mood, .irabState(.raf))
        #expect(try made(raf).particle == nil)
        #expect(raf.cardWordAfter == .lam)
    }

    /// يَكْتُبُوا is manṣūb and majzūm, so neither particle goes before it.
    @Test func aWordRightForTwoStatesIsShownBare() throws {
        let raf = try words("كتب", .i, .mudari, .malum, .nasb, .p3mp, in: .mood, .irabState(.raf))
        #expect(try made(raf).pair.pickedWord == "يَكْتُبُونَ")
        #expect(raf.cardWord == "يَكْتُبُوا")
        #expect(raf.cardWordAfter == nil)
    }

    /// Only the Iʿrāb row's words carry a particle: لَنْ يَكْتُبَ with majhūl picked is يُكْتَبَ alone.
    @Test func noOtherRowsWordCarriesAParticle() throws {
        let voice = try words("كتب", .i, .mudari, .malum, .nasb, .p3ms, in: .voice, .voice(.majhul))
        #expect(try made(voice).pair.pickedWord == "يُكْتَبَ")
        #expect(try made(voice).particle == nil)
        #expect(voice.cardWordAfter == nil)
    }

    @Test func mabnīPickedForAMuʿrabPresentSaysItIsMuʿrab() throws {
        let mabni = try words("كتب", .i, .mudari, .malum, .nasb, .p3ms, in: .mood, .irabState(.mabni))
        #expect(mabni.pickedWord == .noWord(.presentIsMurab))
        #expect(mabni.cardWord == "يَكْتُبَ")
        #expect(mabni.cardWordAfter == .lan)
    }

    @Test func aStatePickedForAPastOrACommandSaysItHasNoIʿrāb() throws {
        #expect(try words("كتب", .i, .madi, .malum, nil, .p3ms, in: .mood, .irabState(.raf)).pickedWord
                == .noWord(.pastHasNoIrab))
        #expect(try words("كتب", .i, .amr, .malum, nil, .p2ms, in: .mood, .irabState(.jazm)).pickedWord
                == .noWord(.commandHasNoIrab))
    }

    /// يَكْتُبْنَ is the same in every mood's chart.
    @Test func aStatePickedForHunnaSaysTheWordNeverChanges() throws {
        #expect(try words("كتب", .i, .mudari, .malum, .raf, .p3fp, in: .mood, .irabState(.nasb)).pickedWord
                == .noWord(.sameWordInEveryMood(.p3fp)))
        #expect(try words("كتب", .i, .mudari, .malum, .raf, .p2fp, in: .mood, .irabState(.raf)).pickedWord
                == .noWord(.sameWordInEveryMood(.p2fp)))
    }

    // MARK: The doer's pronoun

    @Test func aDoerPickedForYaktubuIsThatPronounsWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        let row = try #require(parseRows(of: card)?.first { $0.axis == .doer })
        let wrongSlot = try #require(row.options.first { !$0.isCorrect }?.key)
        let pair = try made(try #require(try words(of: answer(card, picking: [.doer: [wrongSlot]]), in: .doer, "كتب"))).pair
        guard case .pronounSlot(let slot) = wrongSlot else { Issue.record("a doer chip is a slot"); return }
        #expect(pair.pickedWord == Self.yaktubuBySlot[slot])
        #expect(pair.cardWord == "يَكْتُبُ")
    }

    // MARK: The Tense row

    @Test func pastPickedForYaktubuIsKataba() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .tense, .tense(.madi))).pair
        #expect(pair.pickedWord == "كَتَبَ")
        #expect(pair.cardWordDiffering == [0, 1, 2, 3])
    }

    /// The present picked for a past or a command is the marfūʿ one, in the word's own
    /// voice, with no particle.
    @Test func presentPickedForAPastOrACommandIsTheMarfūʿPresent() throws {
        for (key, form, tense, voice, slot, present) in [
            ("نصر", VerbForm.i, Tense.madi, Voice.malum, PronounSlot.p3fs, "تَنْصُرُ"),
            ("نول", .ii, .madi, .malum, .p3fp, "يُنَوِّلْنَ"),
            ("كتب", .i, .madi, .majhul, .p3ms, "يُكْتَبُ"),
            ("كتب", .i, .amr, .malum, .p2fs, "تَكْتُبِينَ"),
        ] {
            let picked = try made(words(key, form, tense, voice, nil, slot, in: .tense, .tense(.mudari)))
            #expect(picked.pair.pickedWord == present)
            #expect(picked.particle == nil)
        }
    }

    @Test func commandPickedForTaktubuAsYouIsUktub() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p2ms, in: .tense, .tense(.amr))).pair
        #expect(pair.pickedWord == "اُكْتُبْ")
    }

    /// The command has only "you", and only a maʿrūf.
    @Test func aCommandThatCannotBeSaysWhy() throws {
        let nawwalna = try words("نول", .ii, .madi, .malum, nil, .p3fp, in: .tense, .tense(.amr))
        #expect(nawwalna.pickedWord == .noWord(.noCommandForPronoun(.p3fp)))
        #expect(nawwalna.cardWord == "نَوَّلْنَ")
        #expect(try words("كتب", .i, .mudari, .majhul, .raf, .p2ms, in: .tense, .tense(.amr)).pickedWord
                == .noWord(.commandHasNoMajhul))
    }

    // MARK: The Form row

    @Test func aFormTheVerbIsListedInIsItsWord() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .form, .form(.ii))).pair
        #expect(pair.pickedWord == "يُكَتِّبُ")
    }

    /// دلو isn't listed in Form III: its word there is made from the pattern, and says so.
    @Test func aFormTheVerbIsNotListedInIsAMadeUpWord() throws {
        let words = try words("دلو", .ii, .mudari, .majhul, .raf, .p3ms, in: .form, .form(.iii))
        guard case .asIfInUnlistedForm(let pair, let form) = words.pickedWord else {
            Issue.record("not a made-up word: \(words.pickedWord)")
            return
        }
        #expect(form == .iii)
        #expect(pair.pickedWord == "يُدَالَى")
        #expect(pair.cardWord == "يُدَلَّى")
        #expect(!pair.pickedWordDiffering.isEmpty && !pair.cardWordDiffering.isEmpty)
    }

    /// No Form I without its bāb, and no Form VII of a majhūl word.
    @Test func anUnlistedFormThatCannotBeMadeSaysItIsNotListed() throws {
        #expect(try words("رتب", .ii, .mudari, .malum, .raf, .p3ms, in: .form, .form(.i)).pickedWord
                == .noWord(.formNotListed(.i)))
        #expect(try words("دلو", .ii, .mudari, .majhul, .raf, .p3ms, in: .form, .form(.vii)).pickedWord
                == .noWord(.formNotListed(.vii)))
    }

    /// Form IV would write يُنْصَرُ as Form I does, and نصر isn't listed in it.
    @Test func anUnlistedFormSpeltLikeTheCardSaysSo() throws {
        #expect(try words("نصر", .i, .mudari, .majhul, .raf, .p3ms, in: .form, .form(.iv)).pickedWord
                == .noWord(.unlistedFormSpeltTheSame(.iv)))
    }

    /// اِزْدَهَرَ: the tāʾ changes after zāy, which the engine doesn't write yet.
    @Test func aListedFormTheEngineDoesNotWriteSaysSo() throws {
        #expect(try words("زهر", .iv, .madi, .malum, nil, .p3ms, in: .form, .form(.viii)).pickedWord
                == .noWord(.notWrittenByTheEngine))
    }

    // MARK: The Voice row

    @Test func majhūlPickedForACommandSaysItHasNone() throws {
        #expect(try words("كتب", .i, .amr, .malum, nil, .p2ms, in: .voice, .voice(.majhul)).pickedWord
                == .noWord(.commandHasNoMajhul))
    }

    /// خرج takes an object in Form II and not in Form I.
    @Test func majhūlOfAVerbWithNoObjectSaysSo() throws {
        #expect(try words("خرج", .i, .madi, .malum, nil, .p3ms, in: .voice, .voice(.majhul)).pickedWord
                == .noWord(.noMajhulInForm(.i)))
        #expect(try words("خرج", .ii, .madi, .majhul, nil, .p3ms, in: .form, .form(.i)).pickedWord
                == .noWord(.noMajhulInForm(.i)))
    }

    // MARK: A word spelt like the card's

    /// A pick whose word is the card's own spelling makes no pair: يَكْتُبُوا is majzūm as it is manṣūb.
    @Test func aWordSpeltLikeTheCardsSaysSo() throws {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
        #expect(PickedWord.picking(.irabState(.jazm), inPlaceOf: "يَكْتُبُوا", form: .i, shape: shape, slot: .p3mp,
                                   root: try root("كتب"), conjugation: conjugation) == .noWord(.speltTheSame))
    }

    // MARK: No one wrong pick

    @Test func twoWrongChipsHaveNoWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        let row = try #require(parseRows(of: card)?.first { $0.axis == .doer })
        let wrongSlots = row.options.filter { !$0.isCorrect }.map(\.key).prefix(2)
        try #require(wrongSlots.count == 2)
        #expect(try words(of: answer(card, picking: [.doer: Set(wrongSlots)]), in: .doer, "كتب") == nil)
    }

    /// A right chip left out, with no wrong one picked: the row is missed but nothing was picked wrongly.
    @Test func aRightChipLeftOutHasNoWord() throws {
        // تَكْتُبُ is she and you (m); she alone misses the row.
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3fs, asking: ParseAxisRule.all)
        #expect(try words(of: answer(card, picking: [.doer: [.pronounSlot(.p3fs)]]), in: .doer, "كتب") == nil)
    }

    @Test func aRightRowHasNoWord() throws {
        let card = try card("كتب", .i, .mudari, .malum, .raf, .p3ms, asking: ParseAxisRule.all)
        #expect(try words(of: answer(card, picking: [.voice: [.voice(.majhul)]]), in: .form, "كتب") == nil)
    }

    // MARK: The Gender, Person and Number rows

    @Test func firstPersonPickedForYaktubuIsAktubu() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .person, .grammaticalPerson(.first), asking: ParseAxisRule.allSplittingTheDoer)).pair
        #expect(pair.pickedWord == "أَكْتُبُ")
    }

    @Test func femininePickedForYaktubuIsTaktubu() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .gender, .grammaticalGender(.feminine), asking: ParseAxisRule.allSplittingTheDoer)).pair
        #expect(pair.pickedWord == "تَكْتُبُ")
    }

    @Test func dualPickedForYaktubuIsYaktubani() throws {
        let pair = try made(words("كتب", .i, .mudari, .malum, .raf, .p3ms, in: .number, .grammaticalNumber(.dual), asking: ParseAxisRule.allSplittingTheDoer)).pair
        #expect(pair.pickedWord == "يَكْتُبَانِ")
    }

    /// أَكْتُبُ with 3rd picked is he or she, so no one word.
    @Test func aPersonThatFitsTwoPronounsNamesThem() throws {
        #expect(try words("كتب", .i, .mudari, .malum, .raf, .p1s, in: .person, .grammaticalPerson(.third),
                          asking: ParseAxisRule.allSplittingTheDoer).pickedWord
                == .noWord(.severalPronouns([.p3ms, .p3fs])))
    }

    /// No pronoun is both 1st person and dual, whichever of the two was picked.
    @Test func thereIsNoFirstPersonDual() throws {
        #expect(try words("كتب", .i, .mudari, .malum, .raf, .p3md, in: .person, .grammaticalPerson(.first),
                          asking: ParseAxisRule.allSplittingTheDoer).pickedWord == .noWord(.noFirstPersonDual))
        #expect(try words("كتب", .i, .mudari, .malum, .raf, .p1s, in: .number, .grammaticalNumber(.dual),
                          asking: ParseAxisRule.allSplittingTheDoer).pickedWord == .noWord(.noFirstPersonDual))
    }

    /// A command is only said to "you".
    @Test func aPersonPickedForACommandSaysItIsOnlyForYou() throws {
        #expect(try words("كتب", .i, .amr, .malum, nil, .p2ms, in: .person, .grammaticalPerson(.third),
                          asking: ParseAxisRule.allSplittingTheDoer).pickedWord == .noWord(.noCommandForPerson(.third)))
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

    /// What one wrong pick on one row of the card for this cell makes, every other row right.
    private func words(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot, in axis: ParseAxis, _ picked: OptionKey,
                       asking rules: [ParseAxisRule] = ParseAxisRule.all) throws -> WrongPickWords {
        let card = try card(key, form, tense, voice, mood, slot, asking: rules)
        let answer = try answer(card, picking: [axis: [picked]])
        let judgement = try #require(rowJudgements(of: answer)?.first { $0.axis == axis })
        try #require(!judgement.isCorrect, "the \(axis) row was answered right")
        return try #require(try words(of: answer, in: axis, key))
    }

    private func words(of answer: Answer, in axis: ParseAxis, _ key: String) throws -> WrongPickWords? {
        answer.wrongPickWords(in: axis, root: try root(key), conjugation: conjugation)
    }

    /// The word a pick made, with its particle; stops the test when it made none.
    private func made(_ words: WrongPickWords) throws -> (pair: PickedWordPair, particle: GoverningParticle?) {
        guard case .word(let pair, after: let particle) = words.pickedWord else {
            Issue.record("not a word of the verb: \(words.pickedWord)")
            throw CancellationError()
        }
        #expect(pair.cardWord == words.cardWord)
        return (pair, particle)
    }

    private func root(_ key: String) throws -> Root {
        try #require(lexicon.root(forKey: key))
    }

    /// The card for this cell, asking these rows, from a seeded source.
    private func card(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot, asking rules: [ParseAxisRule]) throws -> Question {
        let root = try root(key)
        let spec = ConjugationSpec(root: root, form: form, shape: try #require(ChartShape(tense: tense, voice: voice, mood: mood)))
        let word = try #require(conjugation.conjugate(spec, slot: slot))
        var random = SeededRandomSource(seed: 0)
        return parseQuestion(asking: rules, about: DrawnWord(conjugationSpec: spec, slot: slot, word: word),
                             in: pool, using: &random)
    }

    /// The card answered right on every row but those given.
    private func answer(_ card: Question, picking changed: [ParseAxis: Set<OptionKey>]) throws -> Answer {
        let rows = try #require(parseRows(of: card))
        return grade(card, .parse(picked: rightPicks(for: rows).merging(changed) { _, new in new }),
                     answeredAt: Date(timeIntervalSince1970: 0))
    }
}
