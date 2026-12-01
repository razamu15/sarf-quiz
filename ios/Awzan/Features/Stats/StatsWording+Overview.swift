// The stats segment's overview tiles and its trend, worded from the figures.

import Foundation
import SarfQuiz

extension StatsModel.Figures {
    /// The four tiles: quizzes, questions, accuracy, and the day streak with the best.
    ///
    ///     41 quizzes · 934 questions · 78% accuracy · 6 days streak, best 14
    ///     no answer stored                            — accuracy, in faint ink
    ///
    /// Used by: the overview section; StatsWordingTests.
    var overviewTiles: [StatTile] {
        let accuracyTile: StatTile
        if let overallAccuracy {
            accuracyTile = StatTile(HomeWording.percent(overallAccuracy), caption: StatsWording.accuracyCaption)
        } else {
            accuracyTile = .absent(StatsWording.noAccuracy, caption: StatsWording.accuracyCaption)
        }
        return [
            StatTile(HomeWording.count(sessionCount), caption: StatsWording.quizzesCaption(sessionCount)),
            StatTile(HomeWording.count(questionCount), caption: StatsWording.questionsCaption(questionCount)),
            accuracyTile,
            StatTile(StatsWording.days(dayStreak), caption: StatsWording.streakCaption,
                     detail: StatsWording.bestStreak(bestDayStreak)),
        ]
    }

    /// The trend line of the last 30 days, a day with no answers a gap; or a line
    /// saying there was no answer in them.
    ///
    /// Used by: the trend section; StatsWordingTests.
    var trendPanel: StatsModel.TrendPanel {
        let answered = accuracyPerDay.compactMap(\.accuracy)
        guard let lowest = answered.min(by: Accuracy.isWeaker), let highest = answered.max(by: Accuracy.isWeaker) else {
            return .empty(StatsWording.noAnswersInTrend)
        }
        let days = accuracyPerDay.map { day in
            TrendDay(date: day.dayStart, fraction: day.accuracy.map(Self.fraction))
        }
        return .chart(days: days, summary: StatsWording.trendSummary(daysWithAnswers: answered.count,
                                                                    lowest: lowest, highest: highest))
    }

    /// The bars of quizzes per week, a week with none an empty bar; or a line saying
    /// no week had one.
    ///
    /// Used by: the trend section; StatsWordingTests.
    var weekPanel: StatsModel.WeekPanel {
        guard sessionsPerWeek.contains(where: { $0.sessionCount > 0 }) else {
            return .empty(StatsWording.noQuizzesInWeeks)
        }
        let weeks = sessionsPerWeek.indices.map { index in
            let week = sessionsPerWeek[index]
            // The first week names its month, and so does each week a new month starts in.
            let namesMonth = index == 0 || calendar.component(.month, from: week.weekStart)
                != calendar.component(.month, from: sessionsPerWeek[index - 1].weekStart)
            return WeekCount(label: StatsWording.weekLabel(week.weekStart, namesMonth: namesMonth, calendar: calendar),
                             count: week.sessionCount)
        }
        return .bars(weeks: weeks, summary: StatsWording.weeksSummary(sessionsPerWeek.map(\.sessionCount)))
    }

    /// An accuracy as the share a bar or a point is filled to: 12 of 31 is 0.387.
    ///
    /// Used by: trendPanel, and the bars of the weak spots and the breakdown.
    static func fraction(_ accuracy: Accuracy) -> Double {
        Double(accuracy.correct) / Double(accuracy.answered)
    }
}
