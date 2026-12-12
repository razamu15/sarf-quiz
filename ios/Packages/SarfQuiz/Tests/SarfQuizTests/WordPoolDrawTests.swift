// The draw: a real cell of the pool, meeting every requirement it was asked for, the same for the same seed.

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

/// Practice's first-open plan: past and present active marfūʿ. Used by: the tests below.
private let firstOpen = soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf])
/// The first-open plan with majhūl ticked. Used by: the tests below.
private let withMajhul = soundPlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf])
/// Every chart there is. Used by: the tests below.
private let everyChart = soundPlan(
    tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm])
/// The command alone. Used by: the tests below.
private let amrOnly = soundPlan(tenses: [.amr], voices: [.malum], moods: [.raf])

@Suite("Drawing from a pool")
struct WordPoolDrawTests {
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

    /// The app's own source draws a real word.
    @Test func theAppsSourceDrawsARealWord() throws {
        var random = SystemRandomNumberGenerator()
        let drawn = try #require(pool(firstOpen).draw(meeting: [], using: &random))
        #expect(conjugation.conjugate(drawn.conjugationSpec, slot: drawn.slot) == drawn.word)
    }

    /// The same seed draws the same word, on every run.
    @Test func aSeededDrawGivesTheSameWordTwice() throws {
        let pool = pool(everyChart)
        for seed in UInt64(0)..<20 {
            var first = SeededRandomSource(seed: seed)
            var second = SeededRandomSource(seed: seed)
            let requirements: [DrawRequirement] = [.oppositeVoiceExists, .anotherSlotIsSpeltDifferently]
            let drawn = try #require(pool.draw(meeting: requirements, using: &first))
            #expect(pool.draw(meeting: requirements, using: &second) == drawn)
        }
    }

    /// Every drawn word is a cell of the pool: one of its verbs, in one of its
    /// charts, a slot of that chart's tense, and the word the service writes there.
    @Test func everyDrawnWordIsARealCellOfThePool() throws {
        for plan in [firstOpen, withMajhul, everyChart, amrOnly] {
            let pool = pool(plan)
            var random = SeededRandomSource(seed: 1)
            for _ in 0..<200 {
                let drawn = try #require(pool.draw(meeting: [], using: &random))
                let spec = drawn.conjugationSpec
                #expect(pool.candidates.contains { $0.root == spec.root && $0.form == spec.form })
                #expect(pool.charts.contains(spec.shape))
                #expect(spec.tense.slots.contains(drawn.slot))
                #expect(conjugation.conjugate(spec, slot: drawn.slot) == drawn.word)
            }
        }
    }

    /// Every drawn word meets every requirement it was asked for, checked here
    /// without the requirement's own code: a maʿlūm word's verb has a passive,
    /// and its chart writes another word in some slot.
    @Test func everyDrawnWordMeetsEveryRequirementItWasAskedFor() throws {
        for plan in [withMajhul, everyChart] {
            let pool = pool(plan)
            var random = SeededRandomSource(seed: 2)
            for _ in 0..<300 {
                let drawn = try #require(
                    pool.draw(meeting: [.oppositeVoiceExists, .anotherSlotIsSpeltDifferently], using: &random),
                    "80 tries found no word in a pool where most cells qualify")
                let spec = drawn.conjugationSpec
                #expect(spec.tense != .amr)
                if spec.voice == .malum {
                    #expect(conjugation.hasPassive(spec.root, form: spec.form))
                }
                let table = try #require(conjugation.fullTable(spec))
                #expect(table.values.contains { $0 != drawn.word })
            }
        }
    }

    /// The requirements are what turn a word away: with none, the draw gives
    /// maʿlūm words of verbs with no passive, such as خَرَجَ.
    @Test func aDrawMeetingNothingTakesAnyRealCell() throws {
        let pool = pool(withMajhul)
        var random = SeededRandomSource(seed: 3)
        var drewAVerbWithNoPassive = false
        for _ in 0..<300 {
            let drawn = try #require(pool.draw(meeting: [], using: &random))
            if !conjugation.hasPassive(drawn.conjugationSpec.root, form: drawn.conjugationSpec.form) {
                drewAVerbWithNoPassive = true
            }
        }
        #expect(drewAVerbWithNoPassive)
    }

    /// A try picks the verb, the chart and the slot at random, so draws reach
    /// every chart, slot and form of the pool, and many verbs.
    @Test func drawsReachTheWholePool() throws {
        let pool = pool(firstOpen)
        var random = SeededRandomSource(seed: 4)
        var shapes = Set<ChartShape>()
        var slots = Set<PronounSlot>()
        var forms = Set<VerbForm>()
        var rootKeys = Set<String>()
        for _ in 0..<500 {
            let drawn = try #require(pool.draw(meeting: [], using: &random))
            shapes.insert(drawn.conjugationSpec.shape)
            slots.insert(drawn.slot)
            forms.insert(drawn.conjugationSpec.form)
            rootKeys.insert(drawn.conjugationSpec.root.key)
        }
        #expect(shapes == Set(pool.charts))
        #expect(slots == Set(PronounSlot.allCases))
        #expect(forms == [.i, .ii, .x])
        #expect(rootKeys.count > 10)
    }

    /// No command has an opposite voice, so a command pool can't give a word for
    /// the Voice row.
    @Test func aRequirementNoCellMeetsGivesNoWord() {
        let pool = pool(amrOnly)
        for seed in UInt64(0)..<5 {
            var random = SeededRandomSource(seed: seed)
            #expect(pool.draw(meeting: [.oppositeVoiceExists], using: &random) == nil)
        }
    }

    /// A pool with no verbs, or no charts, has nothing to draw.
    @Test func anEmptyPoolGivesNoWord() {
        var random = SeededRandomSource(seed: 5)
        let noVerbs = QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum], moods: [.raf],
                               forms: [], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let noCharts = soundPlan(tenses: [], voices: [.malum], moods: [.raf])
        #expect(pool(noVerbs).draw(meeting: [], using: &random) == nil)
        #expect(pool(noCharts).draw(meeting: [], using: &random) == nil)
    }
}
