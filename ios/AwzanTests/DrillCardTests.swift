// What a drill card draws: every text it is given, top to bottom in order, the switch between the drills, a filled Start that a reason disables, and the reason under it.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct DrillCardTests {
    private static let reason = "None of this drill's verbs can be drawn yet."

    private func card(
        title: String = "Quick practice",
        description: String = "Pick a set of verbs, then press Start.",
        drills: [String] = ["Sound", "Weak", "Mazīd"],
        on drill: String = "Weak",
        startLabel: String = "Start",
        startDisabledReason: String?
    ) -> some View {
        DrillCard(title: title, description: description,
                  drills: drills.map { Segment($0, english: $0) }, selection: .constant(drill),
                  startLabel: startLabel, startDisabledReason: startDisabledReason) {}
            .frame(width: 360)
    }

    /// An enabled Start is a 52pt bar of `action` across the card; a disabled one is
    /// `fill`. (Paper's `action` is also the title's ink, so the two are compared.)
    @Test func aReasonDisablesStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: Self.reason))
        #expect(ready.area(of: Midad.action) - off.area(of: Midad.action) > 10_000)
    }

    /// The reason is a line of its own under Start.
    @Test func theReasonIsPrintedUnderStart() throws {
        let ready = try RenderedView(card(startDisabledReason: nil))
        let off = try RenderedView(card(startDisabledReason: Self.reason))
        // 8pt of spacing and a line of hint.
        #expect(off.size.height - ready.size.height > 20, "\(ready.size) \(off.size)")
        let start = try #require(off.difference(from: RenderedView(card(startLabel: "Begin",
                                                                        startDisabledReason: Self.reason))).bounds)
        let printed = try #require(off.difference(from: RenderedView(card(
            startDisabledReason: "This drill could not make a question."))).bounds)
        #expect(start.maxY < printed.minY, "\(start) \(printed)")
    }

    /// A foot line goes under Start; with none the card is as it was.
    @Test func aFootLineGoesUnderStart() throws {
        func drawn(_ foot: CardFootLink?) throws -> RenderedView {
            try RenderedView(DrillCard(title: "Quick practice", description: "Pick a set of verbs.",
                                       drills: [Segment("Sound", english: "Sound")], selection: .constant("Sound"),
                                       startLabel: "Start", startDisabledReason: nil, foot: foot) {}
                .frame(width: 360))
        }
        let without = try drawn(nil).size.height
        let with = try drawn(CardFootLink([.plain("Covering"), .strong("everything")]) {}).size.height
        #expect(with - without > 20, "\(without) \(with)")
    }

    /// Top to bottom: the title, the description, the switch, and Start, whether it
    /// can start or not.
    @Test func itsPartsReadDownInOrder() throws {
        for reason in [nil, Self.reason] {
            func drawn(title: String = "Quick practice", description: String = "Pick a set of verbs.",
                       drills: [String] = ["Sound", "Weak", "Mazīd"],
                       startLabel: String = "Start") throws -> RenderedView {
                try RenderedView(card(title: title, description: description, drills: drills,
                                      startLabel: startLabel, startDisabledReason: reason))
            }
            let original = try drawn()
            func part(_ changed: RenderedView) throws -> CGRect {
                try #require(original.difference(from: changed).bounds, "\(String(describing: reason))")
            }
            let title = try part(drawn(title: "Quick drill"))
            let description = try part(drawn(description: "Pick some verbs."))
            let segments = try part(drawn(drills: ["Sound", "Weak", "Derived"]))
            let start = try part(drawn(startLabel: "Begin"))
            #expect(title.maxY < description.minY, "\(title) \(description)")
            #expect(description.maxY < segments.minY, "\(description) \(segments)")
            #expect(segments.maxY < start.minY, "\(segments) \(start)")
        }
    }

    /// The switch moves with its selection: Sound and Weak raise different segments.
    @Test func theSwitchShowsTheDrillItIsOn() throws {
        let onSound = try RenderedView(card(on: "Sound", startDisabledReason: nil))
        let onWeak = try RenderedView(card(on: "Weak", startDisabledReason: nil))
        let moved = try #require(onSound.difference(from: onWeak).bounds)
        // The first two segments, of three across the card's 320pt inside.
        #expect(moved.minX < 140 && moved.maxX < 260, "\(moved)")
    }

    @Test func theCardIsRaisedAndBorderedInLine() throws {
        let drawn = try RenderedView(card(startDisabledReason: nil))
        #expect(drawn.contains(Midad.raised, tolerance: 1))
        #expect(drawn.contains(Midad.line, tolerance: 1))
    }
}
