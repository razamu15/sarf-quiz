// A count per week as small bars, each with its number above it.

import Charts
import SwiftUI

/// One week on the bars: its label as the screen words it and how many.
///
///     WeekCount(label: "3 Nov", count: 4)
///
/// Used by: WeekBars, which draws a list of them; the gallery's StatsComponentsBench; and
/// WeekBarsTests.
public struct WeekCount: Equatable, Sendable {
    /// Shown under the bar: `3 Nov`.
    public let label: String
    /// How many, shown above the bar. Zero is a real count and draws an empty bar.
    public let count: Int

    public init(label: String, count: Int) {
        precondition(count >= 0, "A week's count is not negative: \(count)")
        self.label = label
        self.count = count
    }
}

/// Small bars of counts per week, oldest first, each with its count above it and its label
/// under it. No axis and no gridlines: the numbers are on the bars.
///
///     WeekBars(weeks: lastSixWeeks, accessibilitySummary: "Sessions per week, 4 to 9")
///
/// One element for a screen reader, which reads `accessibilitySummary`. It has no card of
/// its own: put it on one with `statsCardSurface()`.
///
/// Used by: the gallery's StatsComponentsBench, and WeekBarsTests.
public struct WeekBars: View {
    private let weeks: [WeekCount]
    private let accessibilitySummary: String

    @ScaledMetric(relativeTo: .caption) private var plotHeight: CGFloat = 110

    public init(weeks: [WeekCount], accessibilitySummary: String) {
        self.weeks = weeks
        self.accessibilitySummary = accessibilitySummary
    }

    /// The most the bars reach, with a quarter over for the count above the tallest.
    ///
    /// Used by: the y scale; WeekBarsTests.
    static func ceiling(of weeks: [WeekCount]) -> Double {
        max(1, Double(weeks.map(\.count).max() ?? 0)) * 1.25
    }

    public var body: some View {
        Chart {
            // The bar's position is its index, so two weeks with one label stay two bars.
            ForEach(weeks.indices, id: \.self) { index in
                BarMark(x: .value("Week", String(index)), y: .value("Count", weeks[index].count))
                    .foregroundStyle(Midad.select)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: Midad.radiusXs, topTrailingRadius: Midad.radiusXs))
                    .annotation(position: .top, spacing: 2) {
                        Text(String(weeks[index].count))
                            .typeStyle(.caption)
                            .monospacedDigit()
                            .foregroundStyle(Midad.inkMuted)
                    }
            }
        }
        .chartLegend(.hidden)
        .chartYScale(domain: 0...Self.ceiling(of: weeks))
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: weeks.indices.map(String.init)) { value in
                AxisValueLabel {
                    if let key = value.as(String.self), let index = Int(key), weeks.indices.contains(index) {
                        Text(weeks[index].label.bidiIsolated)
                            .typeStyle(.caption)
                            .foregroundStyle(Midad.inkMuted)
                    }
                }
            }
        }
        .frame(height: min(plotHeight, 220))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }
}

// MARK: - Previews

#Preview("WeekBars · six weeks, one empty", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.weeksPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("WeekBars · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.weeksPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("WeekBars · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.weeksPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
