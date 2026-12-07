// Every figure Home, Results, More and the stats segment read from saved history, counted from the saved rows each time it is asked.

import Foundation
import SarfQuiz
import SwiftData

// ACCEPTED TRADE-OFF, two units: a count shown to the student counts questions, so a
// parse card is one question; an accuracy or a grouping counts verdict rows, so the
// same card is up to seven answers there. A session's score counts questions too;
// that is HistoryBrowser's, in SessionSummary.score.
/// Every figure Home, Results, More and the stats segment read from history,
/// counted from the saved rows each time it is asked. Nothing is kept ahead, so
/// deleting history changes every number at once.
///
///     dayStreak             3         answers on 2, 3 and 4 Nov, read on 4 Nov
///     storedQuestionCount   44        a parse card is one
///     lastDrillPreset       .mutall
///
/// Its queries are split by concern: the counts here; the day streak, the weak
/// spots and the confusion pairs in files of their own.
/// A query that walks rows fetches them, copies them into `VerdictRow`s and hands
/// them to a static function of the same name, which the stats segment calls over
/// a `StatsSnapshot` read once, off the main actor.
///
/// A day is a local day of `calendar`, worked out when a number is read: 23:30 on
/// 3 Nov in New York counts for 3 Nov there, and for 4 Nov once read in London.
///
/// Used by: AppModel (makes the one, beside the history service, and hands its
/// count to More's history model), HomeHistoryReads (Home's two reads, which
/// HomeModel makes), ResultsModel (the streak line), the stats tests,
/// AppModelOpenQuizTests; the stats segment (its calendar, and the static
/// functions over a snapshot).
@MainActor struct StatsService {
    // CHOICE: internal, not private, so the queries in StatsService's other files can read them.
    let context: ModelContext
    let calendar: Calendar

    // CHOICE: the calendar is given, never read here: the app passes
    // `Calendar.autoupdatingCurrent`, and the tests a fixed time zone.
    init(context: ModelContext, calendar: Calendar) {
        self.context = context
        self.calendar = calendar
    }

    // ACCEPTED TRADE-OFF: one figure over every quiz type, so recognising a word and
    // writing one are mixed.
    /// Right rows out of all rows, counted in the store. Nil with none, never 0.
    ///
    /// Used by: the stats tests, as the query the stats segment's accuracy, read
    /// from a snapshot, must agree with (StatsSnapshotTests), and to count saved rows.
    func overallAccuracy() throws -> Accuracy? {
        let answered = try context.fetchCount(FetchDescriptor<SavedVerdict>())
        guard answered > 0 else { return nil }
        let correct = try context.fetchCount(FetchDescriptor<SavedVerdict>(predicate: #Predicate { $0.isCorrect }))
        return Accuracy(correct: correct, answered: answered)
    }

    /// Right rows out of rows already read. Nil with none, never 0.
    ///
    /// Used by: the stats segment's overview, over a snapshot's rows.
    nonisolated static func overallAccuracy(of rows: [VerdictRow]) -> Accuracy? {
        guard !rows.isEmpty else { return nil }
        return Accuracy(correct: rows.count { $0.isCorrect }, answered: rows.count)
    }

    /// The drill of the latest session, by `startedAt`, that a Home drill started.
    /// Nil before the first: Home's switch starts on Sound verbs. A kind this
    /// version can't read is not a drill.
    ///
    /// Used by: Home, for the drill its Quick practice switch starts on.
    func lastDrillPreset() throws -> DrillPreset? {
        let drillIDs = DrillPreset.allCases.map(\.rawValue)
        var latest = FetchDescriptor<SavedSession>(
            predicate: #Predicate { drillIDs.contains($0.sessionKind) },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        latest.fetchLimit = 1
        guard let session = try context.fetch(latest).first else { return nil }
        // CHOICE: read back through `SessionKind`, the one reader of a stored kind; an id
        // fetched as a drill's that isn't one stops the app.
        guard case .preset(let drill) = SessionKind(rawValue: session.sessionKind) else {
            preconditionFailure("\(session.sessionKind) was fetched as a drill's id")
        }
        return drill
    }

    /// How many questions are stored: one per saved answer, so a parse card is one.
    /// 0 when none: More says "Nothing stored yet".
    ///
    /// Used by: More's Delete my history, its subtitle and its confirmation; Home,
    /// for whether its weak spots row shows; the stats tests, beside the stats
    /// segment's question total.
    func storedQuestionCount() throws -> Int {
        try context.fetchCount(FetchDescriptor<SavedAnswer>())
    }

    // CHOICE: a session with no answers is left out, though the writer never saves one.
    /// How many sessions are saved, each with at least one answer: "41 quizzes".
    /// 0 when none.
    ///
    /// Used by: the stats tests, beside the stats segment's quizzes; the history browser, to
    /// know when its pages end.
    func sessionCount() throws -> Int {
        try context.fetchCount(FetchDescriptor<SavedSession>(predicate: #Predicate { !$0.savedAnswers.isEmpty }))
    }
}
