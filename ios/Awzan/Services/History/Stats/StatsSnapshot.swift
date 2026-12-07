// One read of saved history for the stats segment: every verdict row as plain values, how many questions there are, the sessions' starts and the latest mistakes, read once off the main actor.

import Foundation
import SwiftData

/// One read of saved history, as plain values: every verdict row, how many
/// questions were answered, when each session with an answer started, and the
/// mistakes in the latest questions with one. The stats segment works out every
/// number it shows from it, so a reset of the weak spots reads nothing again.
///
///     verdictRows       20,000 rows, a parse card up to seven
///     questionCount     6,200, a parse card one
///     sessionStarts     400, one per session with an answer
///     latestMistakes    doer picked {2ms} wanted {3fs} 14 · …, over the latest 500 questions with a mistake
///
/// Used by: the stats segment's model (reads one each time the segment appears),
/// StatsSnapshotTests, StatsSnapshotTimingTests.
struct StatsSnapshot: Sendable {
    let verdictRows: [VerdictRow]
    /// How many questions were answered: one per saved answer, whatever its rows.
    let questionCount: Int
    /// When each saved session with at least one answer started, in no order.
    let sessionStarts: [Date]
    /// Every mistake in the latest questions with one, most often first.
    let latestMistakes: ConfusionPairs
    /// How many questions with a mistake `latestMistakes` was read from: at most
    /// `mistakeQuestionLimit`.
    let mistakeQuestionsRead: Int
    /// The calendar the days are counted in.
    let calendar: Calendar
    // FUTURE FIX, an unread date: nothing reads `readAt` since the stats segment lost
    // its streak and trend. Drop it with StatsModel's readHistory parameter.
    /// The moment it was read.
    let readAt: Date

    // CHOICE: the mistakes are read from the latest 500 questions with one, not from
    // every question: each must be decoded, which costs about 0.15 ms a question, so a
    // long history would make the read grow without end. 500 questions with a mistake
    // is weeks of drilling, and the most common mistakes are the ones made lately.
    /// The most questions with a mistake one read opens.
    ///
    /// Used by: read(from:calendar:readAt:); the stats segment's line saying the
    /// mistakes are counted over the latest answers only.
    static let mistakeQuestionLimit = 500

    // CHOICE: the mistakes are read in a context of their own, beside the rows, so
    // decoding the answers runs while the rows are fetched.
    /// Reads saved history through contexts of its own, off the main actor.
    ///
    /// Used by: AppModel.makeStatsModel (each load of the stats segment), the stats tests.
    @concurrent
    static func read(from container: ModelContainer, calendar: Calendar, readAt: Date) async throws -> StatsSnapshot {
        async let mistakes = latestMistakes(in: container)
        let context = ModelContext(container)
        let verdictRows = try context.fetch(FetchDescriptor<SavedVerdict>()).map(VerdictRow.init)
        let questionCount = try context.fetchCount(FetchDescriptor<SavedAnswer>())
        let sessions = try context.fetch(FetchDescriptor<SavedSession>(
            predicate: #Predicate { !$0.savedAnswers.isEmpty }))
        let (latestMistakes, mistakeQuestionsRead) = try await mistakes
        return StatsSnapshot(verdictRows: verdictRows, questionCount: questionCount,
                             sessionStarts: sessions.map(\.startedAt),
                             latestMistakes: latestMistakes, mistakeQuestionsRead: mistakeQuestionsRead,
                             calendar: calendar, readAt: readAt)
    }

    /// The mistakes in the latest questions with one, and how many questions they were read from.
    ///
    /// Used by: read(from:calendar:readAt:).
    @concurrent
    private static func latestMistakes(in container: ModelContainer) async throws -> (ConfusionPairs, Int) {
        var latestQuestions = StatsService.questionsWithAMistake()
        latestQuestions.sortBy = [SortDescriptor(\.answeredAt, order: .reverse)]
        latestQuestions.fetchLimit = mistakeQuestionLimit
        let questionsWithAMistake = try ModelContext(container).fetch(latestQuestions)
        return (StatsService.confusionPairs(in: questionsWithAMistake.map { $0.read() }), questionsWithAMistake.count)
    }
}
