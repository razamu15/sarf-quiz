// Every verb of the imported lexicon (lexicon.json) through every question builder, so a verb that would stop a
// quiz stops this test instead.
//
// CHOICE: each verb is asked directly, through the builders' `about:` entries, not drawn at random from a pool, so
// every verb is reached in one pass. Its cells are drawn at random from a fixed seed. A parse card takes about 1.5 ms
// in a debug build, so each verb gets one, in the two doer styles by turns, and two cells each for the cheaper
// write-the-word and match-the-meaning builders: about 15 s in all.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The imported lexicon, every verb through every question builder")
struct ImportedLexiconSweepTests {
    /// The cells asked about for each verb in the write-the-word and match-the-meaning builders. The first is
    /// also asked as a parse card.
    private static let cellsPerVerb = 2

    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    /// Every type with an engine, gated ones included, so a release of the mahmūz gate is covered already.
    private let types: Set<VerbType>

    init() throws {
        lexicon = try LexiconService.load(.importedLexicon)
        conjugation = try ConjugationService.load(for: .importedLexicon)
        types = Set(lexicon.availableTypes(gate: ContentGate(mahmuz: true, lafif: true), conjugation: conjugation))
    }

    /// A plan over every form and chart of every type with an engine.
    /// Used by: the two tests below.
    private func everything(_ quizType: QuizType) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: Set(Tense.allCases), voices: Set(Voice.allCases),
                 moods: Set(Mood.allCases), forms: Set(VerbForm.allCases), verbTypes: types, derivedNounTypes: Set(DerivedNounType.allCases), length: .endless)
    }

    /// The parse rows a card asks, in this doer style, of a pool holding everything. Used by: the chart-cell sweep.
    private func liveRows(of pool: WordPool, _ doerQuestionStyle: DoerQuestionStyle) throws -> [ParseAxisRule] {
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: [],
                                                       doerQuestionStyle: doerQuestionStyle) else {
            Issue.record("a parse plan's relevance is a parse card's")
            return []
        }
        return try #require(live.isEmpty ? nil : live)
    }

    /// A real cell of this verb, drawn at random from the plan's charts, or nil when 40 tries find none.
    /// Used by: the chart-cell sweep.
    private func randomCell(of verb: RootInForm, charts: [ChartShape],
                            using random: inout SeededRandomSource) -> DrawnWord? {
        for _ in 0..<40 {
            guard let shape = charts.randomElement(using: &random),
                  let slot = shape.tense.slots.randomElement(using: &random) else { return nil }
            let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
            if let word = conjugation.conjugate(spec, slot: slot) {
                return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
            }
        }
        return nil
    }

    // A verb with words and no citation stops every builder; ImportedLexiconTests in SarfCore lists those, so the
    // sweep passes over them rather than crash on the first.
    /// Whether the builders can be asked about this verb at all. Used by: both sweeps.
    private func isNamed(_ verb: RootInForm) -> Bool {
        conjugation.citation(verb.root, form: verb.form) != nil
    }

    /// The verb as a failure message names it: نصر I. Used by: both sweeps.
    private func name(_ verb: RootInForm) -> String { "\(verb.root.key) \(verb.form.rawValue)" }

    @Test("every verb's cells build a parse card, a write-the-word and a match-the-meaning question")
    func everyVerbBuildsEveryChartCellQuestion() throws {
        // One walk serves all three: identify, produce and fromMeaning walk the same cells.
        let parsePool = WordPool(plan: everything(.identify), lexicon: lexicon, conjugation: conjugation)
        let producePool = WordPool(plan: everything(.produce), candidates: parsePool.candidates,
                                   contents: parsePool.contents, conjugation: conjugation)
        let meaningPool = WordPool(plan: everything(.fromMeaning), candidates: parsePool.candidates,
                                   contents: parsePool.contents, conjugation: conjugation)
        let pronounRows = try liveRows(of: parsePool, .pronoun)
        let splitDoerRows = try liveRows(of: parsePool, .genderPersonNumber)

        var random = SeededRandomSource(seed: 2026_12_07)
        var unnamed: [String] = []
        var built = (parse: 0, produce: 0, fromMeaning: 0)
        for (index, verb) in parsePool.candidates.enumerated() {
            let cells = (0..<Self.cellsPerVerb).compactMap { _ in
                randomCell(of: verb, charts: parsePool.charts, using: &random)
            }
            // ضرب VIII has no words (اِضْطَرَبَ is not written yet), so there is nothing to ask.
            guard let first = cells.first else { continue }
            guard isNamed(verb) else { unnamed.append(name(verb)); continue }
            let rows = index.isMultiple(of: 2) ? pronounRows : splitDoerRows
            _ = parseQuestion(asking: rows, about: first, in: parsePool, using: &random)
            built.parse += 1
            for drawn in cells {
                _ = produceQuestion(about: drawn, in: producePool)
                built.produce += 1
                if fromMeaningQuestion(about: drawn, in: meaningPool, using: &random) != nil { built.fromMeaning += 1 }
            }
        }
        #expect(unnamed.isEmpty, "verbs with words but no citation, passed over: \(unnamed.sorted())")
        #expect(built.parse > parsePool.candidates.count / 2 && built.fromMeaning > 0,
                "built \(built) from \(parsePool.candidates.count) verbs")
    }

    @Test("every verb with derived nouns builds each derived-noun question")
    func everyVerbBuildsEveryDerivedNounQuestion() {
        let pool = WordPool(plan: everything(.derived), lexicon: lexicon, conjugation: conjugation)
        var random = SeededRandomSource(seed: 2026_12_07)
        var unnamed: [String] = []
        var built = (pick: 0, kind: 0, form: 0)
        for verb in pool.candidates where !conjugation.derivedNouns(of: verb).isEmpty {
            guard isNamed(verb) else { unnamed.append(name(verb)); continue }
            if derivedPickQuestion(about: verb, in: pool, using: &random) != nil { built.pick += 1 }
            if derivedKindQuestion(about: verb, in: pool, using: &random) != nil { built.kind += 1 }
            if derivedFormQuestion(about: verb, in: pool, using: &random) != nil { built.form += 1 }
        }
        #expect(unnamed.isEmpty, "verbs with derived nouns but no citation, passed over: \(unnamed.sorted())")
        #expect(built.pick > 0 && built.kind > 0 && built.form > 0, "built \(built) from \(pool.candidates.count) verbs")
    }
}
