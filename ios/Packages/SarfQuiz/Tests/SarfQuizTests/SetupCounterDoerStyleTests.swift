// A count reads the card as the doer question choice resolves for its pool, and keeps the choice it was made for.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Counting a setup by doer question choice")
struct SetupCounterDoerStyleTests {
    private let counter: SetupCounter
    /// Practice's first-open plan: sound verbs in forms I, II and X, past and present active marfūʿ, parsed.
    private let firstOpen = plan()

    /// The first-open plan with the tenses, voices and quiz type given.
    private static func plan(_ tenses: Set<Tense> = [.madi, .mudari], voices: Set<Voice> = [.malum],
                             quizType: QuizType = .identify) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: [.raf], forms: [.i, .ii, .x],
                 verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
    }

    init() throws {
        counter = SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    @Test func theCountKeepsTheChoiceItWasMadeFor() {
        for choice in DoerQuestionChoice.allCases {
            #expect(counter.count(firstOpen, doerQuestionChoice: choice).doerQuestionChoice == choice, "\(choice)")
        }
    }

    @Test func thePronounChoiceTicksTheDoerRow() {
        let counted = counter.count(firstOpen, doerQuestionChoice: .pronoun)
        #expect(counted.doerQuestionStyle == .pronoun)
        #expect(counted.relevance.liveCategories == [.form, .tense, .doer])
    }

    @Test func theSplitChoiceTicksGenderPersonAndNumberInPlaceOfTheDoer() {
        let counted = counter.count(firstOpen, doerQuestionChoice: .genderPersonNumber)
        #expect(counted.doerQuestionStyle == .genderPersonNumber)
        #expect(counted.relevance.liveCategories == [.form, .tense, .gender, .person, .number])
    }

    /// Form, tense and the doer are three rows, so Auto asks the full pronoun.
    @Test func autoOnThreeRowsAsksThePronoun() {
        let counted = counter.count(firstOpen, doerQuestionChoice: .decidedBySetup)
        #expect(counted.doerQuestionChoice == .decidedBySetup)
        #expect(counted.doerQuestionStyle == .pronoun)
        #expect(counted.relevance.liveCategories == [.form, .tense, .doer])
    }

    /// One tense and one voice leave form and the doer: two rows, so Auto splits.
    @Test func autoOnTwoRowsSplitsTheDoer() {
        let counted = counter.count(Self.plan([.madi]), doerQuestionChoice: .decidedBySetup)
        #expect(counted.doerQuestionStyle == .genderPersonNumber)
        #expect(counted.relevance.liveCategories == [.form, .gender, .person, .number])
    }

    /// Both voices and both tenses: form, tense, voice and the doer.
    @Test func autoOnFourRowsAsksThePronoun() {
        let counted = counter.count(Self.plan(voices: [.malum, .majhul]), doerQuestionChoice: .decidedBySetup)
        #expect(counted.doerQuestionStyle == .pronoun)
        #expect(counted.relevance.liveCategories == [.form, .tense, .voice, .doer])
    }

    /// A fixed choice ignores the pool's size.
    @Test func aFixedChoiceIgnoresHowManyRowsThePoolAsks() {
        let plan = Self.plan([.madi])
        #expect(counter.count(plan, doerQuestionChoice: .pronoun).doerQuestionStyle == .pronoun)
        #expect(counter.count(firstOpen, doerQuestionChoice: .genderPersonNumber).doerQuestionStyle == .genderPersonNumber)
    }

    /// A question-kinds session has no doer row, so Auto has nothing to decide.
    @Test func autoOnAKindOfQuestionThatIsNotAParseCardPlaysNoPart() {
        let counted = counter.count(Self.plan(quizType: .produce), doerQuestionChoice: .decidedBySetup)
        #expect(counted.doerQuestionStyle == .pronoun)
    }

    @Test func theNumberOfRowsAutoNeedsIsThree() {
        #expect(DoerQuestionChoice.fewestRowsForTheFullPronoun == 3)
    }

    @Test func theSavedRawValuesAreTheOnesTheStyleAlwaysWrote() {
        #expect(DoerQuestionChoice.pronoun.rawValue == DoerQuestionStyle.pronoun.rawValue)
        #expect(DoerQuestionChoice.genderPersonNumber.rawValue == DoerQuestionStyle.genderPersonNumber.rawValue)
        #expect(DoerQuestionChoice.decidedBySetup.rawValue == "decidedBySetup")
    }

    /// The words are the same either way; only the rows differ.
    @Test func bothChoicesCountTheSameWords() async throws {
        let pronoun = counter.count(firstOpen, doerQuestionChoice: .pronoun)
        let split = try await counter.recount(firstOpen, doerQuestionChoice: .genderPersonNumber)
        #expect(split.questionCount == pronoun.questionCount)
        #expect(split.questionCount == .words(1400))
        #expect(split.doerQuestionStyle == .genderPersonNumber)
    }

    /// The run starts from the count's pool with the count's style, so the two agree.
    @Test func aRunStartedFromTheCountedPoolAsksAsTheCountDid() {
        let counted = counter.count(Self.plan([.madi]), doerQuestionChoice: .decidedBySetup)
        #expect(DoerQuestionChoice.decidedBySetup.resolved(for: counted.pool) == counted.doerQuestionStyle)
    }
}
