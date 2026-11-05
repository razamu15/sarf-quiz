// The quiz bar's ticks: done, now and upcoming by place, never right or wrong.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct QuizBarTickTests {
    @Test func theTicksBeforeNowAreDoneAndTheTicksAfterItUpcoming() {
        #expect(QuizBarTick.ticks(now: 3, total: 10)
            == [.done, .done, .done, .now] + Array(repeating: .upcoming, count: 6))
    }

    @Test func theFirstQuestionHasNothingDone() {
        #expect(QuizBarTick.ticks(now: 0, total: 5) == [.now, .upcoming, .upcoming, .upcoming, .upcoming])
    }

    @Test func theLastQuestionHasNothingUpcoming() {
        #expect(QuizBarTick.ticks(now: 4, total: 5) == [.done, .done, .done, .done, .now])
    }

    @Test func aSessionOfOneIsOneTickNow() {
        #expect(QuizBarTick.ticks(now: 0, total: 1) == [.now])
    }

    /// bundle.css: done is ink, now is line-strong, upcoming is fill.
    @Test func eachTickHasItsFill() {
        #expect(QuizBarTick.done.fill == Midad.ink)
        #expect(QuizBarTick.now.fill == Midad.lineStrong)
        #expect(QuizBarTick.upcoming.fill == Midad.fill)
    }

    /// A bar that turns colour mid-quiz teaches nothing; the score belongs to Results.
    @Test func noTickIsRightOrWrong() {
        for tick in QuizBarTick.allCases {
            #expect(tick.fill != Midad.correct)
            #expect(tick.fill != Midad.wrong)
        }
    }

    // MARK: What the bar draws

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

    /// The ✕ is a full tap target, so the bar is never shorter than 44pt.
    @Test func theBarIsATapTargetHigh() throws {
        let bar = try RenderedView(
            QuizBar(.fixedLength(now: 0, total: 5, count: "1 of 5"), quitLabel: "Quit") {}.frame(width: 370)
        )
        #expect(bar.size.height >= Midad.tapTarget)
    }
}
