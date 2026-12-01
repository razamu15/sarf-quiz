// What a drag on the answer sheet moves, played sample by sample: the sheet, the details, and the hand-over between them.

import CoreGraphics
import Testing
@testable import Awzan

struct AnswerSheetDragTrackerTests {
    /// The sheet's two heights 240pt apart.
    private let travel: CGFloat = 240

    /// One sample of a finger: its travel so far, down positive, and how far the details
    /// under it are scrolled; nil when it is not on details that scroll.
    private struct Sample {
        let translation: CGFloat
        let detailsScrolledBy: CGFloat?
    }

    /// Plays a drag to a tracker and gives the sheet's offset after each sample, and
    /// whether the sheet took the drag over from the details there.
    private func play(restsTall: Bool, _ samples: [Sample]) -> (tracker: AnswerSheetDragTracker,
                                                                offsets: [CGFloat], takeOvers: [Bool]) {
        var tracker = AnswerSheetDragTracker(restsTall: restsTall, travel: travel, translation: samples[0].translation,
                                             detailsScrolledBy: samples[0].detailsScrolledBy)
        var offsets = [tracker.sheetOffset(translation: samples[0].translation)]
        var takeOvers = [false]
        for sample in samples.dropFirst() {
            takeOvers.append(tracker.move(translation: sample.translation, detailsScrolledBy: sample.detailsScrolledBy))
            offsets.append(tracker.sheetOffset(translation: sample.translation))
        }
        return (tracker, offsets, takeOvers)
    }

    /// A finger on the head or the bar, not on any details.
    private func onTheHead(_ translations: [CGFloat]) -> [Sample] {
        translations.map { Sample(translation: $0, detailsScrolledBy: nil) }
    }

    // MARK: The sheet follows the finger

    /// A tall sheet dragged down from its head follows the finger point for point, from
    /// where the drag started, and stops at its short height.
    @Test func aTallSheetFollowsTheFingerDownToShort() {
        let drag = play(restsTall: true, onTheHead([10, 40, 130, 250, 400]))
        #expect(drag.offsets == [0, 30, 120, 240, 240])
    }

    /// A short sheet dragged up opens, and stops at its tall height.
    @Test func aShortSheetFollowsTheFingerUpToTall() {
        let drag = play(restsTall: false, onTheHead([-10, -70, -250, -500]))
        #expect(drag.offsets == [0, -60, -240, -240])
    }

    /// Dragged the way it can't go, the sheet stays where it rests.
    @Test func draggedTheWayItCantGoItStays() {
        #expect(play(restsTall: true, onTheHead([-10, -80])).offsets == [0, 0])
        #expect(play(restsTall: false, onTheHead([10, 80])).offsets == [0, 0])
    }

    /// A drag that turns back brings the sheet back with it.
    @Test func aDragThatTurnsBackBringsTheSheetBack() {
        let drag = play(restsTall: true, onTheHead([10, 150, 90, 20, -30]))
        #expect(drag.offsets == [0, 140, 80, 10, 0])
    }

    // MARK: The details and the sheet

    /// On a tall sheet's details at their top, a drag down moves the sheet at once.
    @Test func onDetailsAtTheirTopADragDownMovesTheSheet() {
        let drag = play(restsTall: true, [Sample(translation: 10, detailsScrolledBy: 0),
                                           Sample(translation: 60, detailsScrolledBy: 0)])
        #expect(drag.tracker.mover == .sheet(from: 10))
        #expect(drag.offsets == [0, 50])
    }

    /// On a tall sheet's details, a drag up scrolls them and leaves the sheet where it is.
    @Test func onDetailsADragUpScrollsThem() {
        let drag = play(restsTall: true, [Sample(translation: -10, detailsScrolledBy: 0),
                                           Sample(translation: -80, detailsScrolledBy: 70)])
        #expect(drag.tracker.mover == .details)
        #expect(drag.offsets == [0, 0])
    }

    /// On details scrolled down, a drag down scrolls them back to their top first; once
    /// they are there the sheet takes the drag over, from that point of the finger.
    @Test func onDetailsScrolledDownTheSheetTakesOverAtTheirTop() {
        let drag = play(restsTall: true, [Sample(translation: 10, detailsScrolledBy: 90),
                                           Sample(translation: 60, detailsScrolledBy: 40),
                                           Sample(translation: 100, detailsScrolledBy: 0),
                                           Sample(translation: 160, detailsScrolledBy: 0)])
        #expect(drag.takeOvers == [false, false, true, false])
        #expect(drag.offsets == [0, 0, 0, 60])
    }

    /// Details pulled a little past their top, as a scroll view stretches, are at their
    /// top: the sheet takes over.
    @Test func detailsStretchedPastTheirTopAreAtTheirTop() {
        var tracker = AnswerSheetDragTracker(restsTall: true, travel: travel, translation: -10, detailsScrolledBy: 0)
        let tookOver = tracker.move(translation: 30, detailsScrolledBy: -4)
        #expect(tookOver)
    }

    /// A drag that starts up on the details and turns back down hands over once they are
    /// back at their top, and never while the finger is still going up.
    @Test func aDragThatTurnsBackOnTheDetailsHandsOverAtTheirTop() {
        let drag = play(restsTall: true, [Sample(translation: -10, detailsScrolledBy: 0),
                                           Sample(translation: -60, detailsScrolledBy: 50),
                                           Sample(translation: -80, detailsScrolledBy: 70),
                                           Sample(translation: -20, detailsScrolledBy: 10),
                                           Sample(translation: -10, detailsScrolledBy: 0),
                                           Sample(translation: 30, detailsScrolledBy: 0)])
        #expect(drag.takeOvers == [false, false, false, false, true, false])
        #expect(drag.offsets == [0, 0, 0, 0, 0, 40])
    }

    /// Once the sheet has the drag it keeps it: turning back up opens the sheet again,
    /// and the details stay put.
    @Test func onceTheSheetHasTheDragItKeepsIt() {
        let drag = play(restsTall: true, [Sample(translation: 10, detailsScrolledBy: 0),
                                           Sample(translation: 120, detailsScrolledBy: 0),
                                           Sample(translation: -50, detailsScrolledBy: 0)])
        #expect(drag.tracker.mover == .sheet(from: 10))
        #expect(drag.offsets == [0, 110, 0])
    }

    // MARK: Letting go

    /// Let go past halfway, the sheet settles at its other height; short of halfway, back.
    @Test func letGoPastHalfwayItSettlesAtTheOtherHeight() {
        let tracker = play(restsTall: true, onTheHead([10, 200])).tracker
        #expect(tracker.release(translation: 140, velocity: 0) == .otherHeight)
        #expect(tracker.release(translation: 100, velocity: 0) == .back)
    }

    /// A flick carries a short drag to the other height, and a flick back undoes a long one.
    @Test func aFlickCountsTheFingersSpeed() {
        let opening = play(restsTall: false, onTheHead([-10, -60])).tracker
        #expect(opening.release(translation: -60, velocity: -500) == .otherHeight)
        let closing = play(restsTall: true, onTheHead([10, 200])).tracker
        #expect(closing.release(translation: 200, velocity: -800) == .back)
    }

    /// A drag the system cancels puts a moved sheet back where it rests, and leaves one
    /// the details had untouched.
    @Test func aCancelledDragPutsTheSheetBack() {
        #expect(play(restsTall: true, onTheHead([10, 180])).tracker.cancel() == .back)
        #expect(play(restsTall: true, [Sample(translation: -10, detailsScrolledBy: 0)]).tracker.cancel() == .untouched)
    }

    /// A drag the details had leaves the sheet untouched when it ends.
    @Test func aDragTheDetailsHadLeavesTheSheetUntouched() {
        let tracker = play(restsTall: true, [Sample(translation: -10, detailsScrolledBy: 0)]).tracker
        #expect(tracker.release(translation: -300, velocity: -2000) == .untouched)
    }
}
