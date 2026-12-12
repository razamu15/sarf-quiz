// The pools, verbs and questions the derived-noun builders' tests ask about.

import SarfCore
import Testing
@testable import SarfQuiz

// CHOICE: one helper for the derived-noun builders' tests, and only theirs: the
// other builders' tests make their own pools.
/// The bundled lexicon and service, the derived-noun pools made from them, and
/// a verb or a run of questions picked out of a pool.
///
///     samples.widestPool                          every verb type, every form
///     try samples.verb("خرج", .x, in: pool)        خرج in Form X
///     samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedKindQuestion(about:in:using:))
///
/// Used by: DerivedQuestionPartsTests, DerivedQuestionFromSomeVerbTests,
/// DerivedPickQuestionTests, DerivedKindQuestionTests, DerivedFormQuestionTests,
/// DerivedQuestionSmokeTests, DerivedQuestionParityTests.
struct DerivedQuestionSamples {
    let lexicon: LexiconService
    let conjugation: ConjugationService

    init() throws {
        try self.init(conjugation: .load())
    }

    /// The bundled lexicon with another service. Used by: DerivedQuestionParityTests.
    init(conjugation: ConjugationService) throws {
        lexicon = try LexiconService.load()
        self.conjugation = conjugation
    }

    /// A derived-noun pool of these verb types and forms, from the bundled lexicon.
    ///
    /// Used by: widestPool; DerivedQuestionFromSomeVerbTests and
    /// DerivedQuestionSmokeTests, for every pool they ask about; the pick, kind
    /// and form tests' entry tests.
    func pool(verbTypes: Set<VerbType>, forms: Set<VerbForm>,
              derivedNounTypes: Set<DerivedNounType> = Set(DerivedNounType.allCases)) -> WordPool {
        pool(of: lexicon, verbTypes: verbTypes, forms: forms, derivedNounTypes: derivedNounTypes)
    }

    /// A derived-noun pool of these verb types and forms, from this lexicon: the
    /// bundled one, or a test's own few roots. Its chart chips are the first-open
    /// ones; a derived noun reads none of them.
    ///
    /// Used by: pool(verbTypes:forms:); DerivedPickQuestionTests,
    /// DerivedKindQuestionTests, DerivedFormQuestionTests and
    /// DerivedQuestionPartsTests, for a verb no bundled root is.
    func pool(of lexicon: LexiconService, verbTypes: Set<VerbType>, forms: Set<VerbForm>,
              derivedNounTypes: Set<DerivedNounType> = Set(DerivedNounType.allCases)) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                forms: forms, verbTypes: verbTypes, derivedNounTypes: derivedNounTypes,
                                length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    /// Every verb type in every form, with only these kinds of noun ticked.
    ///
    /// Used by: DerivedNounTypesTests.
    func widestPool(derivedNounTypes: Set<DerivedNounType>) -> WordPool {
        pool(verbTypes: Set(VerbType.allCases), forms: Set(VerbForm.allCases), derivedNounTypes: derivedNounTypes)
    }

    /// Every verb type in every form: the widest pool the derived quiz can make.
    ///
    /// Used by: DerivedQuestionPartsTests, DerivedPickQuestionTests,
    /// DerivedKindQuestionTests, DerivedFormQuestionTests and
    /// DerivedQuestionParityTests, which find their verbs in it.
    var widestPool: WordPool {
        pool(verbTypes: Set(VerbType.allCases), forms: Set(VerbForm.allCases))
    }

    /// The verb in this form from the lexicon, for one that may have no nouns and so be in no pool.
    ///
    /// Used by: DerivedQuestionParityTests (the dump names such verbs too), DerivedPickQuestionTests.
    func verb(_ rootKey: String, _ form: VerbForm, sourceLocation: SourceLocation = #_sourceLocation) throws -> RootInForm {
        try #require(lexicon.candidates(types: Set(VerbType.allCases), forms: [form]).first { $0.root.key == rootKey },
                     "\(rootKey) has no Form \(form.rawValue)", sourceLocation: sourceLocation)
    }

    /// The verb in this form among the pool's candidates, or the test fails.
    ///
    /// Used by: DerivedQuestionPartsTests, DerivedPickQuestionTests,
    /// DerivedKindQuestionTests, DerivedFormQuestionTests, and
    /// DerivedQuestionParityTests for each verb the dump names.
    func verb(_ rootKey: String, _ form: VerbForm, in pool: WordPool,
              sourceLocation: SourceLocation = #_sourceLocation) throws -> RootInForm {
        try #require(pool.candidates.first { $0.root.key == rootKey && $0.form == form },
                     "\(rootKey) in \(form.name) is not in the pool", sourceLocation: sourceLocation)
    }

    /// The root a question's word spec names, or the test fails.
    ///
    /// Used by: DerivedPickQuestionTests.everyQuestionHoldsTogether, to ask the
    /// service about a wrong option's word.
    func root(of wordSpec: WordSpec, sourceLocation: SourceLocation = #_sourceLocation) throws -> Root {
        try #require(lexicon.root(forKey: wordSpec.rootKey), "\(wordSpec.rootKey) is not in the lexicon",
                     sourceLocation: sourceLocation)
    }

    /// What a maker gives for one verb, once per seed: nil where it makes none.
    ///
    /// Used by: DerivedPickQuestionTests, DerivedKindQuestionTests,
    /// DerivedFormQuestionTests, DerivedQuestionParityTests.
    func questions(about verb: RootInForm, in pool: WordPool, seeds: Range<UInt64>,
                   asking make: (RootInForm, WordPool, inout SeededRandomSource) -> Question?) -> [Question?] {
        seeds.map { seed in
            var random = SeededRandomSource(seed: seed)
            return make(verb, pool, &random)
        }
    }

    /// A question's options when one tap answers it, or nil for any other response.
    ///
    ///     try #require(DerivedQuestionSamples.oneTapOptions(of: question))
    ///
    /// Used by: DerivedPickQuestionTests, DerivedKindQuestionTests,
    /// DerivedFormQuestionTests, DerivedQuestionSmokeTests, DerivedQuestionParityTests.
    static func oneTapOptions(of question: Question) -> [AnswerOption]? {
        guard case .choice(.one, let options) = question.response else { return nil }
        return options
    }
}
