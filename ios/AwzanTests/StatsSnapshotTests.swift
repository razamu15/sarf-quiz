// One read of history for the stats segment counts exactly what the stats queries count, over seeded histories of real sessions.

#if DEBUG
import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Stats snapshot")
struct StatsSnapshotTests {
    /// 2026-11-30 14:00:00 UTC, the moment the seeder writes back from.
    private let now = Date(timeIntervalSince1970: 1_796_047_200)

    /// A store in memory with a batch of seeded sessions, played and saved through
    /// the history service. Keep it in a local while it is read.
    ///
    /// Used by: theSnapshotCountsWhatTheQueriesCount.
    private func seededHistory(seed: UInt64, calendar: Calendar) async throws -> ModelContainer {
        let container = try HistoryContainer.inMemory()
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
        let seeder = DebugHistorySeeder(lexicon: lexicon, conjugation: conjugation,
                                        history: HistoryService(context: container.mainContext),
                                        playableTypes: { playable }, calendar: calendar)
        _ = try await seeder.seed(seed: seed, now: now, progress: { _, _ in })
        return container
    }

    /// Every count the stats segment makes from the snapshot is the one the query
    /// of the same name makes from the store, for each quiz type, dimension, span
    /// of days and weeks, floor and date.
    @Test(arguments: [7, 23] as [UInt64])
    func theSnapshotCountsWhatTheQueriesCount(seed: UInt64) async throws {
        let calendar = try LocalClock.calendar(LocalClock.utc)
        let container = try await seededHistory(seed: seed, calendar: calendar)
        let stats = StatsService(context: container.mainContext, calendar: calendar)
        let snapshot = try await StatsSnapshot.read(from: container, calendar: calendar, readAt: now)
        let rows = snapshot.verdictRows
        #expect(rows.count > 300, "the seeded history is too short to compare")

        #expect(snapshot.questionCount == (try stats.storedQuestionCount()))
        #expect(snapshot.questionCount < rows.count)
        #expect(try stats.sessionCount() == snapshot.sessionStarts.count)
        #expect(try stats.overallAccuracy() == StatsService.overallAccuracy(of: rows))

        let days = StatsService.answeredDayStarts(of: rows.map(\.answeredAt), calendar: calendar)
        #expect(try stats.dayStreak(asOf: now) == StatsService.dayStreak(answeredDayStarts: days, asOf: now,
                                                                          calendar: calendar))
        #expect(try stats.bestDayStreak() == StatsService.bestDayStreak(answeredDayStarts: days, calendar: calendar))
        for dayCount in [1, 7, 30] {
            #expect(try stats.accuracyPerDay(lastDays: dayCount, asOf: now)
                    == StatsService.accuracyPerDay(of: rows, lastDays: dayCount, asOf: now, calendar: calendar))
        }
        for weekCount in [1, 8] {
            #expect(try stats.sessionsPerWeek(lastWeeks: weekCount, asOf: now)
                    == StatsService.sessionsPerWeek(startedAt: snapshot.sessionStarts, lastWeeks: weekCount,
                                                    asOf: now, calendar: calendar))
        }

        #expect(try stats.accuracyByQuizType() == StatsService.accuracyByQuizType(of: rows))
        for quizType in QuizType.allCases {
            for dimension in BreakdownDimension.allCases {
                #expect(try stats.accuracy(by: dimension, in: quizType)
                        == StatsService.accuracy(by: dimension, in: quizType, of: rows), "\(dimension) in \(quizType)")
            }
        }

        let fortnightAgo = now - 14 * 86_400
        for (count, minimumAnswers, since) in [(3, 10, nil), (5, 1, nil), (3, 2, fortnightAgo)] as [(Int, Int, Date?)] {
            #expect(try stats.weakSpots(upTo: count, minimumAnswers: minimumAnswers, answeredSince: since)
                    == StatsService.weakSpots(of: rows, upTo: count, minimumAnswers: minimumAnswers, answeredSince: since))
        }

        // Under the limit every answer with a mistake is read, so the list is the whole query's.
        #expect(snapshot.mistakeQuestionsRead < StatsSnapshot.mistakeQuestionLimit)
        #expect(!snapshot.latestMistakes.pairCounts.isEmpty)
        #expect(try stats.confusionPairs(upTo: snapshot.latestMistakes.pairCounts.count) == snapshot.latestMistakes)

        // The segment's figures are those same counts.
        let figures = StatsModel.Figures(snapshot: snapshot, weakSpotsCountFrom: nil, lexicon: try LexiconService.load())
        #expect(try stats.weakSpots(upTo: StatsModel.weakSpotCount, minimumAnswers: StatsModel.weakSpotMinimumAnswers,
                                    answeredSince: nil) == figures.weakSpots)
        #expect(try stats.dayStreak(asOf: now) == figures.dayStreak)
        #expect(try stats.accuracyPerDay(lastDays: StatsModel.trendDayCount, asOf: now) == figures.accuracyPerDay)
        for quizType in QuizType.allCases {
            for dimension in BreakdownDimension.allCases where dimension != .root {
                #expect(try stats.accuracy(by: dimension, in: quizType)
                        == figures.breakdown(in: quizType).accuracy(by: dimension))
            }
        }
    }

    /// The mistakes are read from the latest answers with one, newest first: at the
    /// limit, an older mistake is left out.
    @Test func onlyTheLatestAnswersWithAMistakeAreRead() async throws {
        let history = try RecordedHistory()
        let start = HistoryContainer.answeredAt
        let limit = StatsSnapshot.mistakeQuestionLimit
        // The oldest answer misses the tense; every later one the doer.
        let answers = try [SampleAnswers.parseAnswer(wrong: [.tense], at: start)]
            + (1...limit).map { try SampleAnswers.parseAnswer(wrong: [.doer], at: start + Double($0)) }
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: start, answers: answers,
                         endedAt: start + Double(limit + 1))
        let snapshot = try await StatsSnapshot.read(from: history.container, calendar: try LocalClock.calendar(LocalClock.utc),
                                                    readAt: start + Double(limit + 2))
        #expect(snapshot.mistakeQuestionsRead == limit)
        #expect(snapshot.latestMistakes.pairCounts.map(\.count) == [limit])
        #expect(snapshot.verdictRows.count == 5 * (limit + 1))
    }
}
#endif
