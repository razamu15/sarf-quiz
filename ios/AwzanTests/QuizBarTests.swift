// What the quiz bar draws: no right or wrong on a fixed-length bar, the endless score in both colours, and its height.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct QuizBarTests {
    /// `wrong` is a dark neutral that the blended edge of an ink tick can match, so it is
    /// checked as a share of the bar, not as any pixel.
    @Test func aFixedLengthBarDrawsNeitherRightNorWrong() throws {
        let bar = try RenderedView(
            QuizBar(.fixedLength(now: 3, total: 10, count: "4 of 10"), quitLabel: "Quit") {}
                .frame(width: 370).background(Midad.ground)
        )
        #expect(!bar.contains(Midad.correct))
        #expect(bar.share(of: Midad.wrong) < 0.01)
    }

    /// Endless has no total, so the score stands in for the ticks: ✓ in correct, ✕ in wrong.
    @Test func anEndlessBarDrawsTheScoreInBothColours() throws {
        let bar = try RenderedView(
            QuizBar(.endless(right: 12, wrong: 3, endLabel: "End quiz") {}, quitLabel: "Quit") {}
                .frame(width: 370).background(Midad.ground)
        )
        #expect(bar.contains(Midad.correct))
        #expect(bar.contains(Midad.wrong))
    }

    /// The right count sits by the ✓, in `correct`: four digits of it draw more `correct`
    /// than one.
    @Test func theRightCountIsTheOneInCorrect() throws {
        func endless(right: Int, wrong: Int) throws -> RenderedView {
            try RenderedView(
                QuizBar(.endless(right: right, wrong: wrong, endLabel: "End quiz") {}, quitLabel: "Quit") {}
                    .frame(width: 370).background(Midad.ground)
            )
        }
        let manyRight = try endless(right: 8888, wrong: 1)
        let manyWrong = try endless(right: 1, wrong: 8888)
        #expect(manyRight.share(of: Midad.correct) > manyWrong.share(of: Midad.correct))
    }

    /// The ✕ is a full tap target, so the bar is never shorter than 44pt.
    @Test func theBarIsATapTargetHigh() throws {
        let bar = try RenderedView(
            QuizBar(.fixedLength(now: 0, total: 5, count: "1 of 5"), quitLabel: "Quit") {}.frame(width: 370)
        )
        #expect(bar.size.height >= Midad.tapTarget)
    }
}
