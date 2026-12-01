// Every number the stats segment shows, worked out once from one read of history, off the main actor.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel {
    // CHOICE: every quiz type's bars are worked out in the one pass that reads
    // history, so a change of scope is a lookup: nothing is fetched or counted
    // again on the main thread.
    /// Every number the segment shows, counted from one snapshot of history.
    ///
    ///     sessionCount 41 · questionCount 934 · overallAccuracy 1,826 of 2,341 rows
    ///     dayStreak 6 · bestDayStreak 14
    ///     weakSpots     voice · VII 12 of 31 · mood · II 21 of 40
    ///     breakdowns    identify, produce, derived, fromMeaning: each one's bars
    ///
    /// Used by: StatsModel (its Load), the StatsWording extensions that word each section.
    struct Figures: Equatable, Sendable {
        /// Saved sessions with at least one answer: "41 quizzes".
        let sessionCount: Int
        /// Questions answered, one per saved answer: "934 questions". A parse card is
        /// one, though its rows are up to seven in the accuracy.
        let questionCount: Int
        /// Nil with no answer, never 0.
        let overallAccuracy: Accuracy?
        let dayStreak: Int
        let bestDayStreak: Int
        /// The last 30 local days, oldest first; a day with no answers has no accuracy.
        let accuracyPerDay: [DayAccuracy]
        /// The last 8 weeks, oldest first.
        let sessionsPerWeek: [WeekSessionCount]
        /// The date weak spots count from; nil when they were never reset.
        let weakSpotsCountFrom: Date?
        let weakSpots: GroupedAccuracy<WeakSpotAccuracy>
        /// How many rows each quiz type has, for the scope shown first.
        let quizTypeAccuracy: GroupedAccuracy<QuizTypeAccuracy>
        /// Each quiz type's bars, every quiz type present.
        let breakdowns: [QuizType: Breakdown]
        /// Every mistake in the latest questions with one, most often first.
        let mistakes: ConfusionPairs
        /// How many questions with a mistake `mistakes` was read from.
        let mistakeQuestionsRead: Int
        /// The calendar the days and weeks are in.
        let calendar: Calendar

        /// Counts everything from `snapshot`. Call it off the main actor: it walks
        /// every row several times.
        ///
        /// Used by: StatsModel.reload(), through figures(from:weakSpotsCountFrom:lexicon:).
        init(snapshot: StatsSnapshot, weakSpotsCountFrom: Date?, lexicon: LexiconService) {
            let rows = snapshot.verdictRows
            let calendar = snapshot.calendar
            let answeredDayStarts = StatsService.answeredDayStarts(of: rows.map(\.answeredAt), calendar: calendar)
            sessionCount = snapshot.sessionStarts.count
            questionCount = snapshot.questionCount
            overallAccuracy = StatsService.overallAccuracy(of: rows)
            dayStreak = StatsService.dayStreak(answeredDayStarts: answeredDayStarts, asOf: snapshot.readAt,
                                               calendar: calendar)
            bestDayStreak = StatsService.bestDayStreak(answeredDayStarts: answeredDayStarts, calendar: calendar)
            accuracyPerDay = StatsService.accuracyPerDay(of: rows, lastDays: StatsModel.trendDayCount,
                                                         asOf: snapshot.readAt, calendar: calendar)
            sessionsPerWeek = StatsService.sessionsPerWeek(startedAt: snapshot.sessionStarts,
                                                           lastWeeks: StatsModel.trendWeekCount,
                                                           asOf: snapshot.readAt, calendar: calendar)
            self.weakSpotsCountFrom = weakSpotsCountFrom
            weakSpots = Self.weakSpots(of: rows, countingFrom: weakSpotsCountFrom)
            quizTypeAccuracy = StatsService.accuracyByQuizType(of: rows)
            var breakdowns: [QuizType: Breakdown] = [:]
            for quizType in QuizType.allCases {
                let quizTypeRows = rows.filter { $0.quizType == quizType.rawValue }
                breakdowns[quizType] = Breakdown(quizType: quizType, rows: quizTypeRows, lexicon: lexicon)
            }
            self.breakdowns = breakdowns
            mistakes = snapshot.latestMistakes
            mistakeQuestionsRead = snapshot.mistakeQuestionsRead
            self.calendar = calendar
        }

        /// The same figures, the weak spots counted again from `date`, after a reset.
        ///
        ///     reset at 21:40   →   weak spots from rows answered at or after 21:40: none yet
        ///
        /// Used by: StatsModel.confirmResetWeakSpots().
        func countingWeakSpots(from date: Date, in snapshot: StatsSnapshot) -> Figures {
            Figures(copying: self, weakSpotsCountFrom: date,
                    weakSpots: Self.weakSpots(of: snapshot.verdictRows, countingFrom: date))
        }

        // CHOICE: the quiz type with the most answers comes first, as the one the
        // student drills most; at a tie, or with none, the first in QuizType's order.
        /// The quiz type whose bars are shown until the student picks another.
        ///
        ///     identify 61 · produce 80   →   produce
        ///
        /// Used by: StatsModel.scope.
        var defaultScope: QuizType {
            var most: QuizTypeAccuracy?
            // The rows are in QuizType's order, so a tie keeps the first.
            for row in quizTypeAccuracy.rows {
                if let most, most.accuracy.answered >= row.accuracy.answered { continue }
                most = row
            }
            guard let most else { return QuizType.allCases[0] }
            return most.quizType
        }

        /// One quiz type's bars.
        ///
        /// Used by: the StatsWording extension that words the breakdown.
        func breakdown(in quizType: QuizType) -> Breakdown {
            guard let breakdown = breakdowns[quizType] else {
                preconditionFailure("every quiz type's bars are counted, and \(quizType)'s are missing")
            }
            return breakdown
        }

        /// The weakest spots, from the answers given at or after `date`.
        ///
        /// Used by: init, countingWeakSpots(from:in:).
        private static func weakSpots(of rows: [VerdictRow], countingFrom date: Date?) -> GroupedAccuracy<WeakSpotAccuracy> {
            StatsService.weakSpots(of: rows, upTo: StatsModel.weakSpotCount,
                                   minimumAnswers: StatsModel.weakSpotMinimumAnswers, answeredSince: date)
        }

        /// A copy of `figures` with other weak spots.
        ///
        /// Used by: countingWeakSpots(from:in:).
        private init(copying figures: Figures, weakSpotsCountFrom: Date?, weakSpots: GroupedAccuracy<WeakSpotAccuracy>) {
            sessionCount = figures.sessionCount
            questionCount = figures.questionCount
            overallAccuracy = figures.overallAccuracy
            dayStreak = figures.dayStreak
            bestDayStreak = figures.bestDayStreak
            accuracyPerDay = figures.accuracyPerDay
            sessionsPerWeek = figures.sessionsPerWeek
            self.weakSpotsCountFrom = weakSpotsCountFrom
            self.weakSpots = weakSpots
            quizTypeAccuracy = figures.quizTypeAccuracy
            breakdowns = figures.breakdowns
            mistakes = figures.mistakes
            mistakeQuestionsRead = figures.mistakeQuestionsRead
            calendar = figures.calendar
        }
    }
}
