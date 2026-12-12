// What holds for every match-the-meaning question, over many seeded draws from many plans.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Every match-the-meaning question")
struct FromMeaningQuestionPropertyTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The six standard plans of `03-practice.md` as the meaning quiz, and the
    /// widest the lexicon allows: every chart, every form, every verb type with
    /// words.
    ///
    /// Used by: questions().
    private var plans: [QuizPlan] {
        let standard: [(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>)] = [
            ([.madi, .mudari], [.malum], [.raf]),
            ([.madi, .mudari], [.malum, .majhul], [.raf]),
            ([.mudari], [.malum], [.raf]),
            ([.mudari], [.malum], [.raf, .nasb, .jazm]),
            ([.amr], [.malum], [.raf]),
            ([.madi, .mudari, .amr], [.malum, .majhul], [.raf, .nasb, .jazm]),
        ]
        let soundVerbs = standard.map {
            QuizPlan(quizType: .fromMeaning, tenses: $0.tenses, voices: $0.voices, moods: $0.moods,
                     forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        }
        let widest = QuizPlan(quizType: .fromMeaning, tenses: Set(Tense.allCases), voices: Set(Voice.allCases),
                              moods: Set(Mood.allCases), forms: Set(VerbForm.allCases),
                              verbTypes: Set(VerbType.allCases).subtracting([.lafifMafruq, .lafifMaqrun]),
                              derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        return soundVerbs + [widest]
    }

    /// 120 questions from each plan, from one seeded source per plan, and the
    /// pool each came from.
    ///
    /// Used by: the tests below.
    private func questions() throws -> [(question: Question, pool: WordPool)] {
        var out: [(question: Question, pool: WordPool)] = []
        for (seed, plan) in plans.enumerated() {
            let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
            var random = SeededRandomSource(seed: UInt64(seed))
            for _ in 0..<120 {
                out.append((try #require(fromMeaningQuestion(from: pool, using: &random)), pool))
            }
        }
        return out
    }

    /// The options of a choice question. Used by: the tests below.
    private func options(_ question: Question) -> [AnswerOption] {
        guard case .choice(_, let options) = question.response else {
            Issue.record("not a choice response")
            return []
        }
        return options
    }

    /// The cell a word spec names: its chart, with the root from the lexicon,
    /// and its slot.
    ///
    /// Used by: the tests below.
    private func cell(_ wordSpec: WordSpec?) throws -> (spec: ConjugationSpec, slot: PronounSlot) {
        let wordSpec = try #require(wordSpec, "a meaning option names its cell")
        let root = try #require(lexicon.root(forKey: wordSpec.rootKey))
        let shape = try #require(wordSpec.shape, "a meaning option is a chart cell")
        let slot = try #require(wordSpec.slot, "a meaning option is a chart cell")
        return (ConjugationSpec(root: root, form: wordSpec.form, shape: shape), slot)
    }

    /// One option is right, and it is the word drawn: its word spec is the
    /// question's.
    @Test func exactlyOneOptionIsRightAndItIsTheDrawnWord() throws {
        for (question, _) in try questions() {
            let right = options(question).filter(\.isCorrect)
            #expect(right.count == 1)
            #expect(right.first?.wordSpec == question.wordSpec)
        }
    }

    /// The options are shuffled: over the 840 questions the right one sits in
    /// each of the four places.
    @Test func theRightOptionSitsInEachPlace() throws {
        var places: Set<Int> = []
        for (question, _) in try questions() {
            let place = options(question).firstIndex { $0.isCorrect }
            places.insert(try #require(place))
        }
        #expect(places == [0, 1, 2, 3])
    }

    /// Two or three wrong options, one pick: the meaning kind's rule.
    @Test func theCountAndThePickAreTheMeaningKindsRule() throws {
        for (question, _) in try questions() {
            guard case .choice(let selectionRule, let options) = question.response else {
                Issue.record("not a choice response")
                continue
            }
            #expect(selectionRule == ChoiceRule.fromMeaning.selectionRule)
            #expect(ChoiceRule.fromMeaning.wrongOptionRange.contains(options.filter { !$0.isCorrect }.count))
        }
    }

    /// Every option's word is what the service writes at its word spec, and
    /// every option is a cell of the question's root, in a form the root is used
    /// in and a chart of the pool.
    @Test func everyOptionIsTheServicesWordAtItsCell() throws {
        for (question, pool) in try questions() {
            for option in options(question) {
                let (spec, slot) = try cell(option.wordSpec)
                #expect(option.key == .word(try #require(conjugation.conjugate(spec, slot: slot))))
                #expect(spec.root.key == question.wordSpec.rootKey)
                #expect(spec.root.forms[spec.form] != nil)
                #expect(pool.charts.contains(spec.shape))
            }
        }
    }

    /// No two options share a word, or a reading.
    @Test func noTwoOptionsShareAWordOrAReading() throws {
        for (question, _) in try questions() {
            let options = options(question)
            let readings = try options.map { option -> String in
                let (spec, slot) = try cell(option.wordSpec)
                return try #require(MeaningService.verbMeaning(spec, slot: slot))
            }
            #expect(Set(options.map(\.key)).count == options.count)
            #expect(Set(readings).count == options.count)
        }
    }

    /// The prompt is the right word's reading, and the sheet reads it.
    @Test func thePromptIsTheRightWordsReading() throws {
        for (question, _) in try questions() {
            let (spec, slot) = try cell(question.wordSpec)
            let reading = try #require(MeaningService.verbMeaning(spec, slot: slot))
            #expect(question.category == .fromMeaning)
            #expect(question.prompt == .meaning(reading: reading))
            #expect(question.feedback.readings == [reading])
        }
    }

    /// Each option carries its own mood's particle: لَنْ for a manṣūb, لَمْ for
    /// a majzūm, none for anything else.
    @Test func eachOptionCarriesItsOwnMoodsParticle() throws {
        for (question, _) in try questions() {
            for option in options(question) {
                let particle: String? = switch option.wordSpec?.mood {
                case .nasb: "لَنْ"
                case .jazm: "لَمْ"
                case .raf, nil: nil
                }
                #expect(option.governingParticle == particle)
            }
        }
    }
}
