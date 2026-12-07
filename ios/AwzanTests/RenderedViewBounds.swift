// Where one colour sits in a drawn view, for finding which side a part is on and how far it reaches.

import SwiftUI
@testable import Awzan

extension RenderedView {
    /// The smallest rectangle holding every solid pixel that is the colour, as Paper
    /// draws it, in points from the top left; nil when there is none.
    ///
    ///     let chevron = try #require(RenderedView(row).bounds(of: Midad.inkFaint))
    ///
    /// CHOICE: a part is found by where its colour is drawn, so a test can say which side
    /// it is on without matching exact pixels.
    ///
    /// Used by: ScreenTitleTests, FloatingStartRowTests, ChartScopeTests, StatStripTests,
    /// DrillCardTests, QuoteTests and ListRowTests, to find where a part in its own
    /// colour is drawn.
    func bounds(of color: Color, tolerance: Int = 8) -> CGRect? {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        // FUTURE FIX, one pixel scan: `area(of:)`, `span(of:)`, `longestRun(of:)` and
        // `difference(from:)` each repeat this scan, and `span` is this rectangle's left
        // and right. One scan should serve all five.
        // One step is one pixel at the 3x the view is drawn at.
        let step: CGFloat = 1 / 3
        var found: CGRect?
        for row in stride(from: step / 2, to: size.height, by: step) {
            for column in stride(from: step / 2, to: size.width, by: step) {
                let pixel = pixel(at: CGPoint(x: column, y: row))
                guard pixel.alpha == 255,
                      abs(pixel.red - target[0]) <= tolerance,
                      abs(pixel.green - target[1]) <= tolerance,
                      abs(pixel.blue - target[2]) <= tolerance
                else { continue }
                let cell = CGRect(x: column - step / 2, y: row - step / 2, width: step, height: step)
                found = found.map { $0.union(cell) } ?? cell
            }
        }
        return found
    }
}
