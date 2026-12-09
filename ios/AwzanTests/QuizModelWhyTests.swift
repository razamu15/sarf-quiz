// The Quiz model's Why? cards: one per missed parse row with something to say, through the real lexicon and service.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

@Suite("The Quiz model's Why? cards") @MainActor
struct QuizModelWhyTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    private func explanations(of model: QuizModel) -> [ParseAxis: QuizModel.RowExplanation] {
        model.rowExplanations(lexicon: lexicon, conjugation: conjugation)
    }

    @Test func noneBeforeCheck() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        #expect(explanations(of: model).isEmpty)
    }

    @Test func noneOnARightCard() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        QuizModelAnswers.taNsuru(model, wrong: [])
        #expect(explanations(of: model).isEmpty)
    }

    @Test func noneOnATypedQuestion() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.yansura()]), doerRowName: .pronoun)
        model.enterText("يَنْصُرُ")
        model.check()
        #expect(explanations(of: model).isEmpty)
    }

    /// تَنْصُرُ with maʿrūf left for majhūl: the voice row's card names both picks, sets
    /// تُنْصَرُ beside تَنْصُرُ with the two vowels marked, and gives the prefix tip.
    @Test func theVoiceRowHasBothWordsAndItsTip() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.tense(.mudari), in: .tense)
        model.tapChip(.irabState(.raf), in: .mood)
        model.tapChip(.voice(.majhul), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.tapChip(.pronounSlot(.p2ms), in: .doer)
        model.check()
        let voice = try #require(explanations(of: model)[.voice])
        #expect(voice == QuizModel.RowExplanation(
            axis: .voice, rowName: "Voice",
            picked: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
            right: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
            words: WhyCardWordPair(picked: "تُنْصَرُ", pickedLetters: [0, 2], right: "تَنْصُرُ", rightLetters: [0, 2]),
            tip: QuizCopy.tipLine(.voicePrefixDamma)))
        #expect(Array(explanations(of: model).keys) == [.voice])
    }

    /// Every row missed: a card for each, the doer row's without words, since she alone
    /// picked leaves you (m) out but picks nothing wrong.
    @Test func everyRowMissedHasACard() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(.iii), in: .form)
        model.tapChip(.tense(.madi), in: .tense)
        model.tapChip(.irabState(.nasb), in: .mood)
        model.tapChip(.voice(.majhul), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.check()
        let cards = explanations(of: model)
        #expect(Set(cards.keys) == [.form, .tense, .mood, .voice, .doer])
        #expect(cards[.form]?.words?.picked == "تُنَاصِرُ")
        #expect(cards[.tense]?.words?.picked == "نَصَرَتْ")
        #expect(cards[.mood]?.words?.picked == "تَنْصُرَ")
        #expect(cards[.doer]?.words == nil)
        #expect(cards[.doer]?.tip == QuizCopy.tipLine(.doerSameHiyaAnta))
        #expect(cards[.doer]?.picked == [ChipLabel(english: "she", arabic: "هِيَ")])
        #expect(cards[.doer]?.right == [ChipLabel(english: "she", arabic: "هِيَ"),
                                        ChipLabel(english: "you (m)", arabic: "أَنْتَ")])
    }
}
