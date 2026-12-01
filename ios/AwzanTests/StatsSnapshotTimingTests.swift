// How long the stats segment takes to load on a long history: 20,000 verdict rows in a store on disk, read once off the main thread. Runs only when asked for.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// The longest the main actor went without running a tick, while a load ran.
///
/// Used by: StatsSnapshotTimingTests.
@MainActor
private final class MainActorTicks {
    var isTicking = true
    var longestGap: Duration = .zero
}

/// Runs with `TEST_RUNNER_AWZAN_TIME_STATS=1` in the environment of
/// `ios/tools/agent-app-test.sh`, and prints each time as an `AWZAN_TIMING` line.
@MainActor
@Suite("Stats segment timing", .enabled(if: ProcessInfo.processInfo.environment["AWZAN_TIME_STATS"] != nil))
struct StatsSnapshotTimingTests {
    /// 4,000 parse cards of five rows over 100 days, on four words, in a store on
    /// disk, each card's doer wrong in its saved answer.
    private func longHistory(in folder: URL) throws -> ModelContainer {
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
        return container
    }

    /// The read, the figures, and a whole load of the segment's model, each timed;
    /// and the longest the main actor was held while the load ran.
    @Test func timeASegmentLoadOnTwentyThousandRows() async throws {
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "StatsSegmentTiming-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let written = try longHistory(in: folder)
        #expect(try ModelContext(written).fetchCount(FetchDescriptor<SavedVerdict>()) == 20_000)

        let calendar = try LocalClock.calendar(LocalClock.utc)
        let now = HistoryContainer.answeredAt
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()

        // A container of its own, so the first read is cold.
        let container = try ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                           configurations: ModelConfiguration(url: folder.appending(path: "history.store")))
        var started = ContinuousClock.now
        let snapshot = try await StatsSnapshot.read(from: container, calendar: calendar, readAt: now)
        print("AWZAN_TIMING StatsSnapshot.read, cold: \(milliseconds(ContinuousClock.now - started)) ms "
              + "(\(snapshot.verdictRows.count) rows, \(snapshot.mistakeQuestionsRead) answers decoded)")
        started = ContinuousClock.now
        _ = try await StatsSnapshot.read(from: container, calendar: calendar, readAt: now)
        print("AWZAN_TIMING StatsSnapshot.read, warm: \(milliseconds(ContinuousClock.now - started)) ms")

        started = ContinuousClock.now
        let figures = StatsModel.Figures(snapshot: snapshot, weakSpotsCountFrom: nil, lexicon: lexicon)
        print("AWZAN_TIMING Figures from the snapshot: \(milliseconds(ContinuousClock.now - started)) ms")

        let rows = snapshot.verdictRows
        let parts: [(String, () -> Void)] = [
            ("answeredDayStarts", { _ = StatsService.answeredDayStarts(of: rows.map(\.answeredAt), calendar: calendar) }),
            ("accuracyPerDay(30)", { _ = StatsService.accuracyPerDay(of: rows, lastDays: 30, asOf: now, calendar: calendar) }),
            ("weakSpots", { _ = StatsService.weakSpots(of: rows, upTo: 3, minimumAnswers: 10, answeredSince: nil) }),
            ("accuracyByQuizType", { _ = StatsService.accuracyByQuizType(of: rows) }),
            ("accuracy(by: .form)", { _ = StatsService.accuracy(by: .form, in: .identify, of: rows) }),
            ("Breakdown, identify", { _ = StatsModel.Breakdown(quizType: .identify, rows: rows, lexicon: lexicon) }),
        ]
        for (name, part) in parts {
            started = ContinuousClock.now
            part()
            print("AWZAN_TIMING   part \(name): \(milliseconds(ContinuousClock.now - started)) ms")
        }

        started = ContinuousClock.now
        for quizType in QuizType.allCases {
            _ = (figures.overviewTiles, figures.trendPanel, figures.weekPanel, figures.weakSpotBars,
                 figures.barGroups(in: quizType), figures.mistakeLines)
        }
        print("AWZAN_TIMING every section's words, in each of the four scopes, on the main actor: "
              + "\(milliseconds(ContinuousClock.now - started)) ms")

        let model = StatsModel(
            readHistory: { readAt in try await StatsSnapshot.read(from: container, calendar: calendar, readAt: readAt) },
            weakSpotsReset: WeakSpotsReset(store: WeakSpotsResetStoreInMemory()), lexicon: lexicon,
            conjugation: conjugation, playableTypes: { [.salim] }, openWeakSpotDrill: { _, _ in .opened },
            quizIsShowing: { false }, now: { now })
        let ticks = MainActorTicks()
        let ticker = Task { @MainActor in
            var last = ContinuousClock.now
            while ticks.isTicking {
                try? await Task.sleep(for: .milliseconds(1))
                let tick = ContinuousClock.now
                ticks.longestGap = max(ticks.longestGap, tick - last)
                last = tick
            }
        }
        started = ContinuousClock.now
        await model.reload()
        let load = ContinuousClock.now - started
        ticks.isTicking = false
        await ticker.value
        guard case .read = model.load else {
            Issue.record("the load read no figures: \(model.load)")
            return
        }
        print("AWZAN_TIMING StatsModel.reload(), the whole segment: \(milliseconds(load)) ms")
        print("AWZAN_TIMING longest the main actor was held during it, a 1 ms tick included: "
              + "\(milliseconds(ticks.longestGap)) ms")
        #expect(ticks.longestGap < .milliseconds(50))
    }

    /// A duration in whole milliseconds.
    private func milliseconds(_ duration: Duration) -> Int {
        Int(duration.components.seconds * 1_000 + duration.components.attoseconds / 1_000_000_000_000_000)
    }
}
