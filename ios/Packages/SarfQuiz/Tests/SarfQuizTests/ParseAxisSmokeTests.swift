// The parse rows' assertions from web-prototype/test/smoke.mjs, ported as they are: the doer, voice and iʿrāb rows.
//
// Each check keeps its smoke.mjs message. The JS reads a row's `correct`; here it is `correctKeys`.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Parse rows, as smoke.mjs checks them")
struct ParseAxisSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the JS's `poolOf` makes for this parse plan. Used by: the tests below.
    private func poolOf(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                        verbTypes: Set<VerbType>) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: forms,
                                verbTypes: verbTypes, length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// One row's right chips for the word the service writes in this cell, as
    /// the JS's `voiceCorrect` and `moodCorrect` ask. Used by: the tests below.
    private func correctKeys(_ axis: ParseAxis, in pool: WordPool, _ key: String, _ form: VerbForm, _ tense: Tense,
                             _ voice: Voice, _ mood: Mood?, _ slot: PronounSlot) throws -> [OptionKey] {
        let rule = try #require(ParseAxisRule.all.first { $0.axis == axis })
        let root = try #require(lexicon.root(forKey: key))
        let spec = ConjugationSpec(root: root, form: form, shape: try #require(ChartShape(tense: tense, voice: voice,
                                                                                       mood: mood)))
        let word = try #require(conjugation.conjugate(spec, slot: slot))
        var random = SeededRandomSource(seed: 0)
        return rule.row(for: DrawnWord(conjugationSpec: spec, slot: slot, word: word), in: pool, using: &random)
            .correctKeys
    }

    /// The doer ROW of a parse card must mark every matching pronoun correct, and
    /// its options must carry value keys. The JS reads the rows of the sound-verbs
    /// drill's five cards; here each card is a draw from that drill's pool, meeting
    /// what its live rows need, and its doer row.
    @Test func theDoerRowMarksEveryMatchingPronoun() throws {
        // The sound-verbs drill: sālim and muḍāʿaf (mahmūz is not playable), Form I, past and present, maʿrūf, marfūʿ.
        let drillPool = poolOf(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.i],
                               verbTypes: [.salim, .mudaaf])
        let doerRule = try #require(ParseAxisRule.all.first { $0.axis == .doer })
        let requirements = ParseAxisRule.all.filter { $0.liveRule.isLive(in: drillPool.contents) }
            .compactMap(\.drawRequirement)
        var random = SeededRandomSource(seed: 0)
        var sawMulti = false
        var allConsistent = true
        var drill = 0
        while drill < 40 && !sawMulti {
            for _ in 0..<5 {
                let drawn = try #require(drillPool.draw(meeting: requirements, using: &random))
                let row = doerRule.row(for: drawn, in: drillPool, using: &random)
                let consistent = row.correctKeys.allSatisfy { key in
                    guard case .pronounSlot(let slot) = key else { return false }
                    return conjugation.conjugate(drawn.conjugationSpec, slot: slot) == drawn.word
                }
                let everyOptionIsASlot = row.options.allSatisfy { option in
                    if case .pronounSlot = option.key { return true }
                    return false
                }
                allConsistent = allConsistent && consistent && row.correctKeys.count >= 1 && everyOptionIsASlot
                if row.correctKeys.count > 1 { sawMulti = true }
            }
            drill += 1
        }
        #expect(allConsistent, "every doer correct option really conjugates to the shown word")
        #expect(sawMulti, "multi-answer doer rows occur (identical forms become extra answers)")
    }

    /// Voice questions where both voices render the SAME word must mark BOTH
    /// correct. The muḍāʿaf's idghām swallows the ʿayn vowel (يُمَاسُّ) and the
    /// ajwaf's māḍī drops the ʿayn (خِفْتَ). A sound root keeps its single answer.
    @Test func theVoiceRowMarksBothVoicesOfAWordWrittenAlike() throws {
        let bothVoices = poolOf(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iii],
                                verbTypes: [.salim, .mudaaf, .ajwafWaw, .ajwafYa])
        let voiceCorrect = { (key: String, form: VerbForm, tense: Tense, voice: Voice, mood: Mood?,
                              slot: PronounSlot) throws -> [OptionKey] in
            try correctKeys(.voice, in: bothVoices, key, form, tense, voice, mood, slot)
        }

        let collapsed = [
            try voiceCorrect("مسس", .iii, .mudari, .malum, .raf, .p3ms),
            try voiceCorrect("خوف", .i, .madi, .malum, nil, .p2ms),
            try voiceCorrect("بيع", .i, .madi, .majhul, nil, .p2ms),
        ]
        #expect(collapsed.allSatisfy { $0.count == 2 && $0.contains(.voice(.malum)) && $0.contains(.voice(.majhul)) },
                "a word written alike in both voices marks both voices correct")
        let voiceRule = try #require(ParseAxisRule.all.first { $0.axis == .voice })
        #expect(voiceRule.selectionRule == .many,
                "the voice row is multi-select, so a collapse has somewhere to be said")

        let distinct = [
            try voiceCorrect("نصر", .i, .madi, .malum, nil, .p3ms),
            try voiceCorrect("نصر", .i, .mudari, .majhul, .raf, .p3ms),
        ]
        #expect(distinct.allSatisfy { $0.count == 1 }, "a word whose voices differ keeps exactly one right answer")
        #expect(distinct[0].first == .voice(.malum) && distinct[1].first == .voice(.majhul),
                "and it is the voice the word was drawn in")
    }

    /// The iʿrāb row's mabnī chip. Four cells in ten take no iʿrāb at all.
    @Test func theIrabRowsMabniChip() throws {
        let moodPool = poolOf(tenses: [.madi, .mudari, .amr], voices: [.malum], moods: [.raf, .nasb, .jazm],
                              forms: [.i], verbTypes: [.salim])
        let moodCorrect = { (key: String, tense: Tense, mood: Mood?, slot: PronounSlot) throws -> [OptionKey] in
            try correctKeys(.mood, in: moodPool, key, .i, tense, .malum, mood, slot)
        }
        #expect(try moodCorrect("نصر", .madi, nil, .p3ms) == [.irabState(.mabni)],
                "a māḍī is mabnī — it bears no iʿrāb")
        #expect(try moodCorrect("نصر", .amr, nil, .p2ms) == [.irabState(.mabni)], "an amr is mabnī too")
        #expect(try moodCorrect("نصر", .mudari, .raf, .p3fp) == [.irabState(.mabni)],
                "nūn al-niswa is mabnī even in the muḍāriʿ (SEEGAH_TYPES already said so)")
        #expect(try moodCorrect("نصر", .mudari, .raf, .p3ms) == [.irabState(.raf)],
                "a muʿrab muḍāriʿ in rafʿ answers rafʿ alone")
        // The whole reason the row is multi-select: a dual spells naṣb and jazm identically.
        let dual = try moodCorrect("نصر", .mudari, .nasb, .p3md)
        #expect(dual.contains(.irabState(.nasb)) && dual.contains(.irabState(.jazm)),
                "a dual spells naṣb and jazm alike, so both are correct")

        // The JS offers the chips from the pool alone; here they come with a word, so any word of the pool will do.
        let moodRule = try #require(ParseAxisRule.all.first { $0.axis == .mood })
        var random = SeededRandomSource(seed: 0)
        let anyWord = try #require(moodPool.draw(meeting: [], using: &random))
        let moodRow = moodRule.row(for: anyWord, in: moodPool, using: &random)
        #expect(moodRow.options.contains { $0.key == .irabState(.mabni) },
                "the mabnī chip is always offered — any cell may turn out to take no iʿrāb")
    }
}
