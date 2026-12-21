// What a topics card draws: its topics, words, note and foot only when given, and a filled Start that a reason disables.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TopicsStartCardTests {
    private func card(topics: [String] = [], words: [String] = [], note: String? = nil,
                      reason: String? = nil, foot: CardFootLink? = nil) throws -> RenderedView {
        try RenderedView(TopicsStartCard(title: "Quick practice", description: "A mix of what you’ve covered.",
                                         topics: topics, words: words, note: note, startLabel: "Start",
                                         startDisabledReason: reason, foot: foot) {}
            .frame(width: 360))
    }

    /// Each part takes room of its own, and none when it is not given.
    @Test func eachPartIsDrawnOnlyWhenGiven() throws {
        let bare = try card().size.height
        #expect(try card(topics: ["The past"]).size.height > bare)
        #expect(try card(words: ["كَتَبَ"]).size.height > bare)
        #expect(try card(note: "Common verbs.").size.height > bare)
        #expect(try card(reason: "None can be drawn yet.").size.height > bare)
        #expect(try card(foot: CardFootLink([.action("Add")]) {}).size.height > bare)
    }

    @Test func aReasonDisablesStart() throws {
        let ready = try card()
        let off = try card(reason: "None can be drawn yet.")
        #expect(ready.area(of: Midad.action) - off.area(of: Midad.action) > 10_000)
    }

    /// agent-gallery-shot.sh takes these names, so they are pinned as literals.
    @Test func itsGalleryPagesAreShownAloneByName() {
        for name in ["topics-start-card", "topics-start-card-night"] {
            #expect(DesignSystemGallery.Page(named: name) == .bench(id: name), "\(name)")
        }
    }
}
