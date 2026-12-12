// Each parse row asked of one word, typed out: its chips in order and which are right.
//
// Expected values are from web-prototype/js/quiz/parse-axes.js, run on the same words.

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan on sound verbs in forms I, II and X, with these chips.
///
/// Used by: the tests below.
private func soundPlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: [.i, .ii, .x],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// Practice's first-open plan: past and present, maʿrūf, marfūʿ. Used by: the tests below.
private let firstOpen = soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf])
/// Every chart there is. Used by: the tests below.
private let everyChart = soundPlan(
    tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm])
/// The command alone. Used by: the tests below.
private let amrOnly = soundPlan(tenses: [.amr], voices: [.malum], moods: [.raf])
/// The present in rafʿ and naṣb, not jazm. Used by: the tests below.
private let rafAndNasb = soundPlan(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb])
/// Both voices, with verbs whose two voices can be spelt alike: يُمَاسُّ, خِفْتَ.
/// Used by: the tests below.
private let bothVoices = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iii],
    verbTypes: [.salim, .mudaaf, .ajwafWaw, .ajwafYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The present in Forms I and IV, both voices, where يُكْتَبُ is both forms. Used by: the tests below.
private let formsIAndIV = QuizPlan(
    quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The same, in Forms I and II, where nothing is spelt alike. Used by: the tests below.
private let formsIAndII = QuizPlan(
    quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .ii],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The past and the command in Form VI, where تَكَاتَبُوا is both. Used by: the tests below.
private let pastAndCommandVI = QuizPlan(
    quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.vi],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// Form IV's past and present, both voices, rafʿ and naṣb: أُكْتِبَ is both. Used by: the tests below.
private let formIVWithNasb = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb], forms: [.iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The same with rafʿ alone, where it is past alone. Used by: the tests below.
private let formIVRafOnly = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

@Suite("Parse rows for one word")
struct ParseAxisRuleRowTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the walk makes for this plan. Used by: the tests below.
    private func pool(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// This axis's row for the word, from a seeded source. Used by: the tests below.
    private func row(_ axis: ParseAxis, for drawn: DrawnWord, in pool: WordPool, seed: UInt64 = 0) throws -> AxisRow {
        let rule = try #require(ParseAxisRule.all.first { $0.axis == axis })
        var random = SeededRandomSource(seed: seed)
        return rule.row(for: drawn, in: pool, using: &random)
    }

    // MARK: Form

    /// كَتَّبَ is Form II, among the pool's three forms.
    @Test func theFormRowOffersThePoolsForms() throws {
        let kattaba = try drawn("كتب", .ii, .madi, .malum, nil, .p3ms)
        #expect(kattaba.word == "كَتَّبَ")
        let form = try row(.form, for: kattaba, in: pool(everyChart))
        #expect(form.options.map(\.key) == [.form(.i), .form(.ii), .form(.x)])
        #expect(form.correctKeys == [.form(.ii)])
    }

    /// The mazīd drill holds eight forms and offers all eight, II to X in order.
    /// The JS offers them as its walk meets them: II III IV VI VIII X V VII.
    @Test func theMazidDrillsFormRowShowsEveryFormInCaseOrder() throws {
        let mazeed = pool(QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: Set(VerbForm.allCases).subtracting([.i]),
            verbTypes: [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa],
            derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5)))
        let kattaba = try drawn("كتب", .ii, .madi, .malum, nil, .p3ms)
        let form = try row(.form, for: kattaba, in: mazeed)
        #expect(form.options.map(\.key) == [.ii, .iii, .iv, .v, .vi, .vii, .viii, .x].map { OptionKey.form($0) })
        #expect(form.correctKeys == [.form(.ii)])
    }

    /// يُكْتَبُ is Form I's present passive and Form IV's, so both chips are
    /// right, whichever form it was drawn from. The row stays one-pick.
    @Test func aWordWrittenAlikeInTwoFormsIsBothForms() throws {
        let iAndIV = pool(formsIAndIV)
        for form in [VerbForm.i, .iv] {
            let yuktabu = try drawn("كتب", form, .mudari, .majhul, .raf, .p3ms)
            #expect(yuktabu.word == "يُكْتَبُ")
            let row = try row(.form, for: yuktabu, in: iAndIV)
            #expect(row.selectionRule == .one)
            #expect(row.options.map(\.key) == [.form(.i), .form(.iv)])
            #expect(row.correctKeys == [.form(.i), .form(.iv)], "drawn in \(form.name)")
        }
    }

    /// Only a form the card offers counts: with I and II, يُكْتَبُ is Form I alone.
    @Test func onlyAFormTheCardOffersCounts() throws {
        let yuktabu = try drawn("كتب", .i, .mudari, .majhul, .raf, .p3ms)
        #expect(try row(.form, for: yuktabu, in: pool(formsIAndII)).correctKeys == [.form(.i)])
    }

    /// A word spelt differently in the other form keeps its own: يَكْتُبُ is
    /// يُكْتِبُ in Form IV. And نصر has no Form IV, so يُنْصَرُ is Form I alone.
    @Test func aWordSpeltDifferentlyInTheOtherFormKeepsItsOwn() throws {
        let iAndIV = pool(formsIAndIV)
        let yaktubu = try drawn("كتب", .i, .mudari, .malum, .raf, .p3ms)
        #expect(try row(.form, for: yaktubu, in: iAndIV).correctKeys == [.form(.i)])
        let yunsaru = try drawn("نصر", .i, .mudari, .majhul, .raf, .p3ms)
        #expect(try row(.form, for: yunsaru, in: iAndIV).correctKeys == [.form(.i)])
    }

    // MARK: Tense

    /// Each pool offers the tenses it holds, and the word's own is right.
    @Test func theTenseRowOffersThePoolsTenses() throws {
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let everyTense = try row(.tense, for: taNsuru, in: pool(everyChart))
        #expect(everyTense.options.map(\.key) == [.tense(.madi), .tense(.mudari), .tense(.amr)])
        #expect(everyTense.correctKeys == [.tense(.mudari)])

        let nasara = try drawn("نصر", .i, .madi, .malum, nil, .p3ms)
        let twoTenses = try row(.tense, for: nasara, in: pool(firstOpen))
        #expect(twoTenses.options.map(\.key) == [.tense(.madi), .tense(.mudari)])
        #expect(twoTenses.correctKeys == [.tense(.madi)])

        let unsur = try drawn("نصر", .i, .amr, .malum, nil, .p2ms)
        let oneTense = try row(.tense, for: unsur, in: pool(amrOnly))
        #expect(oneTense.options.map(\.key) == [.tense(.amr)])
        #expect(oneTense.correctKeys == [.tense(.amr)])
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ, so both chips are right,
    /// whichever it was drawn as, and the row stays one-pick. تَكَاتَبَ is spelt
    /// differently in the command, so it keeps its own.
    @Test func aWordWrittenAlikeInTwoTensesIsBothTenses() throws {
        let both = pool(pastAndCommandVI)
        for (tense, slot) in [(Tense.madi, PronounSlot.p3mp), (.amr, .p2mp)] {
            let row = try row(.tense, for: try drawn("كتب", .vi, tense, .malum, nil, slot), in: both)
            #expect(row.selectionRule == .one)
            #expect(row.correctKeys == [.tense(.madi), .tense(.amr)], "drawn as \(tense)")
        }
        let takataba = try drawn("كتب", .vi, .madi, .malum, nil, .p3ms)
        #expect(try row(.tense, for: takataba, in: both).correctKeys == [.tense(.madi)])
    }

    /// Only a chart the card offers counts, whatever its voice or mood: أُكْتِبَ,
    /// past passive هُوَ, is the present active manṣūb أَنَا, so it is both tenses
    /// where naṣb is in, and past alone where it isn't.
    @Test func anotherTenseCountsInAnyChartThePoolHolds() throws {
        let ukItiba = try drawn("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(ukItiba.word == "أُكْتِبَ")
        #expect(try row(.tense, for: ukItiba, in: pool(formIVWithNasb)).correctKeys == [.tense(.madi), .tense(.mudari)])
        #expect(try row(.tense, for: ukItiba, in: pool(formIVRafOnly)).correctKeys == [.tense(.madi)])
    }

    // MARK: Iʿrāb

    /// The pool's moods, then mabnī, which is always offered. A pool of commands
    /// has no mood, so it offers mabnī alone.
    @Test func theIrabRowOffersThePoolsMoodsThenMabni() throws {
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(try row(.mood, for: taNsuru, in: pool(everyChart)).options.map(\.key)
            == [.irabState(.raf), .irabState(.nasb), .irabState(.jazm), .irabState(.mabni)])
        #expect(try row(.mood, for: taNsuru, in: pool(firstOpen)).options.map(\.key)
            == [.irabState(.raf), .irabState(.mabni)])
        let unsur = try drawn("نصر", .i, .amr, .malum, nil, .p2ms)
        #expect(try row(.mood, for: unsur, in: pool(amrOnly)).options.map(\.key) == [.irabState(.mabni)])
    }

    /// A muʿrab word is right in every mood that spells it: تَنْصُرُ in rafʿ alone,
    /// تَنْصُرَا and تَنْصُرِي in naṣb and jazm both.
    @Test func aMurabWordIsEveryMoodThatSpellsIt() throws {
        let every = pool(everyChart)
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(try row(.mood, for: taNsuru, in: every).correctKeys == [.irabState(.raf)])
        let taNsura = try drawn("نصر", .i, .mudari, .malum, .jazm, .p2md)
        #expect(taNsura.word == "تَنْصُرَا")
        #expect(try row(.mood, for: taNsura, in: every).correctKeys == [.irabState(.nasb), .irabState(.jazm)])
        let taNsuri = try drawn("نصر", .i, .mudari, .malum, .nasb, .p2fs)
        #expect(taNsuri.word == "تَنْصُرِي")
        #expect(try row(.mood, for: taNsuri, in: every).correctKeys == [.irabState(.nasb), .irabState(.jazm)])
    }

    /// In a quiz of rafʿ and naṣb, يَنْصُرَا is manṣūb only: jazm spells it too,
    /// but jazm is not in the pool.
    @Test func onlyThePoolsMoodsCanBeRight() throws {
        let yaNsura = try drawn("نصر", .i, .mudari, .malum, .nasb, .p3md)
        #expect(yaNsura.word == "يَنْصُرَا")
        let mood = try row(.mood, for: yaNsura, in: pool(rafAndNasb))
        #expect(mood.options.map(\.key) == [.irabState(.raf), .irabState(.nasb), .irabState(.mabni)])
        #expect(mood.correctKeys == [.irabState(.nasb)])
    }

    /// كَتَّبَ, اُنْصُرْ and يُنْصَرْنَ take no iʿrāb.
    @Test func aMadiAnAmrAndNunAlNiswaAreMabni() throws {
        let every = pool(everyChart)
        for word in [
            try drawn("كتب", .ii, .madi, .malum, nil, .p3ms),
            try drawn("نصر", .i, .amr, .malum, nil, .p2ms),
            try drawn("نصر", .i, .mudari, .majhul, .jazm, .p3fp),
        ] {
            #expect(try row(.mood, for: word, in: every).correctKeys == [.irabState(.mabni)], "\(word.word)")
        }
    }

    // MARK: Voice

    /// The pool's voices, in case order.
    @Test func theVoiceRowOffersThePoolsVoices() throws {
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(try row(.voice, for: taNsuru, in: pool(everyChart)).options.map(\.key)
            == [.voice(.malum), .voice(.majhul)])
        #expect(try row(.voice, for: taNsuru, in: pool(firstOpen)).options.map(\.key) == [.voice(.malum)])
    }

    /// Every voice that spells the word is right: خِفْتَ and يُمَاسُّ are both.
    /// نُصِرَ is majhūl only, and خَرَجَ, with no passive, maʿrūf only.
    @Test func everyVoiceThatSpellsTheWordIsRight() throws {
        let both = pool(bothVoices)
        let cases: [(DrawnWord, [OptionKey])] = [
            (try drawn("خوف", .i, .madi, .malum, nil, .p2ms), [.voice(.malum), .voice(.majhul)]),
            (try drawn("مسس", .iii, .mudari, .malum, .raf, .p3ms), [.voice(.malum), .voice(.majhul)]),
            (try drawn("نصر", .i, .madi, .majhul, nil, .p3ms), [.voice(.majhul)]),
            (try drawn("خرج", .i, .madi, .malum, nil, .p3ms), [.voice(.malum)]),
        ]
        for (word, right) in cases {
            let voice = try row(.voice, for: word, in: both)
            #expect(voice.options.map(\.key) == [.voice(.malum), .voice(.majhul)], "\(word.word)")
            #expect(voice.correctKeys == right, "\(word.word)")
        }
    }

    /// In a pool with no majhūl, خِفْتَ is offered maʿrūf alone, and only that is
    /// right. The JS also lists majhūl as right there, a chip it doesn't offer.
    /// Such a pool retires the Voice row, so it is never asked.
    @Test func aVoiceThePoolLacksIsNotRight() throws {
        let malumOnly = pool(QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
            verbTypes: [.ajwafWaw, .ajwafYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
        let khifta = try drawn("خوف", .i, .madi, .malum, nil, .p2ms)
        #expect(khifta.word == "خِفْتَ")
        let voice = try row(.voice, for: khifta, in: malumOnly)
        #expect(voice.options.map(\.key) == [.voice(.malum)])
        #expect(voice.correctKeys == [.voice(.malum)])
    }

    /// اُنْصُرْ is maʿrūf only: there is no passive command.
    @Test func aCommandIsMalumOnly() throws {
        let unsur = try drawn("نصر", .i, .amr, .malum, nil, .p2ms)
        #expect(try row(.voice, for: unsur, in: pool(everyChart)).correctKeys == [.voice(.malum)])
    }

    // MARK: Doer

    /// تَنْصُرُ is she and you (m); تَنْصُرَا is they two (f), you two (m) and
    /// you two (f); اُنْصُرْ is you (m) alone.
    @Test func theDoersRightChipsAreTheSlotsSpeltLikeTheWord() throws {
        let every = pool(everyChart)
        let cases: [(DrawnWord, Set<PronounSlot>)] = [
            (try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs), [.p3fs, .p2ms]),
            (try drawn("نصر", .i, .mudari, .malum, .jazm, .p2md), [.p3fd, .p2md, .p2fd]),
            (try drawn("نصر", .i, .amr, .malum, nil, .p2ms), [.p2ms]),
        ]
        for (word, right) in cases {
            for seed in UInt64(0)..<10 {
                let doer = try row(.doer, for: word, in: every, seed: seed)
                #expect(Set(doer.correctKeys) == Set(right.map { OptionKey.pronounSlot($0) }), "\(word.word)")
            }
        }
    }

    /// The doer row names every tense's pronoun: تَكَاتَبُوا is هُمْ and أَنْتُمْ,
    /// whichever it was drawn as, and أُكْتِبَ is هُوَ and أَنَا. Drawn as the
    /// command, the row offers هُمْ, which the command has no cell for.
    @Test func theDoerRowNamesEveryTensesPronoun() throws {
        let cases: [(DrawnWord, WordPool, Set<PronounSlot>)] = [
            (try drawn("كتب", .vi, .madi, .malum, nil, .p3mp), pool(pastAndCommandVI), [.p3mp, .p2mp]),
            (try drawn("كتب", .vi, .amr, .malum, nil, .p2mp), pool(pastAndCommandVI), [.p2mp, .p3mp]),
            (try drawn("كتب", .iv, .madi, .majhul, nil, .p3ms), pool(formIVWithNasb), [.p3ms, .p1s]),
        ]
        for (word, wordPool, right) in cases {
            for seed in UInt64(0)..<10 {
                let doer = try row(.doer, for: word, in: wordPool, seed: seed)
                #expect(Set(doer.correctKeys) == Set(right.map { OptionKey.pronounSlot($0) }), "\(word.word)")
                #expect(doer.options.count == 4, "\(word.word)")
            }
        }
    }

    /// The right chips and enough others to make four: two others for تَنْصُرُ,
    /// three for يَنْصُرُ, one for تَنْصُرَا.
    @Test func theDoerRowMakesFour() throws {
        let every = pool(everyChart)
        let cases: [(DrawnWord, wrong: Int)] = [
            (try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs), 2),
            (try drawn("نصر", .i, .mudari, .malum, .raf, .p3ms), 3),
            (try drawn("نصر", .i, .mudari, .malum, .jazm, .p2md), 1),
        ]
        for (word, wrong) in cases {
            for seed in UInt64(0)..<10 {
                let doer = try row(.doer, for: word, in: every, seed: seed)
                #expect(doer.options.count == 4, "\(word.word)")
                #expect(doer.options.filter { !$0.isCorrect }.count == wrong, "\(word.word)")
            }
        }
    }

    /// يَنْصُرُ's wrong chips are drawn from all thirteen other slots, and the
    /// chips come in a different order from one seed to another.
    @Test func theDoerRowSamplesAndShuffles() throws {
        let every = pool(everyChart)
        let yaNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3ms)
        var wrongSlotsSeen = Set<OptionKey>()
        var firstChipsSeen = Set<OptionKey>()
        for seed in UInt64(0)..<200 {
            let doer = try row(.doer, for: yaNsuru, in: every, seed: seed)
            wrongSlotsSeen.formUnion(doer.options.filter { !$0.isCorrect }.map(\.key))
            firstChipsSeen.insert(try #require(doer.options.first).key)
        }
        #expect(wrongSlotsSeen == Set(PronounSlot.allCases.filter { $0 != .p3ms }.map { OptionKey.pronounSlot($0) }))
        // The right chip is not always first.
        #expect(firstChipsSeen.count > 1)
    }

    /// The same seed gives the same row, chips in the same order.
    @Test func aSeededDoerRowIsTheSameTwice() throws {
        let every = pool(everyChart)
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        for seed in UInt64(0)..<20 {
            let first = try row(.doer, for: taNsuru, in: every, seed: seed)
            #expect(try row(.doer, for: taNsuru, in: every, seed: seed) == first)
        }
    }

    // MARK: Every row

    /// A row is asked the way its rule says: its axis, one pick or many.
    @Test func aRowKeepsItsRulesAxisAndSelectionRule() throws {
        let taNsuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let every = pool(everyChart)
        for rule in ParseAxisRule.all {
            var random = SeededRandomSource(seed: 3)
            let row = rule.row(for: taNsuru, in: every, using: &random)
            #expect(row.axis == rule.axis)
            #expect(row.selectionRule == rule.selectionRule)
        }
    }

    // The iOS simulator has no exit tests, so this one runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A parse row asked of derived nouns is a mistake in the code, so it stops.
    @Test func aRowStopsInADerivedNounPool() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let lexicon = try LexiconService.load()
            let conjugation = try ConjugationService.load()
            let plan = QuizPlan(quizType: .derived, tenses: [.madi], voices: [.malum], moods: [], forms: [.i],
                                verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
            let derived = WordPool(
                plan: plan, candidates: [],
                contents: .derivedNouns(DerivedNounSummary(count: 0, derivedNounTypes: [], forms: [])),
                conjugation: conjugation)
            let nasr = try #require(lexicon.root(forKey: "نصر"))
            let nasara = DrawnWord(conjugationSpec: ConjugationSpec(root: nasr, form: .i, shape: .madiMalum),
                                   slot: .p3ms, word: "نَصَرَ")
            var random = SeededRandomSource(seed: 0)
            _ = ParseAxisRule.all[0].row(for: nasara, in: derived, using: &random)
        }
        let standardError = String(decoding: result?.standardErrorContent ?? [], as: UTF8.self)
        #expect(standardError.contains("the form row was asked of a pool of derived nouns"))
    }
    #endif
}
