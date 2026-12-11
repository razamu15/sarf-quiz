// The top of the sheet panel: the bar drawn still, the bar as a handle, read by VoiceOver or not, or no bar.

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

    /// A handle looks as the still bar does: the same bar in the same place.
    @Test func aHandleIsDrawnAsTheStillBarIs() throws {
        let still = try panel(.drawn)
        let handle = try panel(.handle(label: "Show the explanation") {})
        #expect(still.contains(Midad.lineStrong))
        #expect(try still.difference(from: handle).area == 0)
    }

    /// A handle VoiceOver skips looks as any handle does.
    @Test func aHandleSkippedByVoiceOverIsDrawnAsTheStillBarIs() throws {
        let still = try panel(.drawn)
        let handle = try panel(.handleSkippedByVoiceOver {})
        #expect(try still.difference(from: handle).area == 0)
    }

    /// A panel with no bar draws none, and keeps 20pt above its first block where the
    /// bar's strip takes 29pt.
    @Test func aPanelWithNoBarDrawsNone() throws {
        let none = try panel(nil)
        #expect(!none.contains(Midad.lineStrong))
        #expect(abs(try panel(.drawn).size.height - none.size.height - 9) < 0.5)
    }
}
