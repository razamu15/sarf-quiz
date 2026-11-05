// How much of a drawn view is one colour, for looks whose colour a blended text edge can also make.

import SwiftUI
@testable import Awzan

extension RenderedView {
    /// The share of the view, from 0 to 1, that is the colour as Paper draws it, give or
    /// take a few levels per channel. One pixel is read per point.
    ///
    /// CHOICE: a share, not `contains`, where one blended pixel at the edge of a hairline
    /// or a letter can match the colour by chance: a `line` hairline over `raised` blends
    /// to within two levels of `selectSoft`.
    ///
    ///     #expect(try RenderedView(gridWithAHit).share(of: Midad.selectSoft) > 0.03)
    ///
    /// Used by: ParadigmGridTests, for the hit cell's tint and outline; QuizBarTickTests
    /// and AnswerSheetTests, for `wrong`, which the blended edge of ink can match.
    func share(of color: Color, tolerance: Int = 6) -> Double {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        var matching = 0
        var total = 0
        for y in stride(from: 0.5, to: size.height, by: 1) {
            for x in stride(from: 0.5, to: size.width, by: 1) {
                let pixel = pixel(at: CGPoint(x: x, y: y))
                total += 1
                guard pixel.alpha == 255 else { continue }
                if abs(pixel.red - target[0]) <= tolerance,
                   abs(pixel.green - target[1]) <= tolerance,
                   abs(pixel.blue - target[2]) <= tolerance {
                    matching += 1
                }
            }
        }
        return total == 0 ? 0 : Double(matching) / Double(total)
    }
}
