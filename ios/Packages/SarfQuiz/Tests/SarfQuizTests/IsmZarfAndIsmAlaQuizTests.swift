// Ism ẓarf and ism āla in a quiz: which verbs are drawn, what is offered beside them, and their English.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Ism ẓarf and ism āla in a quiz")
struct IsmZarfAndIsmAlaQuizTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    /// The lexicon the app ships: the reference one records no tool nouns.
    init() throws {
        lexicon = try LexiconService.load(.importedLexicon)
        conjugation = try ConjugationService.load(for: .importedLexicon)
    }

    private func pool(_ kinds: Set<DerivedNounType>, forms: Set<VerbForm> = [.i, .ii, .x]) -> WordPool {
        WordPool(plan: QuizPlan(quizType: .derived, tenses: [.madi], voices: [.malum], moods: [.raf], forms: forms,
                                verbTypes: Set(VerbType.allCases), derivedNounTypes: kinds, length: .fixed(10)),
                 lexicon: lexicon, conjugation: conjugation)
    }

    private func verb(_ key: String, in pool: WordPool) throws -> RootInForm {
        try #require(pool.candidates.first { $0.root.key == key && $0.form == .i }, "\(key)")
    }

    /// With ism āla alone ticked, only the few verbs that have one are drawn, so every draw makes a question.
    @Test func ismAlaAloneDrawsOnlyVerbsWithATool() throws {
        let tools = pool([.ismAla])
        #expect(tools.candidates.count == tools.wordCount)
        #expect(tools.candidates.allSatisfy { $0.form == .i && !($0.root.forms[.i]?.toolNouns.isEmpty ?? true) })
        for seed: UInt64 in 0..<40 {
            var random = SeededRandomSource(seed: seed)
            #expect(derivedPickQuestion(from: tools, using: &random)?.wordSpec.derivedNounType == .ismAla)
            #expect(derivedKindQuestion(from: tools, using: &random)?.wordSpec.derivedNounType == .ismAla)
        }
    }

    /// Both are Form I's, so a plan without Form I has none to ask.
    @Test func withoutFormIThereIsNeither() {
        #expect(pool([.ismZarf, .ismAla], forms: [.ii, .x]).wordCount == 0)
    }

    /// فَتَحَ has five nouns. Asked for one, three of the other four are offered, and over many
    /// questions each of the four is.
    @Test func eachOfFourOtherNounsIsOfferedInTurn() throws {
        let tools = pool([.ismAla])
        let fataha = try verb("فتح", in: tools)
        var offered: Set<OptionKey> = []
        for seed: UInt64 in 0..<40 {
            var random = SeededRandomSource(seed: seed)
            let question = try #require(derivedPickQuestion(about: fataha, in: tools, using: &random))
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.word("مِفْتَاح")])
            #expect(options.count == 4)
            offered.formUnion(options.filter { !$0.isCorrect }.map(\.key))
        }
        #expect(offered == [.word("فَاتِح"), .word("مَفْتُوح"), .word("فَتْح"), .word("مَفْتَح")])
    }

    /// A tool's English is its own name; a place's is built from the verb's.
    @Test func theirEnglish() throws {
        func meaning(_ key: String, _ type: DerivedNounType) throws -> String? {
            MeaningService.derivedNounMeaning(try #require(lexicon.root(forKey: key)), form: .i, type: type)
        }
        #expect(try meaning("فتح", .ismAla) == "key")
        #expect(try meaning("كنس", .ismAla) == "broom")
        #expect(try meaning("جلس", .ismAla) == nil)
        #expect(try meaning("كتب", .ismZarf) == "the place or time of writing")
        #expect(try meaning("يتم", .ismZarf)?.hasPrefix("the place or time of being ") == true)
    }

    @Test func theirNames() {
        #expect(DerivedNounType.ismZarf.term == Term("ism ẓarf", "اسْم ظَرْف"))
        #expect(DerivedNounType.ismAla.term == Term("ism āla", "اسْم آلَة"))
        #expect(DerivedNounType.ismZarf.translation == "place/time noun")
        #expect(DerivedNounType.ismAla.translation == "tool noun")
    }
}
