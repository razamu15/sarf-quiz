// A Results miss, from answers built by hand: the word each kind of question was about, what was said beside what was right, the tip, and the chart See the table opens.

import SarfCore
@testable import SarfQuiz
@testable import SarfTips
import Testing
@testable import Awzan

@MainActor
@Suite("A Results miss")
struct ResultsMissTests {
    /// The one miss of a run made of `answers`.
    private func onlyMiss(of answers: [Answer], quizType: QuizType) throws -> ResultsModel.Miss {
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: quizType), doerRowName: .pronoun, readDayStreak: { 0 })
        try #require(model.misses.count == 1, "one of the answers is wrong")
        return model.misses[0]
    }

    // MARK: The word

    /// A parse card's word is the word on the card, with every reading it has.
    @Test func aParseCardsWordIsTheWordOnTheCard() throws {
        let miss = try onlyMiss(of: [ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer])],
                                quizType: .identify)
        #expect(miss.word == "تَنْصُرُ")
        #expect(miss.readings == ["she helps / will help", "you (m) help / will help"])
    }

    /// Which derivative and which form: the noun on the card.
    @Test func aDerivedNounOnTheCardIsTheWord() throws {
        let whichNoun = ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), picked: .derivedNounType(.ismFail))
        #expect(try onlyMiss(of: [whichNoun], quizType: .derived).word == "مُسْتَخْرَج")
        let whichForm = ResultsAnswers.choice(try ResultsAnswers.whichFormCard(), picked: .form(.iv))
        #expect(try onlyMiss(of: [whichForm], quizType: .derived).word == "مُسْتَخْرَج")
    }

    /// Pick the derivative shows the verb, so the word is the right option.
    @Test func pickTheDerivativesWordIsTheRightOption() throws {
        let answer = ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), picked: .word("مُسْتَخْرَج"))
        let miss = try onlyMiss(of: [answer], quizType: .derived)
        #expect(miss.word == "مُسْتَخْرِج")
        #expect(miss.readings == ["one who extracts"])
    }

    /// Match the meaning shows a reading, so the word is the right option, behind
    /// its particle when one governs it.
    @Test func aMeaningsWordIsTheRightOptionWithItsParticle() throws {
        let governed = ResultsAnswers.choice(try ResultsAnswers.meaningCard(), picked: .word("يَنْصُرَ"))
        #expect(try onlyMiss(of: [governed], quizType: .fromMeaning).word == "لَمْ يَنْصُرْ")
        let bare = ResultsAnswers.choice(try ResultsAnswers.meaningCard(governed: false), picked: .word("يَنْصُرَ"))
        #expect(try onlyMiss(of: [bare], quizType: .fromMeaning).word == "يَنْصُرُ")
    }

    /// Write the word describes it, so the word is the accepted spelling, not what
    /// was typed.
    @Test func aWrittenWordsWordIsTheAcceptedSpelling() throws {
        let miss = try onlyMiss(of: [try ResultsAnswers.written(right: false)], quizType: .produce)
        #expect(miss.word == "يَنْصُرَ")
    }

    // MARK: What was said

    /// A parse card lists only the rows answered wrong, in card order, each with
    /// the chips picked and the right ones as the row showed them.
    @Test func aParseMissListsOnlyTheRowsAnsweredWrong() throws {
        let card = try ResultsAnswers.taNsuruCard()
        let chip = ResultsAnswers.chip
        let doerOnly = try onlyMiss(of: [ResultsAnswers.parse(card, wrong: [.doer])], quizType: .identify)
        #expect(doerOnly.whatWasSaid == .parse(rowsMissed: [
            ResultsModel.MissedRow(axis: .doer, picked: [chip(.pronounSlot(.p3fs), true)],
                                   right: [chip(.pronounSlot(.p3fs), true), chip(.pronounSlot(.p2ms), true)]),
        ]))

        let miss = try onlyMiss(of: [ResultsAnswers.parse(card, wrong: [.doer, .tense])], quizType: .identify)
        #expect(miss.whatWasSaid == .parse(rowsMissed: [
            ResultsModel.MissedRow(axis: .tense, picked: [chip(.tense(.madi), false)],
                                   right: [chip(.tense(.mudari), true)]),
            ResultsModel.MissedRow(axis: .doer, picked: [chip(.pronounSlot(.p3fs), true)],
                                   right: [chip(.pronounSlot(.p3fs), true), chip(.pronounSlot(.p2ms), true)]),
        ]))
    }

    /// A choice miss gives the option picked and the right one, whole, so a
    /// meaning option keeps its particle.
    @Test func aChoiceMissGivesThePickedAndTheRightOptions() throws {
        let answer = ResultsAnswers.choice(try ResultsAnswers.meaningCard(), picked: .word("يَنْصُرَ"))
        let miss = try onlyMiss(of: [answer], quizType: .fromMeaning)
        let lan = ResultsAnswers.wordOption("يَنْصُرَ", false, particle: "لَنْ", madeFrom: try ResultsAnswers.yansuru(.nasb))
        let lam = ResultsAnswers.wordOption("يَنْصُرْ", true, particle: "لَمْ", madeFrom: try ResultsAnswers.yansuru(.jazm))
        #expect(miss.whatWasSaid == .choice(picked: [lan], right: [lam]))
    }

    /// The option picked is the one picked, not the first wrong one: the maṣdar,
    /// shown after the ism fāʿil, and the bare يَنْصُرُ, shown after لَنْ يَنْصُرَ.
    @Test func aChoiceMissGivesTheOptionPickedNotTheFirstWrongOne() throws {
        let chip = ResultsAnswers.chip
        let masdar = ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), picked: .derivedNounType(.masdar))
        #expect(try onlyMiss(of: [masdar], quizType: .derived).whatWasSaid
                == .choice(picked: [chip(.derivedNounType(.masdar), false)],
                           right: [chip(.derivedNounType(.ismMaful), true)]))

        let bare = ResultsAnswers.choice(try ResultsAnswers.meaningCard(), picked: .word("يَنْصُرُ"))
        let bareOption = ResultsAnswers.wordOption("يَنْصُرُ", false, madeFrom: try ResultsAnswers.yansuru(.raf))
        let lam = ResultsAnswers.wordOption("يَنْصُرْ", true, particle: "لَمْ", madeFrom: try ResultsAnswers.yansuru(.jazm))
        #expect(try onlyMiss(of: [bare], quizType: .fromMeaning).whatWasSaid
                == .choice(picked: [bareOption], right: [lam]))
    }

    /// A written miss keeps what was typed and the letters it differs at.
    @Test func aWrittenMissKeepsTheTextAndWhereItDiffers() throws {
        let miss = try onlyMiss(of: [try ResultsAnswers.written(right: false)], quizType: .produce)
        #expect(miss.whatWasSaid == .typed(text: "يَنْصُرُ", differingClusters: [3]))
    }

    /// يُنْصِرُ for يَنْصُرَ marks every wrong ḥaraka, as the quiz's diff does; يَنْصُ, a
    /// letter short, marks where it stops; يَنْصِرُوا, a letter more, marks the wrong
    /// ḥarakāt before the و and the و.
    @Test func aWrittenMissMarksEveryWrongHaraka() throws {
        let threeOff = try onlyMiss(of: [try ResultsAnswers.written(as: "يُنْصِرُ", divergeAt: 0)], quizType: .produce)
        #expect(threeOff.whatWasSaid == .typed(text: "يُنْصِرُ", differingClusters: [0, 2, 3]))
        let short = try onlyMiss(of: [try ResultsAnswers.written(as: "يَنْصُ", divergeAt: 3)], quizType: .produce)
        #expect(short.whatWasSaid == .typed(text: "يَنْصُ", differingClusters: [3]))
        let longer = try onlyMiss(of: [try ResultsAnswers.written(as: "يَنْصِرُوا", divergeAt: 2)], quizType: .produce)
        #expect(longer.whatWasSaid == .typed(text: "يَنْصِرُوا", differingClusters: [2, 3, 4]))
    }

    // MARK: The tip and the chart

    /// The tip is the first one the answer sheet showed: the first missed row's, in card order.
    @Test func theTipIsTheSheetsFirst() throws {
        let doerMissed = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer])
        #expect(try onlyMiss(of: [doerMissed], quizType: .identify).tip == .named("doer-same-hiya-anta"))

        let tenseAndDoerMissed = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.tense, .doer])
        #expect(Tip.forEachMissedRow(of: tenseAndDoerMissed).map(\.tip)
                == [.named("tense-prefix-in-front"), .named("doer-same-hiya-anta")])
        #expect(try onlyMiss(of: [tenseAndDoerMissed], quizType: .identify).tip == .named("tense-prefix-in-front"))
    }

    /// A conjugated word has a chart to open, outlined as the quiz's Full table
    /// outlines it: on a parse card every cell the doer row grades right, she and
    /// you (m) for تَنْصُرُ, the one missed among them. A derived noun has none.
    @Test func onlyAConjugatedWordHasAChart() throws {
        let parse = ResultsAnswers.parse(try ResultsAnswers.taNsuruCard(), wrong: [.doer])
        #expect(try onlyMiss(of: [parse], quizType: .identify).chart
                == QuizModel.FullTableChart(wordSpec: parse.question.wordSpec, shape: .mudariMalumRaf,
                                            outlinedSlots: [.p3fs, .p2ms], otherMoods: [.nasb, .jazm]))
        #expect(try onlyMiss(of: [try ResultsAnswers.written(right: false)], quizType: .produce).chart != nil)
        let derived = ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), picked: .derivedNounType(.masdar))
        let derivedMiss = try onlyMiss(of: [derived], quizType: .derived)
        #expect(derivedMiss.chart == nil)
        #expect(derivedMiss.wordSpec == derived.question.wordSpec)
    }

    /// See the table on a manṣūb هُنَّ opens the marfūʿ chart, as the quiz's Full table does.
    /// The miss still names the word the question drew.
    @Test func aMabniPresentsTableIsMarfu() throws {
        let card = try FullTableCards.card("نصر", .i, .nasb, .p3fp, irab: [.mabni], doer: [.p3fp])
        let miss = try onlyMiss(of: [ResultsAnswers.parse(card, wrong: [.doer])], quizType: .identify)
        #expect(miss.chart?.shape == .mudariMalumRaf)
        #expect(miss.chart == QuizModel.fullTableChart(of: card))
        #expect(miss.wordSpec == card.wordSpec)
    }

    /// Only wrong answers are misses, in the order asked.
    @Test func onlyWrongAnswersAreMissesInTheOrderAsked() throws {
        let answers = [
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.pickTheDoerNounCard(), right: false),
            try ResultsAnswers.choice(try ResultsAnswers.whichFormCard(), right: true),
            try ResultsAnswers.choice(try ResultsAnswers.whichNounCard(), right: false),
        ]
        let model = ResultsModel(finished: try ResultsAnswers.finishedRun(of: answers, quizType: .derived), doerRowName: .pronoun, readDayStreak: { 0 })
        #expect(model.misses.map(\.word) == ["مُسْتَخْرِج", "مُسْتَخْرَج"])
        #expect(model.exits == [.sameSetupAgain, .done])
    }
}
