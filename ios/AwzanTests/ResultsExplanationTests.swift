// The pop-up each line of a miss card opens, from answers built by hand: a parse row's is the quiz's Explain card, a choice's and a typed answer's are worded from the miss.

import SarfCore
@testable import SarfQuiz
@testable import SarfTips
import Testing
@testable import Awzan

@MainActor
@Suite("A miss card's pop-ups")
struct ResultsExplanationTests {
    /// The model of a run made of `answer`, and its one miss.
    private func modelAndMiss(of answer: Answer, quizType: QuizType) throws -> (ResultsModel, ResultsModel.Miss) {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: [answer], quizType: quizType),
                                 doerRowName: .pronoun, readDayStreak: { 0 })
        return (model, try #require(model.misses.first))
    }

    /// The pop-ups of the one miss of a run made of `answer`.
    private func explanations(of answer: Answer, quizType: QuizType) throws -> [ResultsModel.MissExplanation] {
        let (model, miss) = try modelAndMiss(of: answer, quizType: quizType)
        return model.explanations(of: miss, lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
    }

    /// A parse miss has one pop-up per row missed, in card order, one for each line of
    /// its card: the quiz's Explain card of that row, with the row's own tip.
    @Test func aParseMissHasTheQuizsCardForEachRowMissed() throws {
        let answer = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.tense, .doer])
        let (model, miss) = try modelAndMiss(of: answer, quizType: .identify)
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()
        let popUps = model.explanations(of: miss, lexicon: lexicon, conjugation: conjugation)

        #expect(miss.lineCount == 2)
        #expect(popUps.map(\.title) == ["Tense", "Pronoun"])
        #expect(popUps.map(\.tip) == [QuizCopy.tipLine(.named("tense-prefix-in-front")),
                                      QuizCopy.tipLine(.named("doer-same-hiya-anta"))])
        let quizCards = QuizModel.rowExplanations(of: answer, doerRowName: .pronoun,
                                                  lexicon: lexicon, conjugation: conjugation)
        #expect(popUps.map(\.contents) == quizCards.map(\.contents))
        // The table opens where the quiz's card opens it: on the Pronoun row, marked.
        #expect(popUps.map(\.table) == quizCards.map(\.table))
        #expect(popUps[0].table == nil)
        #expect(popUps[1].table != nil)
    }

    /// A choice miss has one pop-up, titled as By question names it: what was picked
    /// beside what is right, a word behind its particle, and the tip.
    @Test func aChoiceMissHasOnePopUp() throws {
        let meaning = ResultsAnswers.choice(try ResultsAnswers.meaningCard(), picked: .word("يَنْصُرَ"))
        let popUps = try explanations(of: meaning, quizType: .fromMeaning)
        try #require(popUps.count == 1)
        #expect(popUps[0].title == "Pick the verb from its meaning")
        #expect(popUps[0].contents == .pickedAgainstRight(
            pickedHead: "You picked", picked: [ChipLabel(arabic: "لَنْ يَنْصُرَ")],
            rightHead: "It is", right: [ChipLabel(arabic: "لَمْ يَنْصُرْ")], words: nil))
        #expect(popUps[0].tip == Tip.forEachMissedRow(of: meaning).first.map { QuizCopy.tipLine($0.tip) })
        #expect(popUps[0].table == nil)

        let masdar = ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), picked: .derivedNounType(.masdar))
        let nounPopUp = try #require(try explanations(of: masdar, quizType: .derived).first)
        #expect(nounPopUp.title == "Which derivative it is")
        guard case .pickedAgainstRight(_, let picked, _, let right, nil) = nounPopUp.contents else {
            Issue.record("a choice's pop-up sets the two side by side, with no words")
            return
        }
        #expect(picked == [ChipLabel(english: DerivedNounType.masdar.term.english, arabic: DerivedNounType.masdar.term.arabic)])
        #expect(right == [ChipLabel(english: DerivedNounType.ismMaful.term.english,
                                    arabic: DerivedNounType.ismMaful.term.arabic)])
    }

    /// A typed miss has one pop-up: the word as written beside the accepted one, the
    /// letters that differ marked in both.
    @Test func aTypedMissSetsTheTwoWordsSideBySide() throws {
        let answer = try ResultsAnswers.written(right: false)
        let (_, miss) = try modelAndMiss(of: answer, quizType: .produce)
        let popUps = try explanations(of: answer, quizType: .produce)

        #expect(miss.lineCount == 1)
        try #require(popUps.count == 1)
        #expect(popUps[0].title == "Write the word")
        #expect(popUps[0].contents == .pickedAgainstRight(
            pickedHead: "You wrote", picked: [], rightHead: "It is", right: [],
            words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "يَنْصُرُ", differingLetters: [3])),
                                right: WhyCardWord(particle: nil, word: "يَنْصُرَ", differingLetters: [3]))))
    }
}
