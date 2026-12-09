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
    ///     let title = try card(title: "Quick practice").difference(from: card(title: "Quick drill")).bounds
    ///
    /// CHOICE: a part is found by changing only it, so a test can say where each text a
    /// caller passes is drawn, even when its colour is used elsewhere in the view.
    ///
    /// Used by: ChartScopeTests, FloatingStartRowTests, SetupAsksBlockTests, DrillCardTests, QuoteTests
    /// and ListRowTests, to find where a part is drawn, and that a disabled chip shows
    /// its choice; QuizPromptSectionTests, to see that a section draws its kind's card;
    /// AnswerSheetTests, to see that a short sheet leaves its readings and explanation
    /// out; SheetSurfaceTests, to see that a handle is drawn as the still bar is.
    func difference(from other: RenderedView) throws -> (area: CGFloat, bounds: CGRect?) {
        try #require(size == other.size, "two drawings of different sizes: \(size) and \(other.size)")
        let differing = scan { pixel(at: $0) != other.pixel(at: $0) }
        return (differing.area, differing.bounds)
    }
}
