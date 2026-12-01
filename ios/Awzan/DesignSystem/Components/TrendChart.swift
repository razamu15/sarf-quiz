// Accuracy over days: a gold line with a point per day, broken wherever a day had no answers.

import Charts
import SwiftUI

/// A line chart of accuracy by day from 0 to 100%, with light gridlines, a few date labels
/// and no legend. A day with no answers breaks the line: each stretch of days with answers
/// is its own line, and a lone day shows as a point.
///
///     TrendChart(days: last30Days, accessibilitySummary: "Accuracy over 30 days, from 61% to 78%")
///
/// The chart is one element for a screen reader, which reads `accessibilitySummary`. It has
/// no card of its own: put it on one with `statsCardSurface()`.
///
/// Used by: the gallery's StatsComponentsBench, and TrendChartTests.
public struct TrendChart: View {
    private let days: [TrendDay]
    private let accessibilitySummary: String
    private let calendar: Calendar

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var plotHeight: CGFloat = 140

    /// - Parameters:
    ///   - days: oldest first, one entry for every calendar day, with nil for a day without answers.
    ///   - accessibilitySummary: what a screen reader says for the chart, worded by the screen.
    ///   - calendar: what makes one day follow another.
    public init(days: [TrendDay], accessibilitySummary: String, calendar: Calendar = .current) {
        self.days = days
        self.accessibilitySummary = accessibilitySummary
        self.calendar = calendar
    }

    public var body: some View {
        let runs = TrendDay.runs(days, calendar: calendar)
        Chart {
            ForEach(runs.indices, id: \.self) { run in
                ForEach(runs[run], id: \.date) { point in
                    LineMark(
                        x: .value("Day", point.date),
                        y: .value("Accuracy", point.fraction),
                        series: .value("Stretch", run)
                    )
                    .foregroundStyle(Midad.selectLine)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    PointMark(x: .value("Day", point.date), y: .value("Accuracy", point.fraction))
                        .foregroundStyle(Midad.selectLine)
                        .symbolSize(28)
                }
            }
        }
        .chartLegend(.hidden)
        .chartYScale(domain: 0...1)
        .chartXScale(domain: xDomain, range: .plotDimension(startPadding: Midad.space2, endPadding: Midad.space6))
        .chartYAxis { yAxis }
        .chartXAxis { xAxis }
        .environment(\.calendar, calendar)
        .environment(\.timeZone, calendar.timeZone)
        .frame(height: min(plotHeight, 260))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    /// First day to last, so the line fills the width; a single day gets a day each side.
    private var xDomain: ClosedRange<Date> {
        guard let first = days.first?.date, let last = days.last?.date, first < last else {
            let day = days.first?.date ?? Date(timeIntervalSinceReferenceDate: 0)
            let before = calendar.date(byAdding: .day, value: -1, to: day) ?? day
            let after = calendar.date(byAdding: .day, value: 1, to: day) ?? day
            return before...after
        }
        return first...last
    }

    private var yAxis: some AxisContent {
        AxisMarks(position: .leading, values: [0.0, 0.5, 1.0]) { value in
            AxisGridLine(stroke: StrokeStyle(lineWidth: 1)).foregroundStyle(Midad.line)
            AxisValueLabel {
                if let fraction = value.as(Double.self) {
                    Text(fraction, format: .percent)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
            }
        }
    }

    private var xAxis: some AxisContent {
        // Fewer labels at the accessibility sizes, where each one is wide.
        AxisMarks(values: .stride(by: .day, count: dynamicTypeSize.isAccessibilitySize ? 14 : 7)) { value in
            AxisValueLabel(collisionResolution: .disabled) {
                if let date = value.as(Date.self) {
                    Text(date, format: .dateTime.day().month(.abbreviated))
                        .typeStyle(.caption)
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(Midad.inkMuted)
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("TrendChart · gaps, one lone day, mostly empty", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.trendPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("TrendChart · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.trendPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("TrendChart · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.trendPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
