// A dragged panel let go: which stop it settles at, from the drag and the finger's speed, and how it gets there.

import SwiftUI
import Testing
@testable import Awzan

struct SheetDragTests {
    /// The answer sheet resting short, its tall height 240pt up.
    private let tallFromShort: CGFloat = -240
    /// The answer sheet resting tall, its short height 240pt down.
    private let shortFromTall: CGFloat = 240

    /// A release carries the panel about half a second's travel at the finger's speed.
    @Test func aReleaseCarriesTheFingersSpeedForAboutHalfASecond() {
        #expect(abs(SheetDrag.carryPerSpeed - 0.499) < 0.001)
    }

    // MARK: Let go still

    /// Let go still, the panel settles at the nearer stop: short of halfway it goes back,
    /// past halfway it goes on.
    @Test func letGoStillItSettlesAtTheNearerStop() {
        #expect(!SheetDrag.settlesAtOtherStop(translation: -60, velocity: 0, otherStop: tallFromShort))
        #expect(!SheetDrag.settlesAtOtherStop(translation: -120, velocity: 0, otherStop: tallFromShort))
        #expect(SheetDrag.settlesAtOtherStop(translation: -121, velocity: 0, otherStop: tallFromShort))
        #expect(SheetDrag.settlesAtOtherStop(translation: 180, velocity: 0, otherStop: shortFromTall))
    }

    /// Dragged past the other stop, it settles there.
    @Test func draggedPastTheOtherStopItSettlesThere() {
        #expect(SheetDrag.settlesAtOtherStop(translation: -400, velocity: 0, otherStop: tallFromShort))
    }

    /// Dragged away from the other stop, it goes back where it started.
    @Test func draggedTheOtherWayItGoesBack() {
        #expect(!SheetDrag.settlesAtOtherStop(translation: 80, velocity: 0, otherStop: tallFromShort))
        #expect(!SheetDrag.settlesAtOtherStop(translation: -80, velocity: 0, otherStop: shortFromTall))
    }

    // MARK: Let go moving

    /// A flick towards the other stop carries a short drag there: 60pt up at 400pt a
    /// second up carries it about 260pt, past halfway to 240.
    @Test func aFlickTowardsTheOtherStopCarriesAShortDragThere() {
        #expect(SheetDrag.settlesAtOtherStop(translation: -60, velocity: -400, otherStop: tallFromShort))
        #expect(SheetDrag.settlesAtOtherStop(translation: 30, velocity: 600, otherStop: shortFromTall))
    }

    /// A flick back undoes a long drag: 200pt up, then let go at 400pt a second down,
    /// carries it back to 0.
    @Test func aFlickBackUndoesALongDrag() {
        #expect(!SheetDrag.settlesAtOtherStop(translation: -200, velocity: 400, otherStop: tallFromShort))
    }

    /// The table peek, 400pt tall: let go 100pt down still, it springs back; let go
    /// there at 500pt a second down, it goes back to the question.
    @Test func thePeekClosesPastHalfItsHeight() {
        #expect(!SheetDrag.settlesAtOtherStop(translation: 100, velocity: 0, otherStop: 400))
        #expect(SheetDrag.settlesAtOtherStop(translation: 100, velocity: 500, otherStop: 400))
        #expect(SheetDrag.settlesAtOtherStop(translation: 250, velocity: 0, otherStop: 400))
        #expect(!SheetDrag.settlesAtOtherStop(translation: 250, velocity: -600, otherStop: 400))
    }

    /// Two stops at one place leave nowhere to go, however far the finger moves.
    @Test func twoStopsAtOnePlaceLeaveNowhereToGo() {
        #expect(!SheetDrag.settlesAtOtherStop(translation: -300, velocity: -2000, otherStop: 0))
    }

    // MARK: The motion

    /// A release settles with a spring, and at once under Reduce Motion.
    @Test func itSettlesWithASpringOrAtOnceUnderReduceMotion() {
        #expect(SheetDrag.settleMotion(reduceMotion: false) != nil)
        #expect(SheetDrag.settleMotion(reduceMotion: true) == nil)
    }

    /// The answer sheet's spring stays 0.3s with a tenth of bounce, so its feel does not move.
    @Test func theSheetsSpringIsThreeTenthsOfASecondWithATenthOfBounce() {
        #expect(SheetDrag.settleSpring.duration == 0.3)
        #expect(abs(SheetDrag.settleSpring.bounce - 0.1) < 1e-9)
    }

    /// At the sheet's own distance, or less, the stretched spring is the sheet's.
    @Test func aShortWayKeepsTheSheetsSpring() {
        #expect(SheetDrag.settleSpring(travel: SheetDrag.referenceTravel).duration == 0.3)
        #expect(SheetDrag.settleSpring(travel: 100).duration == 0.3)
        #expect(SheetDrag.settleSpring(travel: 0).duration == 0.3)
    }

    /// A longer way takes longer, by the square root of the distance: 2.25 times the way, 1.5 times the time.
    @Test func aLongerWayTakesLongerBySquareRoot() {
        let stretched = SheetDrag.settleSpring(travel: SheetDrag.referenceTravel * 2.25).duration
        #expect(abs(stretched - 0.45) < 1e-9)
        let table = SheetDrag.settleSpring(travel: 760).duration
        #expect(table > 0.3 && table < SheetDrag.longestSettleDuration)
        var last = 0.0
        for travel in stride(from: CGFloat(0), through: 2000, by: 50) {
            let duration = SheetDrag.settleSpring(travel: travel).duration
            #expect(duration >= last)
            last = duration
        }
    }

    /// However far it goes, the spring stops at its cap, with the sheet's bounce.
    @Test func theStretchedSpringIsCappedAndKeepsTheBounce() {
        let far = SheetDrag.settleSpring(travel: 5000)
        #expect(far.duration == SheetDrag.longestSettleDuration)
        #expect(abs(far.bounce - SheetDrag.settleSpring.bounce) < 1e-9)
    }

    /// A panel with a way to go springs, and the finger's speed carries in; Reduce Motion
    /// has none, and a way not yet measured is the sheet's spring.
    @Test func aPanelWithAWayToGoSpringsOrIsAtOnceUnderReduceMotion() {
        #expect(SheetDrag.settleMotion(reduceMotion: false, velocity: 2, travel: 760) != nil)
        #expect(SheetDrag.settleMotion(reduceMotion: false, velocity: 0, travel: nil) != nil)
        #expect(SheetDrag.settleMotion(reduceMotion: true, velocity: 2, travel: 760) == nil)
    }
}
