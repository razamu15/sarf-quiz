// How long the stats queries take on a long history: 20,000 verdict rows in a store on disk. Runs only when asked for.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Runs with `TEST_RUNNER_AWZAN_TIME_STATS=1` in the environment of
/// `ios/tools/agent-app-test.sh`, and prints each time as an `AWZAN_TIMING` line.
@MainActor
@Suite("Stats timing", .enabled(if: ProcessInfo.processInfo.environment["AWZAN_TIME_STATS"] != nil))
struct BreakdownTimingTests {
    /// 4,000 parse cards of five rows over 100 days, on four words, in a store on disk,
    /// then each query timed in a context of its own, cold, and once more warm.
    @Test func timeTheQueriesOnTwentyThousandRows() throws {
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "StatsTiming-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let container = try ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                           configurations: ModelConfiguration(url: folder.appending(path: "history.store")))

        let words = [try HistoryContainer.presentActiveShe(), try SampleWords.said(), try SampleWords.walked(),
                     try SampleWords.wrote(.ii)]
        let axes = ParseAxisRule.all.map(\.axis)
        let answerBytes = try JSONEncoder().encode(try SampleAnswers.parseAnswer(wrong: [.doer], at: HistoryContainer.answeredAt))
        let writing = ModelContext(container)
        let start = HistoryContainer.answeredAt - 100 * 86_400
        for sessionIndex in 0..<400 {
            let session = SavedSession(sessionKind: .custom, plan: try JSONEncoder().encode(HistoryContainer.practicePlan()),
                                       startedAt: start + Double(sessionIndex) * 21_600)
            writing.insert(session)
            for cardIndex in 0..<10 {
                let answeredAt = session.startedAt + Double(cardIndex) * 30
                let savedAnswer = SavedAnswer(answer: answerBytes, answeredAt: answeredAt)
                writing.insert(savedAnswer)
                session.savedAnswers.append(savedAnswer)
                for (axisIndex, axis) in axes.enumerated() {
                    let verdict = SavedVerdict(wordSpec: words[(sessionIndex + cardIndex) % words.count], quizType: .identify,
                                               judgementCategory: JudgementCategory(axis),
                                               isCorrect: (sessionIndex + cardIndex + axisIndex) % 3 != 0,
                                               answeredAt: answeredAt)
                    writing.insert(verdict)
                    savedAnswer.savedVerdicts.append(verdict)
                }
            }
        }
        try writing.save()
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<SavedVerdict>()) == 20_000)

        let calendar = try LocalClock.calendar(LocalClock.utc)
        let now = HistoryContainer.answeredAt
        let queries: [(String, (StatsService) throws -> Void)] = [
            ("accuracy(by: .form, in: .identify)", { _ = try $0.accuracy(by: .form, in: .identify) }),
            ("accuracy(by: .verbType, in: .identify)", { _ = try $0.accuracy(by: .verbType, in: .identify) }),
            ("accuracyByQuizType()", { _ = try $0.accuracyByQuizType() }),
            ("weakSpots(upTo: 5, minimumAnswers: 10)", {
                _ = try $0.weakSpots(upTo: 5, minimumAnswers: 10, answeredSince: nil)
            }),
            ("accuracyPerDay(lastDays: 30)", { _ = try $0.accuracyPerDay(lastDays: 30, asOf: now) }),
            ("bestDayStreak()", { _ = try $0.bestDayStreak() }),
            ("confusionPairs(upTo: 10), 4,000 answers decoded", { _ = try $0.confusionPairs(upTo: 10) }),
        ]
        for (name, query) in queries {
            let stats = StatsService(context: ModelContext(container), calendar: calendar)
            let cold = try ContinuousClock().measure { try query(stats) }
            let warm = try ContinuousClock().measure { try query(stats) }
            print("AWZAN_TIMING \(name): cold \(milliseconds(cold)) ms, warm \(milliseconds(warm)) ms")
        }

        // The fetch alone, to see what the queries' time is spent on.
        var twoColumns = FetchDescriptor<SavedVerdict>()
        twoColumns.propertiesToFetch = [\.form, \.isCorrect]
        let fetches: [(String, (ModelContext) throws -> Void)] = [
            ("fetchCount, no rows made", { _ = try $0.fetchCount(FetchDescriptor<SavedVerdict>()) }),
            ("fetch every row, every column", { _ = try $0.fetch(FetchDescriptor<SavedVerdict>()) }),
            ("fetch every row, form and isCorrect only", { _ = try $0.fetch(twoColumns) }),
            ("fetch every row, form and isCorrect read", {
                _ = try $0.fetch(twoColumns).reduce(0) { $0 + ($1.isCorrect ? 1 : 0) + $1.form.count }
            }),
        ]
        for (name, fetch) in fetches {
            let context = ModelContext(container)
            print("AWZAN_TIMING \(name): \(milliseconds(try ContinuousClock().measure { try fetch(context) })) ms")
        }
    }

    /// A duration in whole milliseconds.
    ///
    /// Used by: timeTheQueriesOnTwentyThousandRows.
    private func milliseconds(_ duration: Duration) -> Int {
        Int(duration.components.seconds * 1_000 + duration.components.attoseconds / 1_000_000_000_000_000)
    }
}
