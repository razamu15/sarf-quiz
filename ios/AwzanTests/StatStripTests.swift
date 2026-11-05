// What the stat strip holds and draws: each number in its place, the weakest row only when there is one,
// and a meter filled to the accuracy.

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

    /// The three numbers stand in three equal columns: the third starts two thirds of
    /// the way across the 328pt inside the card.
    @Test func theNumbersStandInThreeEqualColumns() throws {
        let drawn = try RenderedView(StatStrip(streak: StatFigure("", label: ""),
                                               thisWeek: StatFigure("", label: ""),
                                               accuracy: StatFigure("8", label: ""),
                                               weakest: nil).frame(width: 360))
        let figure = try #require(drawn.bounds(of: Midad.ink))
        // Columns are (328 − 2 × 8) / 3 = 104pt wide, 8pt apart: the third starts at 16 + 224.
        #expect(abs(figure.minX - 240) < 3, "\(figure)")
    }
}
