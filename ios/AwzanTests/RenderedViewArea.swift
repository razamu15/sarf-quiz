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
    /// FloatingStartRowTests, SetupAsksBlockTests, StatStripTests, DrillCardTests, QuoteTests, ListRowTests and
    /// ScreenTitleTests, to measure how much of a colour a part adds.
    func area(of color: Color, tolerance: Int = 8) -> CGFloat {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var count = 0
        for row in stride(from: step / 2, to: size.height, by: step) {
            for column in stride(from: step / 2, to: size.width, by: step) {
                let pixel = pixel(at: CGPoint(x: column, y: row))
                if pixel.alpha == 255
                    && abs(pixel.red - target[0]) <= tolerance
                    && abs(pixel.green - target[1]) <= tolerance
                    && abs(pixel.blue - target[2]) <= tolerance {
                    count += 1
                }
            }
        }
        return CGFloat(count) * step * step
    }
}
