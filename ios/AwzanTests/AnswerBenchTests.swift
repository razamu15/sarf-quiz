// The answer components' gallery pages: the names scripts pass to show each one alone.

import Testing
@testable import Awzan

@MainActor
struct AnswerBenchTests {
    /// agent-gallery-shot.sh takes these names, so they are pinned as literals.
    @Test func eachPageIsShownAloneByItsName() {
        for name in ["answer-options", "answer-options-arabic", "answer-chips", "parse-axes", "typed-answer"] {
            #expect(DesignSystemGallery.Page(named: name) == .bench(id: name), "\(name)")
            #expect(DesignSystemGallery.Page.names.contains(name), "\(name)")
        }
    }
}
