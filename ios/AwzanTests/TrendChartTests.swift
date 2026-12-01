// What the trend chart draws: a line in `selectLine` that breaks at a day with no answers and never falls to 0, a real 0% drawn at the bottom, light gridlines, a fixed height, and labels that fit at the largest text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TrendChartTests {
    private let calendar = StatsSamples.calendar

    private func days(_ fractions: [Double?]) -> [TrendDay] {
        let start = DateComponents(calendar: calendar, timeZone: calendar.timeZone, year: 2026, month: 11, day: 1, hour: 12).date!
        return fractions.enumerated().map {
            TrendDay(date: calendar.date(byAdding: .day, value: $0.offset, to: start)!, fraction: $0.element)
        }
    }

    private func chart(_ fractions: [Double?], size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(TrendChart(days: days(fractions), accessibilitySummary: "summary", calendar: calendar)
            .frame(width: 328).environment(\.dynamicTypeSize, size))
    }

    // MARK: Splitting into stretches

    @Test func aDayWithNoAnswersEndsAStretch() {
        let runs = TrendDay.runs(days([0.5, 0.6, nil, 0.7, 0.8, nil, nil, 0.9]), calendar: calendar)
        #expect(runs.map { $0.map(\.fraction) } == [[0.5, 0.6], [0.7, 0.8], [0.9]])
    }

    @Test func aCalendarDayMissingFromTheListEndsAStretchToo() {
        var list = days([0.5, 0.6, 0.7, 0.8])
        list.remove(at: 2)   // the third day is not in the list at all
        #expect(TrendDay.runs(list, calendar: calendar).map { $0.map(\.fraction) } == [[0.5, 0.6], [0.8]])
    }

    @Test func noAnswersAtAllIsNoStretchAndAZeroIsAPoint() {
        #expect(TrendDay.runs(days([nil, nil]), calendar: calendar).isEmpty)
        #expect(TrendDay.runs([], calendar: calendar).isEmpty)
        #expect(TrendDay.runs(days([nil, 0.0, nil]), calendar: calendar).map { $0.map(\.fraction) } == [[0.0]])
    }

    // MARK: What is drawn

    /// The line has a gap where the middle day has no answers. The left stretch ends and the right one
    /// starts somewhere; between them, nothing in the line's colour is drawn, at any height.
    @Test func aDayWithNoAnswersLeavesAGapInTheLine() throws {
        let gap = try chart([0.5, 0.6, nil, 0.6, 0.7])
        let left = try #require(chart([0.5, 0.6, nil, nil, nil]).bounds(of: Midad.selectLine))
        let right = try #require(chart([nil, nil, nil, 0.6, 0.7]).bounds(of: Midad.selectLine))
        let between = CGRect(x: left.maxX + 1, y: 0, width: right.minX - left.maxX - 2, height: gap.size.height)
        #expect(between.width > 20, "a gap to look in: \(left) \(right)")
        #expect(gap.share(of: Midad.selectLine, in: between) == 0)
        // With the day present, the line crosses it.
        let filled = try chart([0.5, 0.6, 0.6, 0.6, 0.7])
        #expect(filled.share(of: Midad.selectLine, in: between) > 0.01)
        #expect(try gap.difference(from: filled).area > 20)
    }

    /// A day with no answers is not drawn as 0%: nothing sits on the bottom gridline there, where a real 0% does.
    @Test func noAnswersIsNotZeroPercent() throws {
        let missing = try chart([0.5, nil, 0.5])
        let zero = try chart([0.5, 0.0, 0.5])
        let low = try #require(zero.bounds(of: Midad.selectLine))
        let lowest = try #require(missing.bounds(of: Midad.selectLine))
        #expect(low.maxY > lowest.maxY + 30, "a real 0% is drawn near the bottom: \(low) \(lowest)")
    }

    @Test func aLoneDayIsAPoint() throws {
        let lone = try #require(chart([nil, 0.5, nil]).bounds(of: Midad.selectLine))
        #expect(lone.width > 3 && lone.width < 12, "\(lone)")
    }

    @Test func theLineIsInSelectLineAndTheGridIsLight() throws {
        let drawn = try chart([0.5, 0.6, 0.7])
        #expect(drawn.contains(Midad.selectLine) && drawn.contains(Midad.line))
        #expect(!drawn.contains(Midad.select), "gold is for bars, the line is `selectLine`")
        // Three gridlines (0, 50 and 100%), each 1pt thick, cross a plot about 250pt wide.
        let area = drawn.area(of: Midad.line)
        #expect(area > 300 && area < 1200, "\(area)")
    }

    // MARK: Size

    @Test func theChartIsAFixedHeightThatGrowsWithTheText() throws {
        #expect(abs(try chart([0.5, 0.6]).size.height - 140) < 0.5)
        let large = try chart([0.5, 0.6], size: .accessibility5).size.height
        #expect(large > 140 && large <= 260, "\(large)")
    }

    @Test func atTheLargestTextTheLabelsStayInsideTheChart() throws {
        let drawn = try chart([0.5, 0.6, nil, 0.7, 0.8, 0.5, 0.6, 0.4, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1], size: .accessibility5)
        let labels = try #require(drawn.bounds(of: Midad.inkMuted))
        #expect(labels.minX >= 0 && labels.maxX <= 328, "\(labels)")
        #expect(labels.maxY <= drawn.size.height, "\(labels)")
    }
}
