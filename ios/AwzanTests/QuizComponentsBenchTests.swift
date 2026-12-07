// The quiz components' gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct QuizComponentsBenchTests {
    /// agent-gallery-shot.sh takes these names, so each is pinned as a literal.
    @Test func thePageNamesArePinned() {
        #expect(QuizComponentsBench.Page.allCases.map(\.rawValue) == [
            "quiz-bar", "quiz-prompt-derived", "quiz-prompt-spec", "quiz-prompt-meaning",
            "quiz-sheet", "quiz-sheet-typed", "quiz-sheet-right", "quiz-sheet-tips",
            "quiz-grid", "quiz-grid-left", "quiz-grid-off", "quiz-grid-command", "quiz-peek",
        ])
    }

    @Test func eachPageIsABenchUnderItsName() {
        #expect(QuizComponentsBench.benches.map(\.id) == QuizComponentsBench.Page.allCases.map(\.rawValue))
    }

    /// Each page is a gallery page of its own, so a screenshot can ask for it.
    @Test func eachPageIsShownAloneByItsName() {
        for page in QuizComponentsBench.Page.allCases {
            #expect(DesignSystemGallery.Page(named: page.rawValue) == .bench(id: page.rawValue))
        }
    }
}
