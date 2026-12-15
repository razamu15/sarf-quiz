// The top of the sheet panel: the bar drawn still, the tinted pull bar, or no bar.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SheetSurfaceTests {
    /// A 390pt panel with this bar over one clear 40pt block.
    private func panel(_ grabBar: SheetGrabBar?) throws -> RenderedView {
        try RenderedView(
            SheetSurface(grabBar: grabBar, drag: nil) { Color.clear.frame(height: 40) }
                .frame(width: 390)
        )
    }

    /// A pull bar is a tinted band out to the panel's edges, with the handle and its words
    /// in `selectLine`, taller than the still bar's strip.
    @Test func aPullBarIsATintedBandAcrossTheTop() throws {
        let still = try panel(.drawn)
        let pullBar = try panel(.pullBar(SheetPullBar(words: "See why", openness: 0, label: "See why") {}))
        #expect(!still.contains(Midad.selectSoft))
        #expect(pullBar.contains(Midad.lineStrong))
        #expect(pullBar.contains(Midad.selectLine))
        // The band reaches both sides of the 390pt panel, past its 20pt padding.
        #expect(pullBar.share(of: Midad.selectSoft, in: CGRect(x: 2, y: 30, width: 10, height: 4)) > 0.9)
        #expect(pullBar.share(of: Midad.selectSoft, in: CGRect(x: 378, y: 30, width: 10, height: 4)) > 0.9)
        #expect(pullBar.size.height > still.size.height + 10)
    }

    /// A tall sheet's pull bar, with no words, keeps the height of a short one's.
    @Test func aPullBarWithNoWordsKeepsItsHeight() throws {
        let short = try panel(.pullBar(SheetPullBar(words: "See why", openness: 0, label: "See why") {}))
        let tall = try panel(.pullBar(SheetPullBar(words: nil, openness: 1, label: "Hide the explanation") {}))
        #expect(short.size.height == tall.size.height)
        #expect(short.points(of: Midad.selectLine) > tall.points(of: Midad.selectLine) + 30)
    }

    /// A panel with no bar draws none, and keeps 20pt above its first block where the
    /// bar's strip takes 29pt.
    @Test func aPanelWithNoBarDrawsNone() throws {
        let none = try panel(nil)
        #expect(!none.contains(Midad.lineStrong))
        #expect(abs(try panel(.drawn).size.height - none.size.height - 9) < 0.5)
    }
}
