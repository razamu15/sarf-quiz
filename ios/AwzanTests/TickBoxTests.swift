// The tick box: which answer is ticked, its size and colours on an option and on a chip, and its tick.
// The expected looks are bundle.css's `.sq-option__box` and `.sq-chip__box`.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TickBoxTests {
    /// A chip and an option both tick their box from this one rule.
    @Test func whatWasPickedIsTicked() {
        #expect(AnswerState.allCases.filter(TickBox.isTicked(for:)) == [.picked, .correct, .wrong])
    }

    @Test func anOptionsBoxIs22AndAChipsIs18() {
        #expect(TickBox.side(on: .option) == 22)
        #expect(TickBox.side(on: .chip) == 18)
    }

    @Test func anEmptyBoxIsRaisedWithAStrongBorder() {
        for surface in AnswerSurface.allCases {
            #expect(TickBox.fill(isTicked: false, on: surface) == Midad.raised)
            #expect(TickBox.border(isTicked: false, on: surface) == Midad.lineStrong)
        }
    }

    /// An option's ticked box is `select` with an `onSelect` tick and a `selectLine` edge.
    @Test func aTickedOptionBoxIsSelectWithAnOnSelectTick() {
        #expect(TickBox.fill(isTicked: true, on: .option) == Midad.select)
        #expect(TickBox.border(isTicked: true, on: .option) == Midad.selectLine)
        #expect(TickBox.tickInk(on: .option) == Midad.onSelect)
    }

    /// A picked chip is already `select`, so its box flips: `onSelect` with a `select` tick.
    @Test func aTickedChipBoxIsOnSelectWithASelectTick() {
        #expect(TickBox.fill(isTicked: true, on: .chip) == Midad.onSelect)
        #expect(TickBox.border(isTicked: true, on: .chip) == Midad.onSelect)
        #expect(TickBox.tickInk(on: .chip) == Midad.select)
    }

    @Test func onlyATickedBoxDrawsItsTick() throws {
        let ticked = try RenderedView(TickBox(isTicked: true, surface: .chip))
        let empty = try RenderedView(TickBox(isTicked: false, surface: .chip))
        #expect(ticked.contains(Midad.select))
        #expect(!empty.contains(Midad.select))
    }

    @Test func theBoxIsDrawnAtItsSide() throws {
        #expect(try RenderedView(TickBox(isTicked: false, surface: .option)).size == CGSize(width: 22, height: 22))
        #expect(try RenderedView(TickBox(isTicked: true, surface: .chip)).size == CGSize(width: 18, height: 18))
    }
}
