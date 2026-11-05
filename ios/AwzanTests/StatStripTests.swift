// What the stat strip holds and draws: each number over its words in its column, the hairline and the weakest row in order when there is one, its meter, and the empty strip.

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

    /// The weakest row prints its accuracy in words, beside the question's name.
    @Test func theWeakestRowPrintsItsAccuracy() throws {
        func strip(_ accuracyText: String) throws -> RenderedView {
            let weakest = WeakestQuestion(heading: "Weakest question", question: "Iʿrāb",
                                          accuracyText: accuracyText, accuracy: 0.58)
            return try RenderedView(StatStrip(streak: streak, thisWeek: thisWeek, accuracy: accuracy,
                                              weakest: weakest).frame(width: 360))
        }
        let words = try strip("58% of 40 answers").area(of: Midad.inkMuted) - strip("").area(of: Midad.inkMuted)
        // About 210 square points of muted words.
        #expect(words > 100, "\(words)")
    }

    /// Before any history the strip is its title in ink and its line under it in
    /// muted ink.
    @Test func theEmptyStripDrawsItsTitleOverItsLine() throws {
        let explanation = "Your streak, this week and accuracy show up after your first drill."
        let empty = try RenderedView(StatStrip(noHistory: "No drills yet", explanation: explanation).frame(width: 360))
        let untitled = try RenderedView(StatStrip(noHistory: "", explanation: explanation).frame(width: 360))
        let titleInk = empty.area(of: Midad.ink) - untitled.area(of: Midad.ink)
        // The title is the only ink, about 1,300 square points of it.
        #expect(titleInk > 600, "\(titleInk)")
        // The title's soft edges come near `inkMuted` here and there, so the line is
        // found by where it ends.
        let title = try #require(empty.bounds(of: Midad.ink))
        let line = try #require(empty.bounds(of: Midad.inkMuted))
        #expect(line.maxY - title.maxY > 10, "\(title) \(line)")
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

    /// Each number stands over its words in its own column, in the order streak, this
    /// week, accuracy. Columns are (328 − 2 × 8) / 3 = 104pt wide and 8pt apart, inside
    /// the card's 16pt sides, so they start at 16, 128 and 240.
    @Test func eachNumberStandsOverItsWordsInItsOwnColumn() throws {
        func strip(column: Int, _ figure: StatFigure) throws -> RenderedView {
            var figures = Array(repeating: StatFigure("", label: ""), count: 3)
            figures[column] = figure
            return try RenderedView(StatStrip(streak: figures[0], thisWeek: figures[1], accuracy: figures[2],
                                              weakest: nil).frame(width: 360))
        }
        for (column, columnStart) in zip(0..<3, [16.0, 128.0, 240.0]) {
            let drawn = try strip(column: column, StatFigure("8", label: "days"))
            // Each is found where the strip changes when it alone is changed.
            let figure = try #require(drawn.difference(from: strip(column: column, StatFigure("9", label: "days")))
                .bounds, "no number in column \(column)")
            let words = try #require(drawn.difference(from: strip(column: column, StatFigure("8", label: "week")))
                .bounds, "no words in column \(column)")
            #expect(abs(figure.minX - columnStart) < 3, "\(figure), not at \(columnStart)")
            #expect(abs(words.minX - columnStart) < 3, "\(words), not at \(columnStart)")
            #expect(words.minY > figure.maxY, "the words under the number: \(figure) \(words)")
        }
    }

    /// A hairline in `line` runs across the card between the numbers' words and the
    /// weakest row's heading: at its left, in the middle and at its right.
    @Test func aHairlinePartsTheNumbersFromTheWeakestRow() throws {
        func strip(streakLabel: String = "day streak", heading: String = "Weakest question") throws -> RenderedView {
            let weakest = WeakestQuestion(heading: heading, question: "Iʿrāb",
                                          accuracyText: "58% of 40 answers", accuracy: 0.58)
            return try RenderedView(StatStrip(streak: StatFigure("5", label: streakLabel), thisWeek: thisWeek,
                                              accuracy: accuracy, weakest: weakest).frame(width: 360))
        }
        let drawn = try strip()
        let words = try #require(drawn.difference(from: strip(streakLabel: "days running")).bounds)
        let heading = try #require(drawn.difference(from: strip(heading: "Weakest skill")).bounds)
        let line = try RenderedView.swatch(Midad.line)
        // The card's border is `line` too, so only the band between the two is read,
        // inside the card's 16pt sides.
        for x in [17.0, 180, 343] {
            let between = stride(from: words.maxY, to: heading.minY, by: 1.0 / 3)
            #expect(between.contains { drawn.pixel(at: CGPoint(x: x, y: $0)) == line },
                    "no hairline at x \(x) between \(words) and \(heading)")
        }
    }

    /// Under the numbers the weakest row reads down: its heading, the question's name
    /// with its accuracy after it, then the meter.
    @Test func theWeakestRowReadsHeadingQuestionThenMeter() throws {
        func strip(streak: String = "5", heading: String = "Weakest question", question: String = "Iʿrāb",
                   accuracyText: String = "58% of 40 answers", accuracy: Double = 0.58) throws -> RenderedView {
            let weakest = WeakestQuestion(heading: heading, question: question,
                                          accuracyText: accuracyText, accuracy: accuracy)
            return try RenderedView(StatStrip(streak: StatFigure(streak, label: "day streak"), thisWeek: thisWeek,
                                              accuracy: self.accuracy, weakest: weakest).frame(width: 360))
        }
        let drawn = try strip()
        func part(_ changed: RenderedView) throws -> CGRect { try #require(drawn.difference(from: changed).bounds) }
        let numbers = try part(strip(streak: "6"))
        let heading = try part(strip(heading: "Weakest skill"))
        let question = try part(strip(question: "Tense"))
        let accuracyText = try part(strip(accuracyText: "58% of 41 answers"))
        let meter = try part(strip(accuracy: 0.3))
        #expect(numbers.maxY < heading.minY, "\(numbers) \(heading)")
        #expect(heading.maxY < question.minY, "\(heading) \(question)")
        #expect(question.minX < accuracyText.minX && accuracyText.minY < question.maxY,
                "the accuracy after the name, on its line: \(question) \(accuracyText)")
        #expect(question.maxY < meter.minY, "\(question) \(meter)")
    }
}
