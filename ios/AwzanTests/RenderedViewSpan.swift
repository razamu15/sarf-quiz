// Where across a drawn view one colour is found, for finding where a rule or a word sits.

import SwiftUI
@testable import Awzan

extension RenderedView {
    /// From the leftmost to the rightmost solid pixel that is the colour, as Paper
    /// draws it, in points from the view's left edge. Nil where the colour is nowhere.
    ///
    ///     #expect(try RenderedView(group).span(of: Midad.line, tolerance: 1) == 8...10)
    ///
    /// Used by: AxisGroupTests, to find where the under rule sits; AnswerOptionButtonTests,
    /// to find an Arabic-only option's word on the right.
    func span(of color: Color, tolerance: Int = 8) -> ClosedRange<CGFloat>? {
        scan(color: color, tolerance: tolerance).span
    }
}
