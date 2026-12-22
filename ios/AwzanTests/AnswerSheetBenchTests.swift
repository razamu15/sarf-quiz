// The answer sheet's gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct AnswerSheetBenchTests {
    /// agent-gallery-shot.sh takes these names, so each is pinned as a literal.
    @Test func thePageNamesArePinned() {
        #expect(AnswerSheetBench.Page.allCases.map(\.rawValue) == [
            "answer-sheet-short-miss", "answer-sheet-short-right",
            "answer-sheet-short-mistakes", "answer-sheet-mistakes", "answer-sheet-mistakes-night",
            "answer-sheet-mistakes-largest", "answer-sheet-form-ii", "answer-sheet-form-i",
            "answer-sheet-long-word", "answer-sheet-long-word-large-text", "answer-sheet-right", "answer-sheet-write-miss", "answer-sheet-night", "answer-sheet-largest",
        ])
    }

    /// Each page is a gallery page of its own, so a screenshot can ask for it.
    @Test func eachPageIsShownAloneByItsName() {
        #expect(AnswerSheetBench.benches.map(\.id) == AnswerSheetBench.Page.allCases.map(\.rawValue))
        for page in AnswerSheetBench.Page.allCases {
            #expect(DesignSystemGallery.Page(named: page.rawValue) == .bench(id: page.rawValue))
        }
    }
}
