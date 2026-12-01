// Unbroken stretches of one colour in a drawn view: the longest, for finding a struck line, and each one along a line, for weighing rules.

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

    /// Each unbroken run of the colour met going down the view at `x`, top to bottom,
    /// from where it starts to where it ends, in points. A 2pt rule crossed once is one
    /// run about 2 long.
    ///
    ///     #expect(try RenderedView(grid).runs(of: Midad.selectLine, downAt: 300).count == 3)
    ///
    /// Used by: ParadigmGridTests, to weigh the lines round the hit cells and find the rows.
    func runs(of color: Color, downAt x: CGFloat, tolerance: Int = 8) -> [ClosedRange<CGFloat>] {
        let step: CGFloat = 1 / 3
        return runs(of: color, tolerance: tolerance,
                    along: stride(from: step / 2, to: size.height, by: step).map { CGPoint(x: x, y: $0) })
    }

    /// Each unbroken run of the colour met going across the view at `y`, left to right,
    /// from where it starts to where it ends, in points.
    ///
    /// Used by: ParadigmGridTests, to weigh the lines round the hit cells.
    func runs(of color: Color, acrossAt y: CGFloat, tolerance: Int = 8) -> [ClosedRange<CGFloat>] {
        let step: CGFloat = 1 / 3
        return runs(of: color, tolerance: tolerance,
                    along: stride(from: step / 2, to: size.width, by: step).map { CGPoint(x: $0, y: y) })
    }

    /// The runs of the colour along points a pixel apart, as the pixel steps they span:
    /// the first pixel's start to the last one's end.
    ///
    /// Used by: runs(of:downAt:) and runs(of:acrossAt:).
    private func runs(of color: Color, tolerance: Int, along points: [CGPoint]) -> [ClosedRange<CGFloat>] {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        // One pixel is a third of a point at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var runs: [ClosedRange<CGFloat>] = []
        var start: Int?
        for (index, point) in points.enumerated() {
            let pixel = pixel(at: point)
            let matches = pixel.alpha == 255
                && abs(pixel.red - target[0]) <= tolerance
                && abs(pixel.green - target[1]) <= tolerance
                && abs(pixel.blue - target[2]) <= tolerance
            if matches, start == nil {
                start = index
            } else if !matches, let first = start {
                runs.append(CGFloat(first) * step...CGFloat(index) * step)
                start = nil
            }
        }
        if let first = start { runs.append(CGFloat(first) * step...CGFloat(points.count) * step) }
        return runs
    }
}
