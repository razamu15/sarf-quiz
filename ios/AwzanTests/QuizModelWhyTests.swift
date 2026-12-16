// The Quiz model's Explain cards: one per missed parse row with something to say, through the real lexicon and service.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz
@testable import SarfTips

@Suite("The Quiz model's Explain cards") @MainActor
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
            contents: .pickedAgainstRight(
                pickedHead: "You picked", picked: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
                rightHead: "It is", right: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
                words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "تُنْصَرُ", differingLetters: [0, 2])),
                                    right: WhyCardWord(particle: nil, word: "تَنْصُرُ", differingLetters: [0, 2]))),
            tip: QuizCopy.tipLine(.named("voice-prefix-damma")), table: nil))
        #expect(Array(explanations(of: model).keys) == [.voice])
    }

    /// Every row missed: a card for each. The doer row's lists both its right chips, since
    /// she alone picked leaves you (m) out but picks nothing wrong.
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
        #expect(try [cards[.form], cards[.tense], cards[.mood], cards[.voice]]
            .allSatisfy { try columns($0).pickedHead == "You picked" })
        #expect(cards[.doer] == QuizModel.RowExplanation(
            axis: .doer, rowName: "Pronoun",
            contents: .rightAnswers(found: "Both are right. You found one of the two.", answers: [
                WhyCardRightAnswer(name: "she", isPicked: true, status: "you picked this", pronoun: "هِيَ",
                                   particle: nil, word: "تَنْصُرُ", meaning: nil),
                WhyCardRightAnswer(name: "you (m)", isPicked: false, status: "you missed this", pronoun: "أَنْتَ",
                                   particle: nil, word: "تَنْصُرُ", meaning: nil),
            ]),
            tip: QuizCopy.tipLine(.named("doer-same-hiya-anta")),
            table: QuizModel.WhyCardTable(
                chart: try #require(model.answerSheet?.fullTable),
                marks: .pronounPicks(right: [.p3fs], wrong: []),
                answerLine: "It is هِيَ or أَنْتَ. You picked هِيَ ✓.")))
        // The doer's card opens the chart the sheet opens; the other four rows have no button.
        #expect([ParseAxis.form, .tense, .mood, .voice].allSatisfy { cards[$0]?.table == nil })
    }

    /// A wrong chip beside a right one keeps the two columns, whose right one says that both
    /// its chips are right.
    @Test func aWrongPickAgainstTwoRightChipsSaysBothAreRight() throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.tense(.mudari), in: .tense)
        model.tapChip(.irabState(.raf), in: .mood)
        model.tapChip(.voice(.malum), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.tapChip(.pronounSlot(.p3ms), in: .doer)
        model.check()
        let doer = try columns(explanations(of: model)[.doer])
        #expect(doer.rightHead == "Right answers")
        // Its table is the sheet's chart, with she filled, you (m) hatched and he crossed.
        let table = try #require(explanations(of: model)[.doer]?.table)
        #expect(table.chart == model.answerSheet?.fullTable)
        #expect(table.marks == .pronounPicks(right: [.p3fs], wrong: [.p3ms]))
        #expect(table.answerLine == "It is هِيَ or أَنْتَ. You picked هِيَ ✓ and هُوَ ✕.")
        #expect(doer.right == [ChipLabel(english: "she", arabic: "هِيَ"), ChipLabel(english: "you (m)", arabic: "أَنْتَ")])
        #expect(doer.words?.picked == .made(WhyCardWord(particle: nil, word: "يَنْصُرُ", differingLetters: [0])))
        // You picked names he alone: she was picked too, but she is right.
        guard case .pickedAgainstRight(_, let picked, _, _, _)? = explanations(of: model)[.doer]?.contents else {
            Issue.record("not two columns"); return
        }
        #expect(picked == [ChipLabel(english: "he", arabic: "هُوَ")])
    }

    /// A chip's word takes its pronoun, then its particle, before it, and its English under
    /// it; a chip no cell spells keeps the word alone.
    @Test func aRightAnswerReadsItsPronounAndParticleBeforeTheWord() throws {
        let nasb = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
        func answer(_ place: RightChipPlace) -> WhyCardRightAnswer {
            WhyCardRightAnswer(RightChipReading(key: .irabState(.nasb), isPicked: false, place: place), cardWord: "تُسَامِي")
        }
        func expected(pronoun: String?, particle: String?, meaning: String?) -> WhyCardRightAnswer {
            WhyCardRightAnswer(name: "manṣūb", isPicked: false, status: "you missed this", pronoun: pronoun,
                               particle: particle, word: "تُسَامِي", meaning: meaning)
        }
        let cell = ChartCell(shape: nasb, slot: .p2fs)
        #expect(answer(.cell(cell, pronoun: .p2fs, particle: .lan, meaning: nil))
                == expected(pronoun: "أَنْتِ", particle: "لَنْ", meaning: nil))
        #expect(answer(.cell(cell, pronoun: nil, particle: .lan, meaning: "you"))
                == expected(pronoun: nil, particle: "لَنْ", meaning: "you"))
        #expect(answer(.cell(cell, pronoun: nil, particle: nil, meaning: nil)) == expected(pronoun: nil, particle: nil, meaning: nil))
        #expect(answer(.noCell) == expected(pronoun: nil, particle: nil, meaning: nil))
    }

    /// A Person answer in the list is named in full, and mabnī keeps its note; the rest are
    /// their chips' English.
    @Test func aRightAnswerIsNamedInFull() {
        func name(_ key: OptionKey) -> String {
            WhyCardRightAnswer(RightChipReading(key: key, isPicked: false, place: .noCell), cardWord: "تَنْصُرُ").name
        }
        #expect(name(.grammaticalPerson(.first)) == "1st person")
        #expect(name(.grammaticalPerson(.second)) == "2nd person")
        #expect(name(.grammaticalPerson(.third)) == "3rd person")
        #expect(name(.irabState(.mabni)) == "mabnī — no iʿrāb")
        #expect(name(.irabState(.raf)) == "marfūʿ")
        #expect(name(.pronounSlot(.p2ms)) == "you (m)")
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
        #expect(try columns(cards[.tense]).words == WhyCardWords(picked: .noWord(reason: WhyCardNote("there is no command", "for هِيَ")), right: tanSuru))
        #expect(try columns(cards[.mood]).words
                == WhyCardWords(picked: .noWord(reason: WhyCardNote("a present is mabnī", "only for هُنَّ and أَنْتُنَّ")), right: tanSuru))
        #expect(try columns(cards[.tense]).pickedHead == "You picked")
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
        let mood = try columns(explanations(of: model)[.mood])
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
                                          note: WhyCardNote("not a form we list for this verb")))
        #expect(madeUp.right == WhyCardWord(particle: nil, word: "يُدَلَّى", differingLetters: pair.cardWordDiffering))
        let mabni = WhyCardWords(WrongPickWords(pickedWord: .noWord(.presentIsMurab), cardWord: "يَكْتُبَ",
                                                cardWordAfter: .lan))
        #expect(mabni.right == WhyCardWord(particle: "لَنْ", word: "يَكْتُبَ", differingLetters: []))
    }

    /// What a card's two columns hold; stops the test when it has none.
    private func columns(_ explanation: QuizModel.RowExplanation?) throws
        -> (pickedHead: String, rightHead: String, right: [ChipLabel], words: WhyCardWords?) {
        guard case .pickedAgainstRight(let pickedHead, _, let rightHead, let right, let words)? = explanation?.contents else {
            Issue.record("not a card of two columns: \(String(describing: explanation?.contents))")
            throw CancellationError()
        }
        return (pickedHead, rightHead, right, words)
    }

    /// The word in the picked column; stops the test when the column has none.
    private func pickedWord(_ explanation: QuizModel.RowExplanation?) throws -> WhyCardWord {
        let words = try columns(explanation).words
        guard case .made(let word)? = words?.picked else {
            Issue.record("no word of the verb: \(String(describing: words))")
            throw CancellationError()
        }
        return word
    }
}
