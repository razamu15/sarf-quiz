// The Quiz model's answer sheet, word for word: the verdict, the rows missed, the readings, a typed miss, the tips, the chart and Continue.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

/// A model over a run that asks these questions.
///
/// Used by: the tests below.
@MainActor
private func modelAsking(_ questions: [Question]) throws -> QuizModel {
    QuizModel(run: try QuizModelRuns.asking(questions))
}

/// The tip of that name in the table, or the test fails.
///
/// Used by: the tests below.
private func tip(_ id: String) throws -> Tip {
    try #require(Tip.all.first { $0.id == id }, "no tip \(id)")
}

@Suite("The Quiz model's answer sheet") @MainActor
struct QuizModelSheetTests {
    /// No sheet until the question is checked.
    @Test func noSheetBeforeCheck() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        #expect(model.answerSheet == nil)
    }

    /// تَنْصُرُ with she alone picked: Not quite, the doer row named, both readings, the explanation, the first two
    /// doer tips, the chart with she and you (m) outlined, and See results on the only question.
    @Test func theParseCardWithTheDoerRowMissed() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        QuizModelAnswers.taNsuru(model, wrong: [.doer])
        let question = try QuizModelQuestions.taNsuru()
        let expected = QuizModel.AnswerSheetContent(
            isCorrect: false,
            verdictNote: [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")],
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: QuizModel.FullTableChart(wordSpec: question.wordSpec, shape: .mudariMalumRaf,
                                                outlinedSlots: [.p3fs, .p2ms]),
            typedMiss: nil,
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ", source: "from نَصَرَ يَنْصُرُ · Form I",
                line: [AnswerSheetFact(arabic: "مُضَارِع", english: "present"),
                       AnswerSheetFact(arabic: "مَعْرُوف", english: "maʿrūf"),
                       AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ"),
                       AnswerSheetFact(arabic: "هِيَ", english: "she")],
                notes: ["It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.",
                        "One written form, several readings: who the doer can be."]),
            tips: [QuizCopy.tipLine(try tip("taa-serves-hiya-and-anta")),
                   QuizCopy.tipLine(try tip("select-every-matching-pronoun"))],
            continueStep: .seeResults)
        #expect(model.answerSheet == expected)
        #expect(model.answerSheet?.verdict == .cross)
        #expect(model.answerSheet?.verdictWord == "Not quite")
        #expect(model.answerSheet?.continueLabel == "See results")
        #expect(model.answerSheet?.fullTable?.label == "Form I · muḍāriʿ · maʿrūf · marfūʿ")
    }

    /// Two rows missed are both named, in card order.
    @Test func twoRowsMissedAreBothNamed() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        QuizModelAnswers.taNsuru(model, wrong: [.tense, .doer])
        #expect(model.answerSheet?.verdictNote == [.plain("Three rows right · "), .axisName("Tense"), .plain(" and "),
                                                   .axisName("Who the doer can be"), .plain(" missed.")])
        #expect(model.answerSheet?.tips.count == 2)
    }

    /// A right card: Correct, no note and no tips; the chart is still there.
    @Test func theParseCardRight() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        QuizModelAnswers.taNsuru(model, wrong: [])
        let sheet = try #require(model.answerSheet)
        #expect(sheet.isCorrect)
        #expect(sheet.verdict == .tick)
        #expect(sheet.verdictWord == "Correct")
        #expect(sheet.verdictNote == nil)
        #expect(sheet.tips.isEmpty)
        #expect(sheet.fullTable?.outlinedSlots == [.p3fs, .p2ms])
    }

    /// A card with no doer row outlines the drawn cell alone.
    @Test func aCardWithNoDoerRowOutlinesTheDrawnCell() throws {
        let model = try modelAsking([try QuizModelQuestions.presentOnly()])
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.irabState(.nasb), in: .mood)
        model.check()
        let chart = try #require(model.answerSheet?.fullTable)
        #expect(chart.outlinedSlots == [.p3ms])
        #expect(chart.shape == ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
    }

    /// Continue reads Continue while another question follows.
    @Test func continueWhileAnotherFollows() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru(), try QuizModelQuestions.yansura()])
        QuizModelAnswers.taNsuru(model, wrong: [])
        #expect(model.answerSheet?.continueStep == .nextQuestion)
        #expect(model.answerSheet?.continueLabel == "Continue")
    }

    // MARK: A typed answer

    /// يَنْصُرُ typed for يَنْصُرَ: the diff marks the fourth letter and says so, and the chart outlines he.
    @Test func aTypedMissShowsWhereItWentWrong() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يَنْصُرُ")
        model.check()
        let sheet = try #require(model.answerSheet)
        #expect(!sheet.isCorrect)
        #expect(sheet.typedMiss == QuizModel.TypedMiss(typed: "يَنْصُرُ", expected: "يَنْصُرَ", divergeAt: 3,
                                                       note: "It diverges at letter 4."))
        #expect(sheet.verdictNote == nil)
        #expect(sheet.readings == ["“he will not help”"])
        #expect(sheet.fullTable?.outlinedSlots == [.p3ms])
    }

    /// The typed miss shows the word as graded, trimmed.
    @Test func aTypedMissShowsTheWordTrimmed() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText(" يَنْصُرُ ")
        model.check()
        #expect(model.answerSheet?.typedMiss?.typed == "يَنْصُرُ")
    }

    /// A typed word that is right has no diff.
    @Test func aRightTypedWordHasNoMiss() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يَنْصُرَ")
        model.check()
        #expect(model.answerSheet?.isCorrect == true)
        #expect(model.answerSheet?.typedMiss == nil)
    }

    /// A Form X word's chart is Form X's, and the peek's head names it so.
    @Test func aChartOutsideFormINamesItsForm() throws {
        let question = try QuizModelQuestions.yastakhriju()
        let model = try modelAsking([question])
        model.enterText("يَسْتَخْرِجُ")
        model.check()
        let chart = try #require(model.answerSheet?.fullTable)
        #expect(chart == QuizModel.FullTableChart(wordSpec: question.wordSpec, shape: .mudariMalumRaf,
                                                  outlinedSlots: [.p3ms]))
        #expect(chart.label == "Form X · muḍāriʿ · maʿrūf · marfūʿ")
    }

    // MARK: Choice questions

    /// A meaning question answered wrong: no note and no diff; the chart outlines the drawn cell, and names its chart
    /// as the peek's head does.
    @Test func aMeaningMiss() throws {
        let model = try modelAsking([try QuizModelQuestions.tunsara(.one)])
        model.tapOption(.word("نُصِرَتْ"))
        let sheet = try #require(model.answerSheet)
        #expect(!sheet.isCorrect)
        #expect(sheet.verdictNote == nil)
        #expect(sheet.typedMiss == nil)
        #expect(sheet.fullTable?.outlinedSlots == [.p3fs])
        #expect(sheet.fullTable?.shape == ChartShape(tense: .mudari, voice: .majhul, mood: .nasb))
        #expect(sheet.fullTable?.label == "Form I · muḍāriʿ · majhūl · manṣūb")
    }

    /// A derived noun sits in no chart, so its sheet has no Full table, and a noun with no reading has no reading line.
    @Test func aDerivedNounHasNoChart() throws {
        let model = try modelAsking([try QuizModelQuestions.whichNoun()])
        model.tapOption(.derivedNounType(.ismMaful))
        let sheet = try #require(model.answerSheet)
        #expect(sheet.isCorrect)
        #expect(sheet.fullTable == nil)
        #expect(sheet.readings.isEmpty)
        #expect(sheet.facts == AnswerSheetFacts(
            word: "مُسْتَخْرَج", source: "from اِسْتَخْرَجَ يَسْتَخْرِجُ · Form X",
            line: [AnswerSheetFact(arabic: "اسْم مَفْعُول", english: "receiver noun")], notes: []))
    }
}
