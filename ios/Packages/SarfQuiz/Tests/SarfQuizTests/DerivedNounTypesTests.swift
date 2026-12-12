// Choosing which kinds of derived noun a quiz asks about: what the pool counts, what the three builders ask, and what stays any kind.

import SarfCore
import Testing
@testable import SarfQuiz

/// The kinds the reference lexicon's verbs have. It records no tool nouns; IsmZarfAndIsmAlaQuizTests
/// asks about those.
///
/// Used by: the tests below.
private let kindsWithNouns: [DerivedNounType] = [.ismFail, .ismMaful, .masdar, .ismZarf]

@Suite("Derived noun types in a plan")
struct DerivedNounTypesTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    private func pool(_ derivedNounTypes: Set<DerivedNounType>,
                      forms: Set<VerbForm> = [.i, .ii, .x]) -> WordPool {
        samples.pool(verbTypes: [.salim], forms: forms, derivedNounTypes: derivedNounTypes)
    }

    private func summary(_ pool: WordPool) throws -> DerivedNounSummary {
        guard case .derivedNouns(let nouns) = pool.contents else {
            Issue.record("a derived-noun plan walked to chart cells")
            throw CancellationError()
        }
        return nouns
    }

    // MARK: The pool

    /// Sound verbs in I, II and X hold 164 nouns; each kind alone holds its share, and the shares add up.
    @Test func eachKindAloneCountsOnlyItsOwnNouns() throws {
        #expect(try summary(pool(Set(DerivedNounType.allCases))).count == 164)
        var shares = 0
        for type in kindsWithNouns {
            let alone = try summary(pool([type]))
            let expected = pool([type]).candidates.count { verb in
                samples.conjugation.derivedNoun(verb.root, form: verb.form, type: type) != nil
            }
            #expect(alone.count == expected, "\(type)")
            #expect(alone.derivedNounTypes == [type], "\(type)")
            shares += alone.count
        }
        #expect(shares == 164)
    }

    /// Two kinds count what each has, and a form with none of either adds no form.
    @Test func twoKindsCountTheirSum() throws {
        let two = try summary(pool([.ismFail, .masdar]))
        #expect(two.count == (try summary(pool([.ismFail]))).count + (try summary(pool([.masdar]))).count)
        #expect(two.derivedNounTypes == [.ismFail, .masdar])
    }

    /// Nothing ticked admits no word and no kind and no form.
    @Test func noKindGivesNoWords() throws {
        let none = pool([])
        #expect(none.candidates.isEmpty)
        #expect(try summary(none) == DerivedNounSummary(count: 0, derivedNounTypes: [], forms: []))
        #expect(none.wordCount == 0)
        #expect(QuestionCount(of: none) == .questions(0))
    }

    /// One kind ticked: which kind it is retires, with that kind as its answer; the other two kinds of question stay.
    @Test func oneKindRetiresWhichKindItIsAndKeepsThePick() throws {
        let relevance = Relevance(of: pool([.masdar]), droppedForSession: [])
        let live = relevance.liveCategories
        #expect(live == [.derivedPick, .derivedForm])
        #expect(relevance.retired.map(\.judgementCategory) == [.derivedKind])
        #expect(QuestionCount(of: pool([.masdar])) == .questions(2 * (try summary(pool([.masdar]))).count))
    }

    /// Nothing ticked: the pick stays live (its count is zero), the other two retire.
    @Test func noKindKeepsOnlyThePickLive() {
        let relevance = Relevance(of: pool([]), droppedForSession: [])
        #expect(relevance.liveCategories == [.derivedPick])
        #expect(relevance.retired.map(\.judgementCategory) == [.derivedKind, .derivedForm])
    }

    // MARK: The three builders

    private func drawn(_ derivedNounTypes: Set<DerivedNounType>, seeds: Range<UInt64> = 0..<40,
                       with make: (WordPool, inout SeededRandomSource) -> Question?) -> [Question] {
        let pool = samples.widestPool(derivedNounTypes: derivedNounTypes)
        return seeds.compactMap { seed in
            var random = SeededRandomSource(seed: seed)
            return make(pool, &random)
        }
    }

    /// With one kind ticked every builder asks only about that kind. "Which form" has nothing to ask
    /// about an ism ẓarf, which is Form I's alone.
    @Test func everyBuilderAsksOnlyTheTickedKind() {
        for type in kindsWithNouns {
            let pick = drawn([type]) { derivedPickQuestion(from: $0, using: &$1) }
            let kind = drawn([type]) { derivedKindQuestion(from: $0, using: &$1) }
            let form = drawn([type]) { derivedFormQuestion(from: $0, using: &$1) }
            for (name, questions) in [("pick", pick), ("kind", kind), ("form", form)] {
                #expect(questions.isEmpty == (name == "form" && type == .ismZarf), "\(name) \(type)")
                #expect(questions.allSatisfy { $0.wordSpec.derivedNounType == type }, "\(name) \(type)")
            }
        }
    }

    /// Two kinds ticked: the asked noun is one of the two, never the third.
    @Test func twoKindsAskOnlyThoseTwo() {
        let ticked: Set<DerivedNounType> = [.ismFail, .masdar]
        for make in [{ (pool: WordPool, random: inout SeededRandomSource) in derivedPickQuestion(from: pool, using: &random) },
                     { (pool: WordPool, random: inout SeededRandomSource) in derivedKindQuestion(from: pool, using: &random) },
                     { (pool: WordPool, random: inout SeededRandomSource) in derivedFormQuestion(from: pool, using: &random) }] {
            let questions = drawn(ticked, with: make)
            #expect(!questions.isEmpty)
            #expect(Set(questions.compactMap(\.wordSpec.derivedNounType)).isSubset(of: ticked))
        }
    }

    /// The pick still finds three wrong words with one kind ticked, and they may be of a kind that isn't:
    /// اِسْتَخْرَجَ's ism fāʿil beside its ism mafʿūl and maṣdar.
    @Test func thePickKeepsItsWrongWordsOfAnyKind() throws {
        let pool = samples.widestPool(derivedNounTypes: [.ismFail])
        let verb = try samples.verb("خرج", .x, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<24,
                                     asking: derivedPickQuestion(about:in:using:)).compactMap { $0 }
        #expect(!made.isEmpty)
        for question in made {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.word("مُسْتَخْرِج")])
            #expect(options.count { !$0.isCorrect } == 3)
            #expect(options.map(\.key).contains(.word("مُسْتَخْرَج")))
            #expect(options.map(\.key).contains(.word("اِسْتِخْرَاج")))
        }
    }

    /// The pick still draws from a pool of one kind: there are always questions to ask.
    @Test func thePickIsAskedFromAPoolOfOneKind() {
        for type in kindsWithNouns {
            #expect(!drawn([type]) { derivedPickQuestion(from: $0, using: &$1) }.isEmpty, "\(type)")
        }
    }

    /// مُشْتَقّ is the ism fāʿil and the ism mafʿūl of اِشْتَقَّ: with only the ism fāʿil ticked both stay right.
    @Test func aWordSpeltAsBothParticiplesIsRightForBothWhenOnlyOneIsTicked() throws {
        let pool = samples.widestPool(derivedNounTypes: [.ismFail])
        let verb = try samples.verb("شقق", .viii, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<24,
                                     asking: derivedKindQuestion(about:in:using:)).compactMap { $0 }
        let both = made.filter { $0.prompt == .derivedWord(text: "مُشْتَقّ", gloss: "to derive") }
        #expect(!both.isEmpty)
        #expect(made.allSatisfy { $0.wordSpec.derivedNounType == .ismFail })
        for question in both {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(Set(options.filter(\.isCorrect).map(\.key))
                    == [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)])
            #expect(Set(options.map(\.key)) == Set([.ismFail, .ismMaful, .masdar].map(OptionKey.derivedNounType)))
        }
    }

    /// Nothing ticked: no builder has a noun to ask about.
    @Test func noKindMakesNoQuestion() {
        #expect(drawn([]) { derivedPickQuestion(from: $0, using: &$1) }.isEmpty)
        #expect(drawn([]) { derivedKindQuestion(from: $0, using: &$1) }.isEmpty)
        #expect(drawn([]) { derivedFormQuestion(from: $0, using: &$1) }.isEmpty)
    }
}
