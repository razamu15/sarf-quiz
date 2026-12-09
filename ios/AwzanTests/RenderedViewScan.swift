// One walk over a drawn view's pixels, which finds how much, where and how long a set of pixels is.

import SwiftUI
@testable import Awzan

/// What a walk over a drawn view found about the pixels that were hits, as Paper draws
/// them, in points from the top left. Every field is nil or zero where nothing was hit.
///
/// Used by: RenderedView.scan(color:tolerance:) and RenderedView.scan(isHit:), and
/// through them area(of:), bounds(of:), span(of:), longestRun(of:) and difference(from:).
struct PixelScan {
    /// The area of the hit pixels, in square points.
    let area: CGFloat
    /// The smallest rectangle holding every hit pixel.
    let bounds: CGRect?
    /// From the leftmost hit pixel's left edge to the rightmost one's right edge.
    let span: ClosedRange<CGFloat>?
    /// The longest unbroken run of hit pixels in one row, in points.
    let longestRun: CGFloat
}

extension RenderedView {
    /// Walks the view one pixel at a time, row by row from the top, and gathers what the
    /// hits add up to.
    ///
    ///     let scan = view.scan { point in view.pixel(at: point) != other.pixel(at: point) }
    ///
    /// Used by: scan(color:tolerance:), and difference(from:) to find where two drawings differ.
    func scan(isHit: (CGPoint) -> Bool) -> PixelScan {
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var count = 0
        var longest = 0
        var bounds: CGRect?
        var span: ClosedRange<CGFloat>?
        for row in stride(from: step / 2, to: size.height, by: step) {
            var run = 0
            for column in stride(from: step / 2, to: size.width, by: step) {
                guard isHit(CGPoint(x: column, y: row)) else {
                    run = 0
                    continue
                }
                count += 1
                run += 1
                longest = max(longest, run)
                let cell = CGRect(x: column - step / 2, y: row - step / 2, width: step, height: step)
                bounds = bounds.map { $0.union(cell) } ?? cell
                // The pixel covers half a step either side of its centre.
                let (left, right) = (column - step / 2, column + step / 2)
                span = span.map { min($0.lowerBound, left)...max($0.upperBound, right) } ?? left...right
            }
        }
        return PixelScan(area: CGFloat(count) * step * step, bounds: bounds, span: span,
                         longestRun: CGFloat(longest) * step)
    }

    /// Walks the view for the solid pixels that are the colour, as Paper draws it, give or
    /// take `tolerance` levels per channel.
    ///
    /// Used by: area(of:), bounds(of:), span(of:) and longestRun(of:).
    func scan(color: Color, tolerance: Int) -> PixelScan {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        return scan { point in
            let pixel = pixel(at: point)
            return pixel.alpha == 255
                && abs(pixel.red - target[0]) <= tolerance
                && abs(pixel.green - target[1]) <= tolerance
                && abs(pixel.blue - target[2]) <= tolerance
        }
    }
}
