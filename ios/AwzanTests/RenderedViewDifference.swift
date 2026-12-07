// Where two drawings of one view differ, for finding where a part is drawn and that it is drawn at all.

import SwiftUI
import Testing
@testable import Awzan

extension RenderedView {
    /// Where this drawing and another of the same size differ, pixel by pixel: the area
    /// in square points, and the smallest rectangle holding it, in points from the top
    /// left. The rectangle is nil where nothing differs. Draw a view twice with one text
    /// changed, and the rectangle is where that text is drawn.
    ///
    ///     let kicker = try card(kicker: "Start here").difference(from: card(kicker: "Go on")).bounds
    ///
    /// CHOICE: a part is found by changing only it, so a test can say where each text a
    /// caller passes is drawn, even when its colour is used elsewhere in the view.
    ///
    /// Used by: ChartScopeTests, FloatingStartRowTests, SetupAsksBlockTests, StatStripTests, DrillCardTests, QuoteTests
    /// and ListRowTests, to find where a part is drawn, and that a disabled chip shows
    /// its choice; QuizPromptSectionTests, to see that a section draws its kind's card;
    /// AnswerSheetTests, to see that a short sheet leaves its readings and explanation
    /// out; SheetSurfaceTests, to see that a handle is drawn as the still bar is.
    func difference(from other: RenderedView) throws -> (area: CGFloat, bounds: CGRect?) {
        try #require(size == other.size, "two drawings of different sizes: \(size) and \(other.size)")
        // FUTURE FIX, one pixel scan: `area(of:)`, `bounds(of:)`, `span(of:)` and
        // `longestRun(of:)` each repeat this scan. One scan should serve all five.
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var count = 0
        var bounds: CGRect?
        for row in stride(from: step / 2, to: size.height, by: step) {
            for column in stride(from: step / 2, to: size.width, by: step) {
                let point = CGPoint(x: column, y: row)
                guard pixel(at: point) != other.pixel(at: point) else { continue }
                count += 1
                let cell = CGRect(x: column - step / 2, y: row - step / 2, width: step, height: step)
                bounds = bounds.map { $0.union(cell) } ?? cell
            }
        }
        return (CGFloat(count) * step * step, bounds)
    }
}
