// How long a long endless session takes to open: 300 parse cards in a store on disk. Runs only when asked for.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Runs with `TEST_RUNNER_AWZAN_TIME_HISTORY=1` in the environment of
/// `ios/tools/agent-app-test.sh`, and prints each time as an `AWZAN_TIMING` line.
@MainActor
@Suite("History timing", .enabled(if: ProcessInfo.processInfo.environment["AWZAN_TIME_HISTORY"] != nil))
struct HistoryTimingTests {
    /// One endless session of 300 parse cards, written by the real writer to a store
    /// on disk, then each read timed in a context of its own, cold.
    @Test func timeOpeningAThreeHundredAnswerSession() throws {
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "HistoryTiming-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let container = try ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                           configurations: ModelConfiguration(url: folder.appending(path: "history.store")))
        let writer = HistoryService(context: ModelContext(container))
        let at = HistoryContainer.answeredAt
        let session = try writer.openSession(.endless, plan: HistoryContainer.practicePlan(), startedAt: at)
        for index in 0..<300 {
            let wrong: Set<ParseAxis> = index % 4 == 0 ? [.doer] : []
            try writer.record(try SampleAnswers.parseAnswer(wrong: wrong, at: at + Double(index) * 20), in: session)
        }
        try writer.closeSession(session, endedAt: at + 6_000)
        let sessionID = session.persistentModelID
        // Thirty more sessions of ten cards, older, for a page of the list.
        for sessionIndex in 1...30 {
            let startedAt = at - Double(sessionIndex) * 3_600
            let older = try writer.openSession(.custom, plan: HistoryContainer.practicePlan(), startedAt: startedAt)
            for index in 0..<10 {
                let wrong: Set<ParseAxis> = index % 3 == 0 ? [.tense] : []
                try writer.record(try SampleAnswers.parseAnswer(wrong: wrong, at: startedAt + Double(index) * 20), in: older)
            }
            try writer.closeSession(older, endedAt: startedAt + 300)
        }
        let utc = try LocalClock.calendar(LocalClock.utc)
        let fullTables = try HistoryRig.fullTables()

        let reads: [(String, (HistoryBrowser) throws -> Void)] = [
            ("sessionDetail, all 300 answers decoded", {
                _ = try $0.sessionDetail(sessionID, playableTypes: VerbType.allCases)
            }),
            ("sessionSummaries, a page of 30 (one of 300 cards, 29 of 10)", {
                _ = try $0.sessionSummaries(offset: 0, limit: 30)
            }),
            ("the same page scored by walking each session's rows, for comparison", { _ in
                var page = FetchDescriptor<SavedSession>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
                page.fetchLimit = 30
                for saved in try ModelContext(container).fetch(page) {
                    _ = saved.savedAnswers.count(where: { $0.savedVerdicts.allSatisfy(\.isCorrect) })
                }
            }),
            ("sessionOutline, no answer decoded", { _ = try $0.sessionOutline(sessionID, playableTypes: VerbType.allCases) }),
            ("sessionAnswers, first 30", { _ = try $0.sessionAnswers(sessionID, offset: 0, limit: 30) }),
            ("session screen's open(): outline, first 30 rows", { browser in
                let rig = HistoryRig(browser: browser, calendar: utc, now: at, playableTypes: VerbType.allCases,
                                     fullTables: fullTables)
                let model = rig.sessionModel(sessionID)
                model.open()
                #expect(model.questions.count == 30)
            }),
            ("every page of rows, 300", { browser in
                let rig = HistoryRig(browser: browser, calendar: utc, now: at, playableTypes: VerbType.allCases,
                                     fullTables: fullTables)
                let model = rig.sessionModel(sessionID)
                model.open()
                while model.laterQuestions == .mayFollow { model.readLaterQuestions() }
                #expect(model.questions.count == 300)
            }),
        ]
        for (name, read) in reads {
            let browser = HistoryBrowser(context: ModelContext(container))
            let cold = try ContinuousClock().measure { try read(browser) }
            let warm = try ContinuousClock().measure { try read(browser) }
            print("AWZAN_TIMING \(name): cold \(milliseconds(cold)) ms, warm \(milliseconds(warm)) ms")
        }
    }

    private func milliseconds(_ duration: Duration) -> String {
        String(format: "%.1f", Double(duration.components.attoseconds) / 1e15 + Double(duration.components.seconds) * 1000)
    }
}
