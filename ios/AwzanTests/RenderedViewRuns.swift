// The longest unbroken stretch of one colour across a drawn view, for finding a struck line.

import SwiftUI
@testable import Awzan

extension RenderedView {
    /// The longest run of pixels in one row that are all the colour, as Paper draws
    /// it, in points. A strike through a short English word is one long run; the
    /// letters alone are only short ones.
    ///
    ///     #expect(try RenderedView(chip).longestRun(of: Midad.ink) > 15)
    ///
    /// Used by: ChipTests and AnswerOptionButtonTests, to find a wrong pick's strike.
    func longestRun(of color: Color, tolerance: Int = 8) -> CGFloat {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var longest = 0
        for row in stride(from: step / 2, to: size.height, by: step) {
            var run = 0
            for column in stride(from: step / 2, to: size.width, by: step) {
                let pixel = pixel(at: CGPoint(x: column, y: row))
                let matches = pixel.alpha == 255
                    && abs(pixel.red - target[0]) <= tolerance
                    && abs(pixel.green - target[1]) <= tolerance
                    && abs(pixel.blue - target[2]) <= tolerance
                run = matches ? run + 1 : 0
                longest = max(longest, run)
            }
        }
        return CGFloat(longest) * step
    }
}
