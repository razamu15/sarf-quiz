// The Practice tour as it goes: Next walks every step and Done ends it as finished, Skip ends it at once, both are saved, and it never starts again once ended or in a held-back launch.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("The Practice tour as it goes")
struct PracticeGuideTests {
    private let store = GuidesSeenStoreInMemory()
    private let seen: GuidesSeen

    init() {
        seen = GuidesSeen(store: store)
    }

    private func starting(_ inThisLaunch: GuidesInThisLaunch = .shownUntilSeen) -> PracticeGuide? {
        PracticeGuide.starting(seen: seen, inThisLaunch: inThisLaunch,
                               draft: .firstOpen(length: .fixed(15)), infoButtonShown: true)
    }

    @Test func itStartsOnlyUntilEndedAndNotWhenHeldBack() {
        #expect(starting() != nil)
        #expect(starting(.heldBack) == nil)
        seen.endPracticeGuide(.skipped)
        #expect(starting() == nil)
    }

    @Test func nextWalksEveryStepAndDoneFinishes() throws {
        let guide = try #require(starting())
        #expect(guide.shownStep?.number == 1)
        #expect(guide.shownStep?.count == 7)
        #expect(guide.shownStep?.step.place == .middle)
        for number in 2...7 {
            guide.next()
            #expect(guide.shownStep?.number == number)
        }
        #expect(guide.shownStep?.step.place == .pointsAt(.lengthAndStart))
        guide.next()
        #expect(guide.shownStep == nil)
        #expect(guide.ending == .finished)
        #expect(seen.practiceGuideEnding == .finished)
    }

    @Test func skipEndsAtOnceAndIsSaved() throws {
        let guide = try #require(starting())
        guide.next()
        guide.skip()
        #expect(guide.shownStep == nil)
        #expect(seen.practiceGuideEnding == .skipped)
        guide.next()
        #expect(guide.ending == .skipped)
    }
}
