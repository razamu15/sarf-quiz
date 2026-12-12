// The walk: which verbs a plan admits, how many real words they make, and which values those words take.

import SarfCore
import Testing
@testable import SarfQuiz

/// A plan on sound verbs in forms I, II and X, varied by its quiz type and chips.
///
/// Used by: the tests below.
private func soundPlan(
    _ quizType: QuizType = .identify, tenses: Set<Tense> = [.madi, .mudari], voices: Set<Voice> = [.malum],
    moods: Set<Mood> = [.raf], forms: Set<VerbForm> = [.i, .ii, .x], verbTypes: Set<VerbType> = [.salim]
) -> QuizPlan {
    QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
             verbTypes: verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

@Suite("Walking a plan into a pool")
struct WordPoolWalkTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the walk makes for this plan. Used by: the tests below.
    private func walk(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// Practice's first-open plan, as `03-practice.md` measures it.
    @Test func theFirstOpenPlanWalksToItsCells() {
        let pool = walk(soundPlan())
        #expect(pool.plan == soundPlan())
        #expect(pool.candidates == lexicon.candidates(types: [.salim], forms: [.i, .ii, .x]))
        #expect(pool.candidates.count == 50)
        #expect(pool.contents == .chartCells(ChartCellSummary(
            count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
            pronounSlots: Set(PronounSlot.allCases))))
    }

    /// The same verbs asked as derived nouns: كَاتِب, مَكْتُوب, كِتَابَة and the rest.
    @Test func theSameVerbsAsDerivedNounsWalkToTheirNouns() {
        let pool = walk(soundPlan(.derived))
        #expect(pool.candidates.count == 50)
        #expect(pool.contents == .derivedNouns(DerivedNounSummary(
            count: 164, derivedNounTypes: [.ismFail, .ismMaful, .masdar, .ismZarf], forms: [.i, .ii, .x])))
    }

    /// Write and meaning ask about the same chart cells as the parse card.
    @Test func everyQuizButTheDerivedOneWalksTheCharts() {
        let parse = walk(soundPlan(.identify)).contents
        #expect(walk(soundPlan(.produce)).contents == parse)
        #expect(walk(soundPlan(.fromMeaning)).contents == parse)
    }

    /// The derived walk ignores the charts: a plan with no tense still has its nouns.
    @Test func theDerivedWalkIgnoresTheCharts() {
        #expect(walk(soundPlan(.derived, tenses: [])).contents == walk(soundPlan(.derived)).contents)
    }

    /// حمر and صفر are in the lexicon in Form IX, but it has no words.
    @Test func formIXGivesNoVerbs() {
        #expect(lexicon.candidates(types: [.salim], forms: [.ix]).count == 2)
        let pool = walk(soundPlan(forms: [.ix]))
        #expect(pool.candidates.isEmpty)
        #expect(pool.wordCount == 0)
    }

    /// Form IX is dropped from a plan that has others, and the rest are kept.
    @Test func formIXIsLeftOutOfAWiderPlan() {
        let pool = walk(soundPlan(forms: [.i, .ix]))
        #expect(pool.candidates == lexicon.candidates(types: [.salim], forms: [.i]))
    }

    /// Only real cells count. Every word the service writes in the plan's charts
    /// is one cell, and the majhūl of an intransitive verb such as خَرَجَ is none.
    @Test func aCellWithNoWordIsNotCounted() throws {
        let plan = soundPlan(voices: [.malum, .majhul])
        var words = 0
        for verb in lexicon.candidates(types: [.salim], forms: [.i, .ii, .x]) {
            for shape in plan.charts {
                let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
                words += conjugation.fullTable(spec)?.count ?? 0
            }
        }
        #expect(words == 2548)
        #expect(walk(plan).wordCount == words)
        #expect(walk(plan).wordCount < 50 * plan.charts.count * 14)
    }

    /// A set holds what occurs, not what was ticked: Form VII has no passive, so
    /// كسر and فتح in Form VII give one voice though both are ticked.
    @Test func aSetHoldsWhatOccursNotWhatWasTicked() throws {
        let pool = walk(soundPlan(tenses: [.madi], voices: [.malum, .majhul], forms: [.vii]))
        guard case .chartCells(let cells) = pool.contents else {
            Issue.record("a parse pool holds chart cells")
            return
        }
        #expect(pool.candidates.map(\.root.key) == ["كسر", "فتح"])
        #expect(cells.voices == [.malum])
        #expect(cells.count == 2 * 14)
    }

    /// Only the muḍāriʿ has a mood, so a past-and-command pool has none, whatever
    /// the iʿrāb chips say.
    @Test func onlyThePresentAddsAMood() throws {
        let pool = walk(soundPlan(tenses: [.madi, .amr], moods: [.raf, .nasb]))
        guard case .chartCells(let cells) = pool.contents else {
            Issue.record("a parse pool holds chart cells")
            return
        }
        #expect(cells.moods.isEmpty)
        #expect(cells.tenses == [.madi, .amr])
    }

    /// The command has only the 2nd person: six cells a verb.
    @Test func aCommandPoolHasTheSecondPersonOnly() throws {
        let pool = walk(soundPlan(tenses: [.amr]))
        guard case .chartCells(let cells) = pool.contents else {
            Issue.record("a parse pool holds chart cells")
            return
        }
        #expect(cells.pronounSlots == [.p2ms, .p2md, .p2mp, .p2fs, .p2fd, .p2fp])
        #expect(cells.count == 50 * 6)
    }

    /// An axis with nothing ticked admits nothing.
    @Test func anEmptyAxisAdmitsNothing() {
        #expect(walk(soundPlan(tenses: [])).wordCount == 0)
        #expect(walk(soundPlan(voices: [])).wordCount == 0)
        #expect(walk(soundPlan(tenses: [.mudari], moods: [])).wordCount == 0)
        #expect(walk(soundPlan(forms: [])).candidates.isEmpty)
        #expect(walk(soundPlan(verbTypes: [])).candidates.isEmpty)
    }

    /// Lafīf has roots but no engine yet: its verbs make no words and no nouns, so they add
    /// no form, and the derived-noun quiz has none of them to draw.
    @Test func verbsWithNoWordsAddNoFacts() {
        let lafif = soundPlan(.derived, forms: Set(VerbForm.allCases), verbTypes: [.lafifMafruq])
        let nouns = walk(lafif)
        #expect(nouns.candidates.isEmpty)
        #expect(nouns.contents == .derivedNouns(DerivedNounSummary(count: 0, derivedNounTypes: [], forms: [])))

        let cells = walk(soundPlan(.identify, forms: Set(VerbForm.allCases), verbTypes: [.lafifMafruq]))
        #expect(!cells.candidates.isEmpty)
        #expect(cells.contents == .chartCells(ChartCellSummary(
            count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: [])))
    }
}
