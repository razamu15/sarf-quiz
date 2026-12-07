// The guides' seen facts: nothing seen on a fresh install, each fact kept under its pinned name, read back after a relaunch, and forgotten by the debug row.

import Foundation
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Guides seen")
struct GuidesSeenTests {
    @Test func aFreshInstallHasSeenNothing() {
        let seen = GuidesSeen(store: GuidesSeenStoreInMemory())
        #expect(seen.welcomeExit == nil)
        for quizType in QuizType.allCases {
            #expect(seen.quizGuideEnding(for: quizType) == nil)
        }
    }

    /// The names the facts are kept under, and the values, are stored: they never change.
    @Test func theStoredNamesArePinned() {
        let store = GuidesSeenStoreInMemory()
        let seen = GuidesSeen(store: store)
        seen.leaveWelcome(.lookedAroundFirst)
        seen.endQuizGuide(for: .identify, .skipped)
        seen.endQuizGuide(for: .produce, .finished)
        #expect(store.names == [
            "guides.welcome": "lookedAroundFirst",
            "guides.quiz.identify": "skipped",
            "guides.quiz.produce": "finished",
        ])
        #expect(WelcomeExit.allCases.map(\.rawValue) == ["startedFirstDrill", "lookedAroundFirst"])
        #expect(QuizGuideEnding.allCases.map(\.rawValue) == ["finished", "skipped"])
        #expect(QuizType.allCases.map(GuidesSeen.quizGuideKey(for:))
                == ["guides.quiz.identify", "guides.quiz.produce", "guides.quiz.derived", "guides.quiz.fromMeaning"])
    }

    /// A new owner of the same store reads what an earlier one saved, as after a relaunch.
    @Test func whatIsSavedIsReadBack() {
        let store = GuidesSeenStoreInMemory()
        let before = GuidesSeen(store: store)
        before.leaveWelcome(.startedFirstDrill)
        before.endQuizGuide(for: .identify, .finished)
        let after = GuidesSeen(store: store)
        #expect(after.welcomeExit == .startedFirstDrill)
        #expect(after.quizGuideEnding(for: .identify) == .finished)
        #expect(after.quizGuideEnding(for: .produce) == nil)
    }

    /// A stored value that is no case's reads as never seen.
    @Test func anUnknownStoredValueReadsAsNotSeen() {
        let store = GuidesSeenStoreInMemory()
        store.setStoredName("closed", forKey: "guides.welcome")
        store.setStoredName("half", forKey: "guides.quiz.identify")
        let seen = GuidesSeen(store: store)
        #expect(seen.welcomeExit == nil)
        #expect(seen.quizGuideEnding(for: .identify) == nil)
    }

    @Test func forgetAllForgetsEveryFact() {
        let store = GuidesSeenStoreInMemory()
        let seen = GuidesSeen(store: store)
        seen.leaveWelcome(.lookedAroundFirst)
        for quizType in QuizType.allCases {
            seen.endQuizGuide(for: quizType, .skipped)
        }
        seen.forgetAll()
        #expect(seen.welcomeExit == nil)
        #expect(QuizType.allCases.allSatisfy { seen.quizGuideEnding(for: $0) == nil })
        #expect(store.names.isEmpty)
    }

    /// UserDefaults keeps the facts across a new owner, as across a relaunch.
    @Test func userDefaultsKeepsTheFacts() throws {
        let storageName = "GuidesSeenTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let defaults = try #require(UserDefaults(suiteName: storageName))
        let seen = GuidesSeen(store: defaults)
        seen.leaveWelcome(.lookedAroundFirst)
        seen.endQuizGuide(for: .produce, .skipped)
        let relaunched = GuidesSeen(store: try #require(UserDefaults(suiteName: storageName)))
        #expect(relaunched.welcomeExit == .lookedAroundFirst)
        #expect(relaunched.quizGuideEnding(for: .produce) == .skipped)
        relaunched.forgetAll()
        #expect(defaults.object(forKey: GuidesSeen.welcomeKey) == nil)
    }
}
