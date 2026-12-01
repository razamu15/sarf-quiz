// The sample numbers the Stats components' gallery pages and previews draw.

import Foundation

/// Fixed sample data, so the stats pages look the same on any day.
///
/// Used by: StatsComponentsBench, AccuracyBarGroup's previews, and StatsComponentsBenchTests.
enum StatsSamples {
    /// A Gregorian calendar in GMT, so a day's label does not move with the device's zone.
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    /// 30 days ending 30 Nov 2026 at noon, oldest first, each with the fraction `at` gives
    /// for its index.
    static func days(_ fraction: (Int) -> Double?) -> [TrendDay] {
        let start = DateComponents(calendar: calendar, timeZone: calendar.timeZone,
                                   year: 2026, month: 11, day: 1, hour: 12).date!
        return (0..<30).map { index in
            TrendDay(date: calendar.date(byAdding: .day, value: index, to: start)!, fraction: fraction(index))
        }
    }

    /// No answers on days 6 to 8 and 17 to 20, so three stretches of days.
    static var twoGaps: [TrendDay] {
        let wave = [0.62, 0.7, 0.66, 0.74, 0.7, 0.78]
        return days { index in
            if (6...8).contains(index) || (17...20).contains(index) { return nil }
            return wave[index % wave.count] + Double(index) * 0.004
        }
    }

    static let twoGapsSummary = "Accuracy over the last 30 days, from 62% to 85%, with no answers on seven days"

    /// Answers on four days only: a lone day, a pair, a lone day and a lone day.
    static var loneDays: [TrendDay] {
        let present: [Int: Double] = [3: 0.5, 12: 0.8, 13: 0.9, 27: 0.0]
        return days { present[$0] }
    }

    /// 30 days with none answered.
    static var noAnswers: [TrendDay] { days { _ in nil } }

    static let overviewTiles = [
        StatTile("41", caption: "quizzes"),
        StatTile("2,341", caption: "questions"),
        StatTile("78%", caption: "accuracy"),
        StatTile("6 days", caption: "streak", detail: "best 14"),
    ]

    /// Three tiles, the accuracy not yet known.
    static let newStudentTiles = [
        StatTile("3", caption: "quizzes"),
        StatTile("27", caption: "questions"),
        StatTile.absent("—", caption: "accuracy", detail: "needs 10 answers"),
    ]

    static let weeks = [
        WeekCount(label: "19 Oct", count: 4), WeekCount(label: "26 Oct", count: 6),
        WeekCount(label: "2 Nov", count: 0), WeekCount(label: "9 Nov", count: 9),
        WeekCount(label: "16 Nov", count: 7), WeekCount(label: "23 Nov", count: 5),
    ]

    static let questionBars = [
        AccuracyBar(id: "form", label: "Form", fraction: 0.91, percentText: "91%", detail: "112 of 123"),
        AccuracyBar(id: "tense", label: "Tense", fraction: 0.88, percentText: "88%", detail: "98 of 111"),
        AccuracyBar(id: "doer", label: "Doer", arabic: "فَاعِل", fraction: 0.74, percentText: "74%", detail: "57 of 77"),
        AccuracyBar(id: "voice", label: "Voice", fraction: 0.61, percentText: "61%", detail: "19 of 31"),
        AccuracyBar(id: "mood", label: "Mood", fraction: 1, percentText: "100%", detail: "8 of 8"),
        AccuracyBar(id: "pronoun", label: "Pronoun", fraction: 0, percentText: "0%", detail: "0 of 2"),
    ]

    /// A label too long for one line among short ones, with and without its Arabic and detail.
    ///
    /// Used by: AccuracyBarGroup's long-labels preview.
    static let longLabelBars = [
        AccuracyBar(id: "form", label: "Form", fraction: 0.91, percentText: "91%"),
        AccuracyBar(id: "derived", label: "Which derivative it is", arabic: "المُشْتَقَّات", fraction: 0.42,
                    percentText: "42%", detail: "21 of 50"),
        AccuracyBar(id: "meaning", label: "Pick the verb from its meaning", fraction: 0.66, percentText: "66%"),
    ]

    static let formBars = [
        AccuracyBar(id: "form-1", label: "I", arabic: "فَعَلَ", fraction: 0.86, percentText: "86%"),
        AccuracyBar(id: "form-2", label: "II", arabic: "فَعَّلَ", fraction: 0.72, percentText: "72%"),
        AccuracyBar(id: "form-7", label: "VII", arabic: "اِنْفَعَلَ", fraction: 0.48, percentText: "48%"),
    ]
}
