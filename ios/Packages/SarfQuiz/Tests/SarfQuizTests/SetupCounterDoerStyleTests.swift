// A count reads the card as the doer style asks it: one doer row, or Gender, Person and Number.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Counting a setup by doer style")
struct SetupCounterDoerStyleTests {
    private let counter: SetupCounter
    /// Practice's first-open plan: sound verbs in forms I, II and X, past and present active marfūʿ, parsed.
    private let firstOpen = QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                     forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

    init() throws {
        counter = SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    @Test func theCountKeepsTheStyleItWasMadeWith() {
        for style in DoerQuestionStyle.allCases {
            #expect(counter.count(firstOpen, doerQuestionStyle: style).doerQuestionStyle == style, "\(style)")
        }
    }

    @Test func thePronounStyleTicksTheDoerRow() {
        let counted = counter.count(firstOpen, doerQuestionStyle: .pronoun)
        #expect(counted.relevance.liveCategories == [.form, .tense, .doer])
    }

    @Test func theSplitStyleTicksGenderPersonAndNumberInPlaceOfTheDoer() {
        let counted = counter.count(firstOpen, doerQuestionStyle: .genderPersonNumber)
        #expect(counted.relevance.liveCategories == [.form, .tense, .gender, .person, .number])
    }

    /// The words are the same either way; only the rows differ.
    @Test func bothStylesCountTheSameWords() async throws {
        let pronoun = counter.count(firstOpen, doerQuestionStyle: .pronoun)
        let split = try await counter.recount(firstOpen, doerQuestionStyle: .genderPersonNumber)
        #expect(split.questionCount == pronoun.questionCount)
        #expect(split.questionCount == .words(1400))
        #expect(split.doerQuestionStyle == .genderPersonNumber)
    }
}
