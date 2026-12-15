// The Quiz model's answer sheet, word for word: the verdict, the rows missed, a typed miss, the tips, the chart and Continue.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz
@testable import SarfTips

/// A model over a run that asks these questions.
///
/// Used by: the tests below.
@MainActor
private func modelAsking(_ questions: [Question]) throws -> QuizModel {
    QuizModel(run: try QuizModelRuns.asking(questions), doerRowName: .pronoun)
}

/// A tip as the sheet shows it under a row's name, or with none.
///
/// Used by: the tests below.
private func sheetTip(_ rowName: String?, _ tip: Tip) -> AnswerSheetTip {
    AnswerSheetTip(rowName: rowName, line: QuizCopy.tipLine(tip))
}

@Suite("The Quiz model's answer sheet") @MainActor
struct QuizModelSheetTests {
    /// No sheet until the question is checked.
    @Test func noSheetBeforeCheck() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        #expect(model.answerSheet == nil)
    }

    /// تَنْصُرُ with she alone picked: Not quite, the doer row named, See why on the pull bar, the explanation, the doer
    /// row's tip under its name, the chart with she and you (m) outlined, and See results on the only question.
    @Test func theParseCardWithTheDoerRowMissed() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        QuizModelAnswers.taNsuru(model, wrong: [.doer])
        let question = try QuizModelQuestions.taNsuru()
        let expected = QuizModel.AnswerSheetContent(
            isCorrect: false,
            verdictNote: "1 mistake",
            incorrectRows: ["Pronoun"],
            seeMore: "See why",
            fullTable: QuizModel.FullTableChart(wordSpec: question.wordSpec, shape: .mudariMalumRaf,
                                                outlinedSlots: [.p3fs, .p2ms], otherMoods: []),
            typedMiss: nil,
            // The hand-written question has no root fact and no parts for its pronoun, as an answer saved
            // before either was kept, so the pronoun is named in the grid.
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ",
                pronounParts: [], source: .sample(verb: "نَصَرَ يَنْصُرُ", note: "Form I · bāb نَصَرَ يَنْصُرُ"),
                grid: [AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                       AnswerSheetFact(label: "Voice", arabic: "مَعْرُوف", english: "maʿrūf"),
                       AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"),
                       AnswerSheetFact(label: "Pronoun", arabic: "هِيَ", english: "she")],
                notes: ["One written form, several readings: who the doer can be."]),
            tips: [sheetTip("Pronoun", .named("doer-same-hiya-anta"))],
            continueStep: .seeResults)
        #expect(model.answerSheet == expected)
        #expect(model.answerSheet?.verdict == .cross)
        #expect(model.answerSheet?.verdictWord == "Not quite")
        #expect(model.answerSheet?.continueLabel == "See results")
        #expect(model.answerSheet?.fullTable?.label == "Form I · muḍāriʿ · maʿrūf · marfūʿ")
    }

    /// Two rows missed are both named, in card order, and each has its own tip under its name.
    @Test func twoRowsMissedAreBothNamed() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        QuizModelAnswers.taNsuru(model, wrong: [.tense, .doer])
        #expect(model.answerSheet?.verdictNote == "2 mistakes")
        #expect(model.answerSheet?.incorrectRows == ["Tense", "Pronoun"])
        #expect(model.answerSheet?.tips == [sheetTip("Tense", .named("tense-prefix-in-front")),
                                            sheetTip("Pronoun", .named("doer-same-hiya-anta"))])
    }

    /// Every row missed: a tip for each, in card order, under the name the card gives the row. Nothing caps them.
    @Test func everyRowMissedHasATipUnderItsName() throws {
        let model = try modelAsking([try QuizModelQuestions.taNsuru()])
        model.tapChip(.form(.iii), in: .form)
        model.tapChip(.tense(.madi), in: .tense)
        model.tapChip(.irabState(.nasb), in: .mood)
        model.tapChip(.voice(.majhul), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.check()
        let sheet = try #require(model.answerSheet)
        #expect(sheet.tips.map(\.rowName) == ["Form", "Tense", "Iʿrāb", "Voice", "Pronoun"])
        #expect(sheet.tips[3] == sheetTip("Voice", .named("voice-prefix-damma")))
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
        #expect(sheet.seeMore == "See the word")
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
        #expect(sheet.typedMiss == QuizModel.TypedMiss(typed: "يَنْصُرُ", expected: "يَنْصُرَ", differingClusters: [3],
                                                       note: "It diverges at letter 4."))
        #expect(sheet.verdictNote == nil)
        #expect(sheet.seeMore == "See why")
        #expect(sheet.tips == [sheetTip(nil, .named("produce-nasb-fatha"))])
        #expect(sheet.fullTable?.outlinedSlots == [.p3ms])
    }

    /// يُنْصِرُ typed for يَنْصُرَ: three ḥarakāt wrong, so the diff marks all three
    /// letters, and the note counts them.
    @Test func aTypedMissMarksEveryWrongHaraka() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يُنْصِرُ")
        model.check()
        #expect(model.answerSheet?.typedMiss == QuizModel.TypedMiss(
            typed: "يُنْصِرُ", expected: "يَنْصُرَ", differingClusters: [0, 2, 3], note: "3 letters differ."))
    }

    /// يَنْصِرُوا typed for يَنْصُرَ: a letter more at و. The letters before it pair up, so
    /// صِ and رُ are marked with it; nothing after it is.
    @Test func aTypedMissWithALetterMoreMarksWhatCanBeKnown() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يَنْصِرُوا")
        model.check()
        #expect(model.answerSheet?.typedMiss == QuizModel.TypedMiss(
            typed: "يَنْصِرُوا", expected: "يَنْصُرَ", differingClusters: [2, 3, 4], note: "3 letters differ."))
    }

    /// يَنْصُ typed for يَنْصُرَ: a letter short, every mark before it right, so one letter
    /// is marked and the note names it as before.
    @Test func aTypedMissThatStopsShortNamesTheLetter() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يَنْصُ")
        model.check()
        #expect(model.answerSheet?.typedMiss == QuizModel.TypedMiss(
            typed: "يَنْصُ", expected: "يَنْصُرَ", differingClusters: [3], note: "It diverges at letter 4."))
    }

    /// The typed miss shows the word as graded, trimmed.
    @Test func aTypedMissShowsTheWordTrimmed() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText(" يَنْصُرُ ")
        model.check()
        #expect(model.answerSheet?.typedMiss?.typed == "يَنْصُرُ")
    }

    /// A typed word that is right has no diff and no tip.
    @Test func aRightTypedWordHasNoMiss() throws {
        let model = try modelAsking([try QuizModelQuestions.yansura()])
        model.enterText("يَنْصُرَ")
        model.check()
        #expect(model.answerSheet?.isCorrect == true)
        #expect(model.answerSheet?.typedMiss == nil)
        #expect(model.answerSheet?.seeMore == "See the word")
        #expect(model.answerSheet?.tips == [])
    }

    /// A Form X word's chart is Form X's, and the peek's head names it so.
    @Test func aChartOutsideFormINamesItsForm() throws {
        let question = try QuizModelQuestions.yastakhriju()
        let model = try modelAsking([question])
        model.enterText("يَسْتَخْرِجُ")
        model.check()
        let chart = try #require(model.answerSheet?.fullTable)
        #expect(chart == QuizModel.FullTableChart(wordSpec: question.wordSpec, shape: .mudariMalumRaf,
                                                  outlinedSlots: [.p3ms], otherMoods: []))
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
        #expect(sheet.seeMore == "See why")
        #expect(sheet.typedMiss == nil)
        #expect(sheet.fullTable?.outlinedSlots == [.p3fs])
        #expect(sheet.fullTable?.shape == ChartShape(tense: .mudari, voice: .majhul, mood: .nasb))
        #expect(sheet.fullTable?.label == "Form I · muḍāriʿ · majhūl · manṣūb")
    }

    /// A derived noun sits in no chart, so its sheet has no Full table.
    @Test func aDerivedNounHasNoChart() throws {
        let model = try modelAsking([try QuizModelQuestions.whichNoun()])
        model.tapOption(.derivedNounType(.ismMaful))
        let sheet = try #require(model.answerSheet)
        #expect(sheet.isCorrect)
        #expect(sheet.seeMore == "See the word")
        #expect(sheet.fullTable == nil)
        #expect(sheet.facts == AnswerSheetFacts(
            word: "مُسْتَخْرَج",
            pronounParts: [], source: .sample(verb: "اِسْتَخْرَجَ يَسْتَخْرِجُ", note: "Form X"),
            grid: [AnswerSheetFact(label: nil, arabic: "اسْم مَفْعُول", english: "receiver noun")], notes: []))
    }
}
