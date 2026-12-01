// Every number Home, Results, More and the stats segment show from saved history, counted from the saved rows each time it is asked.

import Foundation
import SarfQuiz
import SwiftData

// ACCEPTED TRADE-OFF, two units: a count shown to the student counts questions, so a
// parse card is one question; an accuracy or a grouping counts verdict rows, so the
// same card is up to seven answers there. A session's score counts questions too;
// that is HistoryBrowser's, in SessionSummary.score.
/// Every number Home, Results, More and the stats segment show from history,
/// counted from the saved rows each time it is asked. Nothing is kept ahead, so
/// deleting history changes every number at once.
///
///     dayStreak          3           answers on 2, 3 and 4 Nov, read on 4 Nov
///     questionsThisWeek  44          a parse card is one
///     overallAccuracy    61 of 86    rows: the same parse card is five
///     weakestCategory   mood, 23 of 40
///
/// Its queries are split by concern: the counts here; the days and streaks, the
/// trend, the breakdowns, the weak spots and the confusion pairs in files of their own.
/// A query that walks rows fetches them, copies them into `VerdictRow`s and hands
/// them to a static function of the same name, which the stats segment calls over
/// a `StatsSnapshot` read once, off the main actor.
///
/// A day is a local day of `calendar`, worked out when a number is read: 23:30 on
/// 3 Nov in New York counts for 3 Nov there, and for 4 Nov once read in London.
///
/// Used by: AppModel (makes the one, beside the history service, and hands its
/// count to More's history model), HomeStatsReads (Home's five reads, which
/// HomeModel makes), ResultsModel (the streak line), the stats tests,
/// AppModelOpenQuizTests; the stats segment (its calendar, and the static
/// functions over a snapshot).
// FUTURE FIX, Home's reads: Home makes four of these reads on the main thread each
// time it is shown, and two of them fetch every row (about 0.4 s each on 20,000
// rows). Home could read one StatsSnapshot off the main actor, as the stats segment does.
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
    // writing one are mixed; telling them apart is accuracyByQuizType's.
    /// Right rows out of all rows. Nil with none, never 0: Home then says "No
    /// drills yet".
    ///
    /// Used by: Home's stat strip.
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

    /// Of the categories with at least `minimumAnswers` rows, the one with the
    /// lowest accuracy, compared exactly: mood at 143 of 250 is weaker than doer at
    /// 287 of 500. A tie goes to the larger sample, then to the category first in
    /// `JudgementCategory`'s order. Nil when none has enough: Home draws no row.
    ///
    /// Used by: Home's weakest question row, which passes 20.
    func weakestCategory(minimumAnswers: Int) throws -> CategoryAccuracy? {
        var tallies: [String: (answered: Int, correct: Int)] = [:]
        for row in try context.fetch(FetchDescriptor<SavedVerdict>()) {
            tallies[row.judgementCategory, default: (answered: 0, correct: 0)].answered += 1
            if row.isCorrect {
                tallies[row.judgementCategory, default: (answered: 0, correct: 0)].correct += 1
            }
        }
        let qualifying = tallies.compactMap { id, tally -> CategoryAccuracy? in
            // An id this version doesn't know has no label to show, so it is left out.
            guard tally.answered >= minimumAnswers, let category = JudgementCategory(rawValue: id) else { return nil }
            return CategoryAccuracy(judgementCategory: category,
                                    accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }
        return qualifying.min(by: CategoryAccuracy.isWeaker)
    }

    /// The drill of the latest session, by `startedAt`, that a Home drill started.
    /// Nil before the first: Home shows Sound verbs, "Start here". A kind this
    /// version can't read is not a drill.
    ///
    /// Used by: Home's hero.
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
    /// Used by: More's Delete my history, its subtitle and its confirmation; the
    /// stats tests, beside the stats segment's question total.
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
