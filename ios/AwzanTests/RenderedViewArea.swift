// How much of a drawn view is one colour, for finding a filled box or a line of faint text.

import SwiftUI
@testable import Awzan

extension RenderedView {
    /// The area of solid pixels that are the colour, as Paper draws it, in square
    /// points. A ticked 22pt box is about 400 of them; a 1pt border is a thin strip.
    ///
    ///     #expect(try RenderedView(option).area(of: Midad.select) > 300)
    ///
    /// Used by: AnswerOptionButtonTests, to find a ticked box; AxisGroupTests, to find
    /// a row's ✕; AnswerSheetTests, to find the note's semibold names; ChartScopeTests,
    /// FloatingStartRowTests, SetupAsksBlockTests, DrillCardTests, QuoteTests, ListRowTests and
    /// ScreenTitleTests, to measure how much of a colour a part adds.
    func area(of color: Color, tolerance: Int = 8) -> CGFloat {
        scan(color: color, tolerance: tolerance).area
    }
}
