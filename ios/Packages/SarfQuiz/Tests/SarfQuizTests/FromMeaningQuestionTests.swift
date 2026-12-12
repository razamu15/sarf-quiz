// The match-the-meaning maker on words chosen here: its prompt, its options, its sentence, and when it makes none.

import SarfCore
import Testing
@testable import SarfQuiz

// CHOICE: private to this file, so no other builder's tests depend on it.
/// A source that picks the first of every list, except at the positions it is
/// told, where it picks the index given. A pick is one number, so a wrong-option
/// try reads three: its form, its chart and its slot.
///
/// Used by: FromMeaningQuestionTests.
private struct ScriptedPicks: RandomSource {
    /// The number to hand out at each scripted position.
    let script: [Int: UInt64]
    /// How many numbers were handed out.
    private(set) var position = 0

    init(_ script: [Int: UInt64] = [:]) {
        self.script = script
    }

    /// The number that makes `randomElement` pick `index` of `count`: the
    /// middle of that index's share of all 2^64 numbers.
    ///
    /// Used by: the tests below, to script a pick.
    static func picking(_ index: Int, of count: Int) -> UInt64 {
        UInt64((Double(index) + 0.5) / Double(count) * 18_446_744_073_709_551_616.0)
    }

    mutating func next() -> UInt64 {
        defer { position += 1 }
        // 1 picks index 0 of any list without making the standard library draw again.
        return script[position] ?? 1
    }
}

@Suite("The match-the-meaning maker")
struct FromMeaningQuestionTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// A meaning plan on sound verbs in Form I, with these charts.
    ///
    /// Used by: the tests below.
    private func pool(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .fromMeaning, tenses: tenses, voices: voices, moods: moods, forms: [.i],
                                verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// Every chart there is. Used by: the tests below.
    private var everyChart: WordPool {
        pool(tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm])
    }

    /// The word the service writes in this cell, as the maker is handed it.
    ///
    /// Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key))
        let spec = ConjugationSpec(root: root, form: form,
                                   shape: try #require(ChartShape(tense: tense, voice: voice, mood: mood)))
        return DrawnWord(conjugationSpec: spec, slot: slot, word: try #require(conjugation.conjugate(spec, slot: slot)))
    }

    /// The options of a choice question. Used by: the tests below.
    private func options(_ question: Question) throws -> [AnswerOption] {
        guard case .choice(_, let options) = question.response else {
            Issue.record("not a choice response")
            return []
        }
        return options
    }

    // MARK: The question

    /// تُنْصَرَ: the prompt is its reading, the right option is the bare word
    /// with لَنْ beside it, and the sheet reads the prompt's reading.
    @Test func aMansubPassiveIsAskedThroughLan() throws {
        let tunsara = try drawn("نصر", .i, .mudari, .majhul, .nasb, .p3fs)
        var random = SeededRandomSource(seed: 3)
        let question = try #require(fromMeaningQuestion(about: tunsara, in: everyChart, using: &random))
        #expect(question.category == .fromMeaning)
        #expect(question.wordSpec == tunsara.wordSpec)
        #expect(question.prompt == .meaning(reading: "she will not be helped"))
        #expect(question.feedback.readings == ["she will not be helped"])
        let right = try #require(try options(question).first(where: \.isCorrect))
        #expect(right == AnswerOption(key: .word("تُنْصَرَ"), wordSpec: tunsara.wordSpec, isCorrect: true,
                                      governingParticle: "لَنْ"))
    }

    /// The question carries its kind's rule: one pick, and two or three wrong
    /// options.
    @Test func theQuestionCarriesTheMeaningKindsRule() throws {
        var random = SeededRandomSource(seed: 5)
        let question = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .madi, .malum, nil, .p3md), in: everyChart, using: &random))
        guard case .choice(let selectionRule, let options) = question.response else {
            Issue.record("not a choice response")
            return
        }
        #expect(selectionRule == ChoiceRule.fromMeaning.selectionRule)
        #expect(ChoiceRule.fromMeaning.wrongOptionRange.contains(options.count - 1))
    }

    /// A marfūʿ, a māḍī and an amr are not governed, so the right option has no
    /// particle.
    @Test func anUngovernedWordHasNoParticle() throws {
        for word in [try drawn("نصر", .i, .mudari, .malum, .raf, .p3ms),
                     try drawn("نصر", .i, .madi, .majhul, nil, .p3fs),
                     try drawn("نصر", .i, .amr, .malum, nil, .p2ms)] {
            var random = SeededRandomSource(seed: 1)
            let question = try #require(fromMeaningQuestion(about: word, in: everyChart, using: &random))
            #expect(try options(question).first(where: \.isCorrect)?.governingParticle == nil, "\(word.word)")
        }
    }

    // MARK: The facts and notes

    /// A governed muḍāriʿ names its particle and what the particle does.
    @Test func aMansubNamesLanInANote() throws {
        var random = SeededRandomSource(seed: 3)
        let question = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .mudari, .majhul, .nasb, .p3fs), in: everyChart, using: &random))
        expectFeedback(question.feedback, word: "تُنْصَرَ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .majhul, .mansub, .doer("هِيَ", "she"), .feminine, .singular, .thirdPerson],
                       notes: ["As in لَنْ تُنْصَرَ — لَنْ negates the future."])
    }

    /// A majzūm reads "did not", and its note names لَمْ.
    @Test func aMajzumNamesLamInANote() throws {
        var random = SeededRandomSource(seed: 3)
        let question = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .mudari, .malum, .jazm, .p3ms), in: everyChart, using: &random))
        expectFeedback(question.feedback, word: "يَنْصُرْ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .majzum, .doer("هُوَ", "he"), .masculine, .singular, .thirdPerson],
                       notes: ["As in لَمْ يَنْصُرْ — لَمْ negates the past, despite the jussive form."])
    }

    /// A marfūʿ names its mood and no particle.
    @Test func aMarfuHasNoParticleNote() throws {
        var random = SeededRandomSource(seed: 3)
        let question = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .mudari, .malum, .raf, .p2ms), in: everyChart, using: &random))
        expectFeedback(question.feedback, word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .marfu, .doer("أَنْتَ", "you (m)"), .masculine, .singular, .secondPerson])
    }

    /// A māḍī and an amr have no mood to name.
    @Test func aMadiAndAnAmrNameNoMood() throws {
        var random = SeededRandomSource(seed: 3)
        let madi = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .madi, .malum, nil, .p1p), in: everyChart, using: &random))
        expectFeedback(madi.feedback, word: "نَصَرْنَا", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .past, .maruf, .doer("نَحْنُ", "we"), .plural, .firstPerson])
        let amr = try #require(fromMeaningQuestion(
            about: try drawn("نصر", .i, .amr, .malum, nil, .p2fs), in: everyChart, using: &random))
        expectFeedback(amr.feedback, word: "اُنْصُرِي", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .command, .maruf, .doer("أَنْتِ", "you (f)"), .feminine, .singular, .secondPerson])
    }

    // MARK: When it makes none

    /// A word whose root isn't used in its form has no reading, so no question.
    @Test func aWordWithNoReadingMakesNone() throws {
        let nasara = try #require(lexicon.root(forKey: "نصر"))
        #expect(nasara.forms[.ii] == nil)
        let madeUp = DrawnWord(conjugationSpec: ConjugationSpec(root: nasara, form: .ii, shape: .madiMalum),
                               slot: .p3ms, word: "نَصَّرَ")
        var random = SeededRandomSource(seed: 1)
        #expect(fromMeaningQuestion(about: madeUp, in: everyChart, using: &random) == nil)
    }

    /// Every try that finds the drawn word again finds nothing: after 240 tries
    /// of three picks each, it gives up.
    @Test func itGivesUpAfter240Tries() throws {
        let nasara = try drawn("نصر", .i, .madi, .malum, nil, .p3ms)
        var random = ScriptedPicks()
        #expect(fromMeaningQuestion(about: nasara, in: everyChart, using: &random) == nil)
        #expect(random.position == 240 * 3)
    }

    /// One wrong option is too few: نَصَرَا alone beside نَصَرَ makes no question.
    @Test func oneWrongOptionMakesNone() throws {
        let nasara = try drawn("نصر", .i, .madi, .malum, nil, .p3ms)
        // The first try picks Form I, the past active and 3md; every other try finds نَصَرَ again.
        var random = ScriptedPicks([2: ScriptedPicks.picking(1, of: 14)])
        #expect(fromMeaningQuestion(about: nasara, in: everyChart, using: &random) == nil)
    }

    /// Two wrong options are enough: نَصَرَا and نَصَرَتْ beside نَصَرَ.
    @Test func twoWrongOptionsMakeAQuestion() throws {
        let nasara = try drawn("نصر", .i, .madi, .malum, nil, .p3ms)
        var random = ScriptedPicks([2: ScriptedPicks.picking(1, of: 14), 5: ScriptedPicks.picking(3, of: 14)])
        let question = try #require(fromMeaningQuestion(about: nasara, in: everyChart, using: &random))
        #expect(Set(try options(question).map(\.key)) == [.word("نَصَرَ"), .word("نَصَرَا"), .word("نَصَرَتْ")])
    }

    /// It stops looking once it has three wrong options.
    @Test func itStopsAtThreeWrongOptions() throws {
        let nasara = try drawn("نصر", .i, .madi, .malum, nil, .p3ms)
        var random = ScriptedPicks([2: ScriptedPicks.picking(1, of: 14), 5: ScriptedPicks.picking(2, of: 14),
                                    8: ScriptedPicks.picking(3, of: 14), 11: ScriptedPicks.picking(4, of: 14)])
        let question = try #require(fromMeaningQuestion(about: nasara, in: everyChart, using: &random))
        #expect(Set(try options(question).map(\.key))
                == [.word("نَصَرَ"), .word("نَصَرَا"), .word("نَصَرُوا"), .word("نَصَرَتْ")])
        // Three tries of three picks, then the shuffle's three.
        #expect(random.position == 3 * 3 + 3)
    }

    /// A word already offered is not offered again, though another cell writes
    /// it: تَنْصُرُ is both she and you (m).
    @Test func aSecondCellWithTheSameWordIsSkipped() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let marfu = pool(tenses: [.mudari], voices: [.malum], moods: [.raf])
        // Tries 1 to 3 pick you (m), which is تَنْصُرُ again; then he, they two (m) and they (m, 3+).
        var random = ScriptedPicks([2: ScriptedPicks.picking(6, of: 14), 5: ScriptedPicks.picking(6, of: 14),
                                    8: ScriptedPicks.picking(6, of: 14), 11: ScriptedPicks.picking(0, of: 14),
                                    14: ScriptedPicks.picking(1, of: 14), 17: ScriptedPicks.picking(2, of: 14)])
        let question = try #require(fromMeaningQuestion(about: tansuru, in: marfu, using: &random))
        #expect(Set(try options(question).map(\.key))
                == [.word("تَنْصُرُ"), .word("يَنْصُرُ"), .word("يَنْصُرَانِ"), .word("يَنْصُرُونَ")])
    }

    /// A second word with the same reading is not offered: قتل's Forms VI and
    /// VIII both read "he fought one another", so اِقْتَتَلَ is skipped once
    /// تَقَاتَلَ is offered.
    @Test func aSecondWordWithTheSameReadingIsSkipped() throws {
        let qatala = try drawn("قتل", .i, .madi, .malum, nil, .p3ms)
        let past = pool(tenses: [.madi], voices: [.malum], moods: [.raf])
        // قتل's forms are I, II, III, VI, VIII and X. Try 1 picks VI, try 2 VIII,
        // try 3 Form I's they two (m); every other try finds قَتَلَ again.
        var random = ScriptedPicks([0: ScriptedPicks.picking(3, of: 6), 3: ScriptedPicks.picking(4, of: 6),
                                    8: ScriptedPicks.picking(1, of: 14)])
        let question = try #require(fromMeaningQuestion(about: qatala, in: past, using: &random))
        #expect(Set(try options(question).map(\.key)) == [.word("قَتَلَ"), .word("تَقَاتَلَ"), .word("قَتَلَا")])
    }

    /// A wrong option never reads the prompt: asked about تَقَاتَلَ, "he fought
    /// one another", the maker skips اِقْتَتَلَ, which reads the same, so the
    /// question has one right answer.
    @Test func aWrongOptionWithThePromptsReadingIsSkipped() throws {
        let taqatala = try drawn("قتل", .vi, .madi, .malum, nil, .p3ms)
        let past = pool(tenses: [.madi], voices: [.malum], moods: [.raf])
        // قتل's forms are I, II, III, VI, VIII and X. Try 1 picks VIII, try 2
        // Form I's they two (m); every other try finds قَتَلَ.
        var random = ScriptedPicks([0: ScriptedPicks.picking(4, of: 6), 5: ScriptedPicks.picking(1, of: 14)])
        let question = try #require(fromMeaningQuestion(about: taqatala, in: past, using: &random))
        #expect(Set(try options(question).map(\.key)) == [.word("تَقَاتَلَ"), .word("قَتَلَا"), .word("قَتَلَ")])
    }

    // MARK: When it stops

    // The iOS simulator has no exit tests, so this runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A pool with no charts has no cell to offer as a wrong option, so handing
    /// it a word stops the app: a plan with no tenses, and تُنْصَرَ.
    @Test func aPoolWithNoChartsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let lexicon = try LexiconService.load()
            let conjugation = try ConjugationService.load()
            let noCharts = WordPool(plan: QuizPlan(quizType: .fromMeaning, tenses: [], voices: [.malum, .majhul],
                                                   moods: [.raf, .nasb, .jazm], forms: [.i], verbTypes: [.salim],
                                                   derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
                                    lexicon: lexicon, conjugation: conjugation)
            let root = try #require(lexicon.root(forKey: "نصر"))
            let spec = ConjugationSpec(root: root, form: .i,
                                       shape: try #require(ChartShape(tense: .mudari, voice: .majhul, mood: .nasb)))
            let tunsara = DrawnWord(conjugationSpec: spec, slot: .p3fs,
                                    word: try #require(conjugation.conjugate(spec, slot: .p3fs)))
            var random = SeededRandomSource(seed: 1)
            _ = fromMeaningQuestion(about: tunsara, in: noCharts, using: &random)
        }
        #expect(standardError(result).contains("a meaning question needs a root with a form and a pool with a chart"))
    }
    #endif
}
