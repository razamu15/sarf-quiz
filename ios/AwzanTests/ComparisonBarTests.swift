// The comparison bar: which preset chips are on or greyed out, the picked look of the tick, and what a tap on the tick does.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ComparisonBarTests {
    private func preset(_ id: String, isAvailable: Bool = true, isOn: Bool = false) -> ComparisonPreset {
        ComparisonPreset(id: id, label: id.capitalized, isAvailable: isAvailable, isOn: isOn)
    }

    private func bar(_ presets: [ComparisonPreset], differingOnly: Bool = false) -> some View {
        ComparisonBar(
            heading: "Compared with", rightSideName: "majhūl", presetsLabel: "Vary", presets: presets,
            choosePreset: { _ in }, summary: "9 of 14 rows differ", differingOnlyLabel: "Differing rows only",
            differingOnly: .constant(differingOnly), closeLabel: "Close the comparison", close: {}
        )
        .frame(width: 360)
    }

    @Test func theOnPresetIsDrawnSelected() throws {
        #expect(try RenderedView(bar([preset("voice", isOn: true), preset("tense")])).points(of: Midad.select) > 500)
        #expect(try RenderedView(bar([preset("voice"), preset("tense")])).points(of: Midad.select) < 50)
    }

    /// A greyed-out chip has a dashed border, so it draws less of the border colour than the
    /// same chip when it is available; a blended text edge could match its faint label by chance.
    @Test func anUnavailablePresetIsDashed() throws {
        let greyed = try RenderedView(bar([preset("voice"), preset("tense", isAvailable: false)])).points(of: Midad.lineStrong)
        let available = try RenderedView(bar([preset("voice"), preset("tense")])).points(of: Midad.lineStrong)
        #expect(available > greyed + 40, "available \(available), greyed \(greyed)")
    }

    /// An unavailable preset is drawn, not left out, so the row keeps its shape.
    @Test func anUnavailablePresetTakesItsPlace() throws {
        let both = try RenderedView(bar([preset("voice"), preset("tense", isAvailable: false)]))
        let one = try RenderedView(bar([preset("voice")]))
        #expect(both.bounds(of: Midad.lineStrong) != nil)
        #expect(both.size.height >= one.size.height)
    }

    @Test func theTickIsGoldOnceTicked() throws {
        #expect(try RenderedView(bar([preset("voice")], differingOnly: false)).points(of: Midad.select) < 50)
        #expect(try RenderedView(bar([preset("voice")], differingOnly: true)).points(of: Midad.select) > 500)
    }

    @Test func aTapOnTheTickFlipsTheBinding() {
        var ticked = false
        let tick = ComparisonDifferingOnlyTick(
            label: "Differing rows only", isTicked: Binding(get: { ticked }, set: { ticked = $0 }))
        tick.flip()
        #expect(ticked)
        tick.flip()
        #expect(!ticked)
    }

    /// The card grows to hold its content at the largest size and keeps the screen's width.
    @Test func theLargestTextDoesNotClip() throws {
        let presets = [preset("voice", isOn: true), preset("irab"), preset("tense", isAvailable: false), preset("next-form"), preset("wazn")]
        let normal = try RenderedView(bar(presets))
        let large = try RenderedView(bar(presets).environment(\.dynamicTypeSize, .accessibility5))
        #expect(large.size.width == 360)
        #expect(large.size.height > normal.size.height)
        // The card's ink never reaches its border.
        let ink = try #require(large.bounds(of: Midad.ink))
        #expect(ink.minX > 8 && ink.maxX < 352, "\(ink)")
    }
}
