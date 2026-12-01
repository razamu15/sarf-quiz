// What the week bars draw: a bar per week as tall as its count, none for a week with 0, each count above and each label under its bar, and a fixed height.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct WeekBarsTests {
    private func bars(_ weeks: [WeekCount], size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(WeekBars(weeks: weeks, accessibilitySummary: "summary").frame(width: 328)
            .environment(\.dynamicTypeSize, size))
    }

    private func halves(of drawn: RenderedView) -> (left: CGRect, right: CGRect) {
        (CGRect(x: 0, y: 0, width: drawn.size.width / 2, height: drawn.size.height),
         CGRect(x: drawn.size.width / 2, y: 0, width: drawn.size.width / 2, height: drawn.size.height))
    }

    @Test func aBarIsAsTallAsItsCount() throws {
        let drawn = try bars([WeekCount(label: "a", count: 2), WeekCount(label: "b", count: 4)])
        let (left, right) = halves(of: drawn)
        let small = drawn.share(of: Midad.select, in: left) * left.width * left.height
        let big = drawn.share(of: Midad.select, in: right) * right.width * right.height
        #expect(small > 100 && abs(small / big - 0.5) < 0.12, "\(small) \(big)")
    }

    @Test func aWeekWithZeroDrawsNoBarButKeepsItsNumberAndLabel() throws {
        let weeks = [WeekCount(label: "a", count: 0), WeekCount(label: "b", count: 3)]
        let drawn = try bars(weeks)
        let (left, right) = halves(of: drawn)
        #expect(drawn.share(of: Midad.select, in: left) == 0)
        #expect(drawn.share(of: Midad.select, in: right) > 0.05)
        let label = try #require(drawn.difference(from: bars([WeekCount(label: "z", count: 0), weeks[1]])).bounds)
        let zero = try #require(drawn.difference(from: bars([WeekCount(label: "a", count: 1), weeks[1]])).bounds)
        #expect(label.maxX < drawn.size.width / 2 && zero.maxX < drawn.size.width / 2)
    }

    @Test func twoWeeksWithOneLabelAreTwoBars() throws {
        let drawn = try bars([WeekCount(label: "x", count: 3), WeekCount(label: "x", count: 3)])
        let (left, right) = halves(of: drawn)
        #expect(drawn.share(of: Midad.select, in: left) > 0.05 && drawn.share(of: Midad.select, in: right) > 0.05)
    }

    /// The count is above its bar and the label is under it.
    @Test func theCountIsAboveTheBarAndTheLabelUnder() throws {
        let weeks = [WeekCount(label: "3 Nov", count: 4), WeekCount(label: "10 Nov", count: 8)]
        let drawn = try bars(weeks)
        let bar = try #require(drawn.bounds(of: Midad.select))
        let count = try #require(drawn.difference(from: bars([WeekCount(label: "3 Nov", count: 5), weeks[1]])).bounds)
        let label = try #require(drawn.difference(from: bars([WeekCount(label: "4 Nov", count: 4), weeks[1]])).bounds)
        #expect(count.maxY <= bar.maxY && label.minY >= bar.maxY - 1, "\(count) \(bar) \(label)")
    }

    @Test func theChartIsAFixedHeight() throws {
        #expect(abs(try bars([WeekCount(label: "a", count: 1)]).size.height - 110) < 0.5)
        let large = try bars([WeekCount(label: "a", count: 1)], size: .accessibility5).size.height
        #expect(large > 110 && large <= 220, "\(large)")
    }

    @Test func theCeilingLeavesRoomForTheNumberAboveTheTallestBar() {
        #expect(WeekBars.ceiling(of: [WeekCount(label: "a", count: 8)]) == 10)
        #expect(WeekBars.ceiling(of: []) == 1.25)
        #expect(WeekBars.ceiling(of: [WeekCount(label: "a", count: 0)]) == 1.25)
    }
}
