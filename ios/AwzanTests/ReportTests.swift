import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Reporting a problem")
struct ReportTests {
    private let destination = ReportDestination(
        formResponseURL: URL(string: "https://docs.google.com/forms/d/e/test/formResponse")!,
        categoryEntry: "entry.1", detailsEntry: "entry.2", noteEntry: "entry.3", versionEntry: "entry.4")
    private let version = MoreModel.AppVersion(marketingVersion: "0.1", buildNumber: "7")

    /// Records what it was asked to send, and fails when told to.
    private final class FakeSender: ReportSending, @unchecked Sendable {
        var sent: [ProblemReport] = []
        let fails: Bool
        init(fails: Bool = false) { self.fails = fails }
        func send(_ report: ProblemReport, to destination: ReportDestination) async throws {
            if fails { throw URLError(.notConnectedToInternet) }
            sent.append(report)
        }
    }

    @Test func aReportFromMoreSendsItsFourFields() {
        let report = ProblemReport(subject: .app, category: .typo, note: "Licences says Newsreadr", appVersion: version)
        #expect(destination.fields(for: report) == [
            URLQueryItem(name: "entry.1", value: "typo"),
            URLQueryItem(name: "entry.2", value: "From More"),
            URLQueryItem(name: "entry.3", value: "Licences says Newsreadr"),
            URLQueryItem(name: "entry.4", value: "0.1 (7)"),
        ])
    }

    /// Before Check a question sends its card and quiz, and says it is not answered yet.
    @Test func aQuestionBeforeCheckSendsNoAnswer() {
        let question = ReportedQuestion(quizName: "Break down the word", card: .word("تَنْصُرُ"), answer: nil)
        #expect(ReportWording.details(of: .question(question)) == ["Word تَنْصُرُ", "Break down the word", "Not answered yet"])
    }

    /// A checked parse card sends the verdict and every row; a wrong row says what is right.
    @Test func aCheckedParseCardSendsEveryRow() {
        let question = ReportedQuestion(quizName: "Break down the word", card: .word("تَنْصُرُ"), answer: .parse(
            isCorrect: false, rows: [
                ReportedParseRow(name: "Form", isCorrect: true, picked: ["Form I"], right: ["Form I"]),
                ReportedParseRow(name: "Pronoun", isCorrect: false, picked: ["she"], right: ["she", "you (m)"]),
            ]))
        #expect(ReportWording.details(of: .question(question)) == [
            "Word تَنْصُرُ", "Break down the word", "Marked wrong",
            "Form — you said Form I.", "Pronoun — you said she; it is she and you (m).",
        ])
    }

    /// A choice and a typed answer each send one sentence; a right one names only what was given.
    @Test func aChoiceAndATypedAnswerSendOneSentence() {
        let choice = ReportedQuestion(quizName: "Match the meaning", card: .described("“they two did not teach” · root ع ل م"),
                                      answer: .choice(isCorrect: false, picked: ["لَنْ يُعَلِّمَا"], right: ["لَمْ يُعَلِّمَا"]))
        #expect(ReportWording.details(of: .question(choice)) == [
            "Card “they two did not teach” · root ع ل م", "Match the meaning", "Marked wrong",
            "You said لَنْ يُعَلِّمَا — it is لَمْ يُعَلِّمَا.",
        ])
        let typed = ReportedQuestion(quizName: "Write the word", card: .described("ن ص ر “to help” · I"),
                                     answer: .typed(isCorrect: true, text: "يَنْصُرُ", accepted: "يَنْصُرُ"))
        #expect(ReportWording.details(of: .question(typed)).suffix(2) == ["Marked right", "You wrote يَنْصُرُ."])
    }

    /// Every kind of question is reported from the run: no answer before Check, the run's after, and a card
    /// that describes its word never names the word before Check.
    @Test(arguments: QuestionCategory.allCases)
    func theQuizModelReportsTheQuestionOnScreen(_ category: QuestionCategory) throws {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelRuns.question(category)]), doerRowName: .pronoun)
        let before = model.reportedQuestion
        #expect(before.answer == nil)
        #expect(before.quizName == category.quizType.term.english)
        if case .described(let card) = before.card {
            #expect(!card.contains(model.run.currentQuestion.writtenWord), "\(card)")
        }
        try QuizModelAnswers.wrong(model)
        let after = model.reportedQuestion
        #expect(after.card == before.card)
        let isCorrect: Bool = switch try #require(after.answer) {
        case .choice(let isCorrect, _, _), .typed(let isCorrect, _, _), .parse(let isCorrect, _): isCorrect
        }
        #expect(isCorrect == false)
    }
    @Test func aChartSendsItsVerbAndLine() {
        let chart = ReportedChart(rootLetters: "نصر", citation: "نَصَرَ يَنْصُرُ", chartTitle: "Form I · māḍī · maʿrūf")
        #expect(ReportWording.details(of: .chart(chart)) == ["Verb نَصَرَ يَنْصُرُ · root نصر", "Chart Form I · māḍī · maʿrūf"])
        let noCitation = ReportedChart(rootLetters: "ضرب", citation: nil, chartTitle: "Form VIII · māḍī · maʿrūf")
        #expect(ReportWording.details(of: .chart(noCitation)).first == "root ضرب")
    }

    @Test func everyCategoryHasItsOwnSentName() {
        let names = ReportCategory.allCases.map(ReportWording.sentName(of:))
        #expect(Set(names).count == ReportCategory.allCases.count)
    }

    @Test func sendWaitsForACategoryThenSendsOnce() async {
        let sender = FakeSender()
        let model = ReportModel(subject: .app, appVersion: version, destination: destination, sender: sender)
        #expect(!model.canSend)
        await model.send()
        #expect(sender.sent.isEmpty)

        model.category = .other
        model.note = "  hello \n"
        await model.send()
        #expect(model.sending == .sent)
        #expect(sender.sent == [ProblemReport(subject: .app, category: .other, note: "hello", appVersion: version)])
        #expect(!model.canSend)
    }

    @Test func aFailedSendCanBeTriedAgain() async {
        let model = ReportModel(subject: .app, appVersion: version, destination: destination, sender: FakeSender(fails: true))
        model.category = .typo
        await model.send()
        #expect(model.sending == .failed)
        #expect(model.canSend)
    }

    @Test func withNoFormSetUpNothingCanBeSent() {
        let model = ReportModel(subject: .app, appVersion: version, destination: nil, sender: FakeSender())
        model.category = .typo
        #expect(!model.canEverSend)
        #expect(!model.canSend)
    }
}
