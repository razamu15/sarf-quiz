// What the quiz bar draws: the ticks in their fills, left to right, the count, no right or wrong; the endless score; its height.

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

    /// An endless bar, with its score.
    private func endless(right: Int, wrong: Int) throws -> RenderedView {
        try RenderedView(
            QuizBar(.endless(right: right, wrong: wrong, endLabel: "End quiz") {}, quitLabel: "Quit") {}
                .frame(width: 370).background(Midad.ground)
        )
    }

    /// The right count sits by the ✓, in `correct`: four digits of it draw more `correct`
    /// than one.
    @Test func theRightCountIsTheOneInCorrect() throws {
        let manyRight = try endless(right: 8888, wrong: 1)
        let manyWrong = try endless(right: 1, wrong: 8888)
        #expect(manyRight.share(of: Midad.correct) > manyWrong.share(of: Midad.correct))
    }

    /// The wrong count sits by the ✕, in `wrong`: four digits of it draw more `wrong` than
    /// one. Counted in points, since the blended edge of *End quiz*'s ink can match `wrong`.
    @Test func theWrongCountIsTheOneInWrong() throws {
        let manyRight = try endless(right: 8888, wrong: 1)
        let manyWrong = try endless(right: 1, wrong: 8888)
        #expect(manyWrong.points(of: Midad.wrong) > manyRight.points(of: Midad.wrong) + 20)
    }

    /// The score draws its ✓ in `correct` and its ✕ in `wrong`, not only the two counts.
    ///
    /// CHOICE: a fixed floor in points, since the count tests compare two bars that both
    /// draw both marks. At one right and one wrong the score is 55 points of `correct` and
    /// 73 of `wrong`, and its digits alone 20 and 17, so each floor sits about halfway.
    @Test func theScoreDrawsBothMarks() throws {
        let score = try endless(right: 1, wrong: 1)
        #expect(score.points(of: Midad.correct) > 40)
        #expect(score.points(of: Midad.wrong) > 45)
    }

    /// A fixed-length bar, `now` the question on screen, counted from 0.
    private func bar(now: Int, total: Int, count: String) throws -> RenderedView {
        try RenderedView(
            QuizBar(.fixedLength(now: now, total: total, count: count), quitLabel: "Quit") {}
                .frame(width: 370).background(Midad.ground)
        )
    }

    /// Each tick is drawn in its own fill: at the last of ten, nine done ticks are `ink`;
    /// at the first, nine upcoming ones are `fill` and the one now is `lineStrong`. That
    /// one is counted in points, since the blended edge of the ✕ or the count can match it.
    @Test func eachTickIsDrawnInItsFill() throws {
        let first = try bar(now: 0, total: 10, count: "1 of 10")
        let last = try bar(now: 9, total: 10, count: "10 of 10")
        #expect(last.points(of: Midad.ink) > first.points(of: Midad.ink) + 200)
        #expect(first.points(of: Midad.fill) > last.points(of: Midad.fill) + 200)
        #expect(first.points(of: Midad.lineStrong) > 50)
    }

    /// The bar reads left to right, whatever the screen's direction: the ✕ and the done
    /// ticks on the left. With no count, the ✕ is the only `inkMuted`.
    ///
    /// CHOICE: a test reads one part of a drawing by leaving every other text empty, as the
    /// count is here, or by comparing two drawings that differ only in that part, since a
    /// test cannot read what SwiftUI drew as a tree of views.
    @Test func theBarReadsLeftToRight() throws {
        let drawn = try bar(now: 3, total: 10, count: "")
        let half = CGSize(width: drawn.size.width / 2, height: drawn.size.height)
        let left = CGRect(origin: .zero, size: half)
        let right = CGRect(origin: CGPoint(x: half.width, y: 0), size: half)
        #expect(drawn.share(of: Midad.ink, in: left) > drawn.share(of: Midad.ink, in: right) + 0.01)
        #expect(drawn.share(of: Midad.inkMuted, in: left) > drawn.share(of: Midad.inkMuted, in: right))
    }

    /// The count is drawn: `4 of 10` adds `inkMuted` to a bar that has no count.
    @Test func theBarDrawsItsCount() throws {
        let withCount = try bar(now: 3, total: 10, count: "4 of 10")
        let withoutCount = try bar(now: 3, total: 10, count: "")
        #expect(withCount.points(of: Midad.inkMuted) > withoutCount.points(of: Midad.inkMuted) + 20)
    }

    /// The ✕ is a full tap target, so the bar is never shorter than 44pt.
    @Test func theBarIsATapTargetHigh() throws {
        let bar = try RenderedView(
            QuizBar(.fixedLength(now: 0, total: 5, count: "1 of 5"), quitLabel: "Quit") {}.frame(width: 370)
        )
        #expect(bar.size.height >= Midad.tapTarget)
    }
}
