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
}
