// The answer sheet's window: how tall it stands at rest and under a drag, and how far open that is.

import CoreGraphics
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetWindowTests {
    /// The short head 60pt tall, every block 300.
    private let short: CGFloat = 60
    private let tall: CGFloat = 300

    private func height(standsTall: Bool, dragged translation: CGFloat) -> CGFloat {
        AnswerSheetWindow.height(short: short, tall: tall, standsTall: standsTall, dragTranslation: translation)
    }

    /// At rest the window is the short head, or every block.
    @Test func atRestItIsTheShortHeadOrEveryBlock() {
        #expect(height(standsTall: false, dragged: 0) == 60)
        #expect(height(standsTall: true, dragged: 0) == 300)
    }

    /// It follows the finger point for point: up from short, down from tall.
    @Test func itFollowsTheFinger() {
        #expect(height(standsTall: false, dragged: -100) == 160)
        #expect(height(standsTall: true, dragged: 100) == 200)
    }

    /// It stops at either end: never past every block, never under the short head.
    @Test func itStopsAtEitherEnd() {
        #expect(height(standsTall: false, dragged: -400) == 300)
        #expect(height(standsTall: false, dragged: 50) == 60)
        #expect(height(standsTall: true, dragged: -50) == 300)
        #expect(height(standsTall: true, dragged: 400) == 60)
    }

    /// How far open it stands: 0 short, 1 tall, and in between as the finger moves it.
    @Test func howFarOpenItStands() {
        #expect(AnswerSheetWindow.openness(short: short, tall: tall, standsTall: false, dragTranslation: 0) == 0)
        #expect(AnswerSheetWindow.openness(short: short, tall: tall, standsTall: true, dragTranslation: 0) == 1)
        #expect(AnswerSheetWindow.openness(short: short, tall: tall, standsTall: false, dragTranslation: -120) == 0.5)
        #expect(AnswerSheetWindow.openness(short: short, tall: tall, standsTall: true, dragTranslation: 60) == 0.75)
        #expect(AnswerSheetWindow.openness(short: short, tall: tall, standsTall: false, dragTranslation: 40) == 0)
    }

    /// A window with nothing more to show than its short head stands fully open.
    @Test func aWindowWithNothingMoreStandsFullyOpen() {
        #expect(AnswerSheetWindow.openness(short: 60, tall: 60, standsTall: false, dragTranslation: 0) == 1)
    }
}
