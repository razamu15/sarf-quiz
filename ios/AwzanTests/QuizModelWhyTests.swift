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
            axis: .voice, rowName: "Voice", pickedHead: "You picked",
            picked: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
            right: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
            words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "تُنْصَرُ", differingLetters: [0, 2])),
                                right: WhyCardWord(particle: nil, word: "تَنْصُرُ", differingLetters: [0, 2])),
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
        #expect(try pickedWord(cards[.form]) == WhyCardWord(particle: nil, word: "تُنَاصِرُ", differingLetters: [0, 1, 2, 3]))
        #expect(try pickedWord(cards[.tense]).word == "نَصَرَتْ")
        #expect(try pickedWord(cards[.mood]) == WhyCardWord(particle: "لَنْ", word: "تَنْصُرَ", differingLetters: [3]))
        #expect(cards.values.allSatisfy { $0.pickedHead == "You picked" })
        #expect(cards[.doer]?.words == nil)
        #expect(cards[.doer]?.tip == QuizCopy.tipLine(.doerSameHiyaAnta))
        #expect(cards[.doer]?.picked == [ChipLabel(english: "she", arabic: "هِيَ")])
        #expect(cards[.doer]?.right == [ChipLabel(english: "she", arabic: "هِيَ"),
                                        ChipLabel(english: "you (m)", arabic: "أَنْتَ")])
    }

    /// Picks that make no word: each card says why, beside the card's word uncoloured.
    @Test func aPickThatMakesNoWordSaysWhy() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.tense(.amr), in: .tense)
        model.tapChip(.irabState(.mabni), in: .mood)
        model.tapChip(.voice(.malum), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.tapChip(.pronounSlot(.p2ms), in: .doer)
        model.check()
        let cards = explanations(of: model)
        #expect(Set(cards.keys) == [.tense, .mood])
        let tanSuru = WhyCardWord(particle: nil, word: "تَنْصُرُ", differingLetters: [])
        #expect(cards[.tense]?.words == WhyCardWords(picked: .noWord(reason: "there is no command for هِيَ"), right: tanSuru))
        #expect(cards[.mood]?.words
                == WhyCardWords(picked: .noWord(reason: "a present is mabnī only for هُنَّ and أَنْتُنَّ"), right: tanSuru))
        #expect(cards[.tense]?.pickedHead == "You picked")
    }

    /// A row with more than one wrong chip holds its labels alone.
    @Test func twoWrongChipsHaveNoWordsAndNoReason() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.tense(.mudari), in: .tense)
        model.tapChip(.irabState(.nasb), in: .mood)
        model.tapChip(.irabState(.jazm), in: .mood)
        model.tapChip(.voice(.malum), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.tapChip(.pronounSlot(.p2ms), in: .doer)
        model.check()
        let mood = try #require(explanations(of: model)[.mood])
        #expect(mood.words == nil)
        #expect(mood.pickedHead == "You picked")
    }

    /// A made-up word keeps its own box and line, and the card's word keeps its particle.
    @Test func theColumnsTakeWhatTheWrongPickMakes() throws {
        let pair = try #require(PickedWordPair(pickedWord: "يُدَالَى", cardWord: "يُدَلَّى"))
        let madeUp = WhyCardWords(WrongPickWords(pickedWord: .asIfInUnlistedForm(pair, .iii), cardWord: "يُدَلَّى",
                                                 cardWordAfter: nil))
        #expect(madeUp.picked == .wouldBe(WhyCardWord(particle: nil, word: "يُدَالَى",
                                                      differingLetters: pair.pickedWordDiffering),
                                          note: "not a form we list for this verb"))
        #expect(madeUp.right == WhyCardWord(particle: nil, word: "يُدَلَّى", differingLetters: pair.cardWordDiffering))
        let mabni = WhyCardWords(WrongPickWords(pickedWord: .noWord(.presentIsMurab), cardWord: "يَكْتُبَ",
                                                cardWordAfter: .lan))
        #expect(mabni.right == WhyCardWord(particle: "لَنْ", word: "يَكْتُبَ", differingLetters: []))
    }

    /// The word in the picked column; stops the test when the column has none.
    private func pickedWord(_ explanation: QuizModel.RowExplanation?) throws -> WhyCardWord {
        guard case .made(let word)? = explanation?.words?.picked else {
            Issue.record("no word of the verb: \(String(describing: explanation?.words))")
            throw CancellationError()
        }
        return word
    }
}
