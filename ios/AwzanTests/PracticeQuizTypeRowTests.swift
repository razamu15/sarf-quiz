// One row of the question card at rest, chosen and not, and how the choice moves between rows.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeQuizTypeRowTests {
    private func row(isSelected: Bool,
                     summary: String = "You see a word — name its form, tense, iʿrāb, voice and doer.") throws -> RenderedView {
        try RenderedView(
            PracticeQuizTypeRow(
                name: "Break down the word", arabic: "تَحْلِيل صَرْفِي",
                summary: summary,
                isSelected: isSelected) {}
            .frame(width: 318)
            .background(Midad.raised))
    }

    /// Chosen, the ring is filled and a dot sits at its centre; not chosen, the ring is
    /// empty, with no dot left showing.
    @Test func onlyTheChosenRowShowsItsDot() throws {
        let chosen = try row(isSelected: true)
        let notChosen = try row(isSelected: false)
        // The mark is 22pt, at the left edge, centred on the name's line, and the row
        // not chosen is that line alone.
        let centre = CGPoint(x: 11, y: notChosen.size.height / 2)
        let inTheRing = CGPoint(x: 18, y: centre.y)
        #expect(chosen.pixel(at: centre) == (try RenderedView.swatch(Midad.onSelect)))
        #expect(chosen.pixel(at: inTheRing) == (try RenderedView.swatch(Midad.select)))
        #expect(notChosen.pixel(at: centre) == (try RenderedView.swatch(Midad.raised)))
        #expect(notChosen.pixel(at: inTheRing) == (try RenderedView.swatch(Midad.raised)))
    }

    /// The chosen row is taller by its one line on what it asks.
    @Test func onlyTheChosenRowSaysWhatItAsks() throws {
        let chosen = try row(isSelected: true)
        let notChosen = try row(isSelected: false)
        #expect(chosen.size.height - notChosen.size.height > 15, "\(chosen.size) \(notChosen.size)")
    }

    /// Not chosen, the folded line takes no room and draws nothing, however long it is.
    @Test func aRowNotChosenHidesItsLineWhole() throws {
        let short = try row(isSelected: false, summary: "One line.")
        let long = try row(isSelected: false, summary: String(repeating: "A line that wraps. ", count: 8))
        #expect(short.size == long.size, "\(short.size) \(long.size)")
        #expect(try short.difference(from: long).area == 0)
    }

    /// The choice moves with the app's ease, as a card opens, and at once under Reduce Motion.
    @Test func itMovesUnlessReduceMotionIsOn() {
        #expect(PracticeQuizTypeRow.motion(reduceMotion: false) == .easeInOut(duration: 0.2))
        #expect(PracticeQuizTypeRow.motion(reduceMotion: true) == nil)
    }
}
