// What the stat strip holds and draws: each number in its column, the weakest row when there is one, its meter.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct StatStripTests {
    private let streak = StatFigure("5", label: "day streak")
    private let thisWeek = StatFigure("86", label: "this week")
    private let accuracy = StatFigure("71%", label: "accuracy")

    private func weakest(_ accuracy: Double) -> WeakestQuestion {
        WeakestQuestion(heading: "Weakest question", question: "Iʿrāb",
                        accuracyText: "58% of 40 answers", accuracy: accuracy)
    }

    @Test func eachInitHoldsItsState() {
        let history = StatStrip(streak: streak, thisWeek: thisWeek, accuracy: accuracy, weakest: weakest(0.58))
        #expect(history.content == .history(streak: streak, thisWeek: thisWeek, accuracy: accuracy,
                                            weakest: weakest(0.58)))
        let empty = StatStrip(noHistory: "No drills yet", explanation: "Your streak shows up here.")
        #expect(empty.content == .noHistory(title: "No drills yet", explanation: "Your streak shows up here."))
    }

    @Test func theWeakestRowIsDrawnOnlyWhenThereIsOne() throws {
        let with = try RenderedView(StatStrip(streak: streak, thisWeek: thisWeek, accuracy: accuracy,
                                              weakest: weakest(0.58)).frame(width: 360))
        let without = try RenderedView(StatStrip(streak: streak, thisWeek: thisWeek, accuracy: accuracy,
                                                 weakest: nil).frame(width: 360))
        // 12pt of spacing, 12pt under the hairline, a label, a title and a meter.
        #expect(with.size.height - without.size.height > 60, "\(with.size) \(without.size)")
    }

    /// The meter's track is the card's width less its 16pt sides, 328pt, and 4pt high,
    /// so half of it is about 656 square points of `inkMuted`.
    @Test func theMeterFillsToTheAccuracy() throws {
        func strip(_ fraction: Double) throws -> RenderedView {
            try RenderedView(StatStrip(streak: streak, thisWeek: thisWeek, accuracy: accuracy,
                                       weakest: weakest(fraction)).frame(width: 360))
        }
        let filled = try strip(0.75).area(of: Midad.inkMuted) - strip(0.25).area(of: Midad.inkMuted)
        #expect(abs(filled - 0.5 * 328 * 4) < 60, "\(filled)")
    }

    /// The three numbers stand in three equal columns, in the order streak, this week,
    /// accuracy. Columns are (328 − 2 × 8) / 3 = 104pt wide and 8pt apart, inside the
    /// card's 16pt sides, so they start at 16, 128 and 240.
    @Test func theNumbersStandInThreeEqualColumnsInOrder() throws {
        let blank = StatFigure("", label: "")
        let eight = StatFigure("8", label: "")
        let strips = [
            StatStrip(streak: eight, thisWeek: blank, accuracy: blank, weakest: nil),
            StatStrip(streak: blank, thisWeek: eight, accuracy: blank, weakest: nil),
            StatStrip(streak: blank, thisWeek: blank, accuracy: eight, weakest: nil),
        ]
        for (strip, columnStart) in zip(strips, [16.0, 128.0, 240.0]) {
            let figure = try #require(try RenderedView(strip.frame(width: 360)).bounds(of: Midad.ink))
            #expect(abs(figure.minX - columnStart) < 3, "\(figure), not at \(columnStart)")
        }
    }
}
