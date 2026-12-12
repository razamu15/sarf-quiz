// The words and pools the tests of a card asking the doer's gender, person and number draw on.

import SarfCore
import Testing
@testable import SarfQuiz

/// The bundled lexicon and service, the plans the split-doer tests walk, and a
/// way to name one cell as a drawn word.
///
///     SplitDoerSamples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)   تَنْصُرُ
///     SplitDoerSamples.pool(SplitDoerSamples.firstOpen)                1,400 cells, as Practice first opens
///
/// Used by: SplitDoerRowTests, SplitDoerRelevanceTests, SplitDoerGradingTests,
/// SplitDoerCardTests, SplitDoerRunTests.
enum SplitDoerSamples {
    /// Loaded once for every test that walks.
    private static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// Practice's first-open plan: sound verbs, forms I, II and X, past and present, maʿrūf, marfūʿ.
    static let firstOpen = QuizPlan(
        quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.i, .ii, .x],
        verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// The command alone: every slot is second person.
    static let commandOnly = QuizPlan(
        quizType: .identify, tenses: [.amr], voices: [.malum], moods: [.raf], forms: [.i, .ii, .x],
        verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// Form VI's past and command, where تَكَاتَبُوا is both.
    static let pastAndCommandVI = QuizPlan(
        quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.vi],
        verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// The present of the defective verbs in rafʿ, where تَرْمِينَ is you (f) and you (f, 3+).
    static let defectivePresent = QuizPlan(
        quizType: .identify, tenses: [.mudari], voices: [.malum], moods: [.raf], forms: [.i],
        verbTypes: [.naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// Every chart of every form, over every verb type with an engine bar lafīf.
    static let everything = QuizPlan(
        quizType: .identify, tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases),
        forms: Set(VerbForm.allCases), verbTypes: Set(VerbType.allCases).subtracting([.lafifMafruq, .lafifMaqrun]),
        derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    /// The pool the walk makes for `plan`.
    static func pool(_ plan: QuizPlan) throws -> WordPool {
        let (lexicon, conjugation) = try bundled.get()
        return WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The word the service writes for this cell, as a drawn word.
    static func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                      _ slot: PronounSlot) throws -> DrawnWord {
        let (lexicon, conjugation) = try bundled.get()
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// This axis's row for the word, from the card that splits the doer.
    static func row(_ axis: ParseAxis, for drawn: DrawnWord, in pool: WordPool) throws -> AxisRow {
        let rule = try #require(ParseAxisRule.allSplittingTheDoer.first { $0.axis == axis })
        var random = SeededRandomSource(seed: 0)
        return rule.row(for: drawn, in: pool, using: &random)
    }

    /// The card asking every row the pool keeps live, its doer asked as `style` says.
    static func card(for drawn: DrawnWord, in pool: WordPool, _ style: DoerQuestionStyle,
                     seed: UInt64 = 0) throws -> Question {
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: [], doerQuestionStyle: style) else {
            Issue.record("a parse pool asks a parse card")
            throw SplitDoerSampleError.notAParsePool
        }
        var random = SeededRandomSource(seed: seed)
        return parseQuestion(asking: live, about: drawn, in: pool, using: &random)
    }

    /// The card's rows.
    static func rows(of question: Question) throws -> [AxisRow] {
        try #require(parseRows(of: question))
    }
}

/// Why a sample could not be made.
enum SplitDoerSampleError: Error {
    case notAParsePool
}
