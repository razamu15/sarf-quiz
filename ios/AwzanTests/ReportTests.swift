import Foundation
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

    @Test func aQuestionSendsWhatTheStudentSaw() {
        let question = ReportedQuestion(word: "تُسَمِّجِينَ", quizName: "Break down the word", rowName: "Pronoun",
                                        picked: ["they two (m) هُمَا"], appSaid: ["you (f) أَنْتِ"])
        #expect(ReportWording.details(of: .question(question)) == [
            "Word تُسَمِّجِينَ", "Break down the word · Pronoun",
            "You picked: they two (m) هُمَا", "The app said: you (f) أَنْتِ",
        ])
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
