// The pixel a colour is drawn as, for checking what one point of a drawn view shows.

import SwiftUI
import Testing
@testable import Awzan

extension RenderedView {
    /// The pixel a colour is drawn as in Paper, read off a 1pt square of it, to compare
    /// with one point of a drawn view.
    ///
    ///     #expect(group.pixel(at: CGPoint(x: 300, y: 64.5)) == (try RenderedView.swatch(Midad.line)))
    ///
    /// Used by: ListGroupTests, to tell a hairline from a row; StatStripTests, to find
    /// the hairline over the weakest row.
    static func swatch(_ color: Color) throws -> Pixel {
        try RenderedView(Rectangle().fill(color).frame(width: 1, height: 1)).pixel(at: CGPoint(x: 0.5, y: 0.5))
    }
}
