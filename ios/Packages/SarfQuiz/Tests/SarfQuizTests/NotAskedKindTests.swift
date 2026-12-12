// What a count says each kind it does not ask always is: one value with the words it holds for, or no answer when no word has the fact; and the retired rules left exactly as relevance gives them.

import SarfCore
import Testing
@testable import SarfQuiz

struct NotAskedKindTests {
    let counter: SetupCounter

    init() throws {
        counter = SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    /// Sound verbs in forms I, II and X, as Practice first opens, with the tenses,
    /// moods and quiz type given.
    private func counted(_ tenses: Set<Tense>, moods: Set<Mood> = [.raf], forms: Set<VerbForm> = [.i, .ii, .x],
                         quizType: QuizType = .identify,
                         doerQuestionChoice: DoerQuestionChoice = .pronoun) -> CountedSetup {
        counter.count(QuizPlan(quizType: quizType, tenses: tenses, voices: [.malum], moods: moods, forms: forms,
                               verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
                      doerQuestionChoice: doerQuestionChoice)
    }

    /// Each not-asked kind's category and answer, in order.
    private func answers(_ counted: CountedSetup) -> [(JudgementCategory, NotAskedAnswer)] {
        counted.notAskedKinds.map { ($0.retiredRule.judgementCategory, $0.answer) }
    }

    /// First open: Iʿrāb is marfūʿ for the muḍāriʿ only, since the māḍī words are
    /// mabnī, and Voice is maʿrūf for every word.
    @Test func onFirstOpenIrabIsMarfuForTheMudariOnly() {
        let counted = counted([.madi, .mudari])
        #expect(answers(counted).map(\.0) == [.mood, .voice])
        #expect(answers(counted).map(\.1) == [
            .always(.mood(.raf), holdsFor: .onlyTense(.mudari)),
            .always(.voice(.malum), holdsFor: .everyWord),
        ])
    }

    /// The retired rules are relevance's own, untouched and in its order.
    @Test func theRetiredRulesAreRelevancesOwn() {
        let counted = counted([.madi, .mudari])
        #expect(counted.notAskedKinds.map(\.retiredRule) == counted.relevance.retired)
    }

    /// The muḍāriʿ alone: marfūʿ holds for every word, and Tense is always muḍāriʿ.
    @Test func theMudariAloneIsMarfuForEveryWord() {
        #expect(answers(counted([.mudari])).map(\.1) == [
            .always(.tense(.mudari), holdsFor: .everyWord),
            .always(.mood(.raf), holdsFor: .everyWord),
            .always(.voice(.malum), holdsFor: .everyWord),
        ])
    }

    /// The māḍī alone: no word has an iʿrāb, so Iʿrāb has no answer to name.
    @Test func theMadiAloneHasNoIrabToName() {
        #expect(answers(counted([.madi])).map(\.1) == [
            .always(.tense(.madi), holdsFor: .everyWord),
            .noAnswerInPool,
            .always(.voice(.malum), holdsFor: .everyWord),
        ])
    }

    /// The muḍāriʿ beside the amr: the amr is mabnī too, so marfūʿ is the muḍāriʿ's only.
    @Test func theMudariBesideTheAmrIsScopedToo() {
        let answers = answers(counted([.mudari, .amr]))
        #expect(answers.first { $0.0 == .mood }?.1 == .always(.mood(.raf), holdsFor: .onlyTense(.mudari)))
    }

    /// The amr alone, the doer asked by gender, person and number: Person is always
    /// the second.
    @Test func theAmrAloneIsAlwaysTheSecondPerson() {
        let answers = answers(counted([.amr], doerQuestionChoice: .genderPersonNumber))
        #expect(answers.map(\.0) == [.tense, .mood, .voice, .person])
        #expect(answers.map(\.1) == [
            .always(.tense(.amr), holdsFor: .everyWord),
            .noAnswerInPool,
            .always(.voice(.malum), holdsFor: .everyWord),
            .always(.pronounPerson(.second), holdsFor: .everyWord),
        ])
    }

    /// One form: Form is always I.
    @Test func oneFormIsAlwaysThatForm() {
        let answers = answers(counted([.madi, .mudari], forms: [.i]))
        #expect(answers.first?.0 == .form)
        #expect(answers.first?.1 == .always(.form(.i), holdsFor: .everyWord))
    }

    /// Write the word is always asked, so nothing is listed.
    @Test func writeTheWordListsNothing() {
        #expect(counted([.madi, .mudari], quizType: .produce).notAskedKinds.isEmpty)
    }

    /// Derived nouns from Form I alone: "Which form it is from" is always Form I.
    @Test func derivedNounsFromOneFormAreAlwaysThatForm() {
        let answers = answers(counted([.madi, .mudari], forms: [.i], quizType: .derived))
        #expect(answers.map(\.1) == [.always(.derivedNounForm(.i), holdsFor: .everyWord)])
    }

    /// Derived nouns of one kind: which kind it is is retired, always that kind; picking the derivative stays live.
    @Test func derivedNounsOfOneKindAreAlwaysThatKind() throws {
        let plan = QuizPlan(quizType: .derived, tenses: [.madi], voices: [.malum], moods: [.raf],
                            forms: [.i, .ii], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(
            plan: plan,
            candidates: try LexiconService.load().candidates(types: plan.verbTypes, forms: plan.forms),
            contents: .derivedNouns(DerivedNounSummary(count: 20, derivedNounTypes: [.masdar], forms: [.i, .ii])),
            conjugation: try ConjugationService.load())
        let counted = CountedSetup(
            pool: pool, doerQuestionChoice: .pronoun, doerQuestionStyle: .pronoun,
            relevance: Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun),
            questionCount: .questions(20))
        #expect(answers(counted).map(\.0) == [.derivedKind])
        #expect(answers(counted).map(\.1) == [.always(.derivedNounType(.masdar), holdsFor: .everyWord)])
    }

    /// No tense ticked: every row is retired, and none has a word to answer it.
    @Test func anEmptySetupHasNoAnswers() {
        let counted = counted([])
        #expect(counted.isEmpty)
        #expect(answers(counted).map(\.0) == [.form, .tense, .mood, .voice, .doer])
        #expect(answers(counted).allSatisfy { $0.1 == .noAnswerInPool })
    }
}
