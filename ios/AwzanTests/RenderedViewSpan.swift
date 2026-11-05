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
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var span: ClosedRange<CGFloat>?
        for row in stride(from: step / 2, to: size.height, by: step) {
            for column in stride(from: step / 2, to: size.width, by: step) {
                let pixel = pixel(at: CGPoint(x: column, y: row))
                guard pixel.alpha == 255
                    && abs(pixel.red - target[0]) <= tolerance
                    && abs(pixel.green - target[1]) <= tolerance
                    && abs(pixel.blue - target[2]) <= tolerance else { continue }
                // The pixel covers half a step either side of its centre.
                let (left, right) = (column - step / 2, column + step / 2)
                span = span.map { min($0.lowerBound, left)...max($0.upperBound, right) } ?? left...right
            }
        }
        return span
    }
}
