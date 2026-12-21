// The gallery's page for the card that starts a quiz on named topics, and the line at its foot.

import SwiftUI

/// One topic with its words, several with a note, and one that cannot start, each with its foot
/// line; and the same page in Night. The component's previews draw these samples too.
///
/// Used by: DesignSystemGallery, as the benches below; TopicsStartCard's previews;
/// TopicsStartCardBenchTests.
@MainActor
enum TopicsStartCardBench {
    static let benches: [GalleryBench] = [
        GalleryBench(id: "topics-start-card", title: "Home · Quick practice on topics") { page },
        GalleryBench(id: "topics-start-card-night", title: "Home · Quick practice on topics, Night") {
            page.preferredColorScheme(.dark)
        },
    ]

    static var page: some View {
        VStack(spacing: Midad.space4) {
            TopicsStartCard(title: "Quick practice", description: "The table you’ve covered.",
                            topics: ["The past"], words: ["كَتَبَ", "كَتَبَا", "كَتَبُوا"], note: nil,
                            startLabel: "Start", startDisabledReason: nil,
                            foot: CardFootLink([.strong("1 of 7 tables"), .plain("covered"), .dot, .action("Add")]) {}) {}
            TopicsStartCard(title: "Quick practice", description: "A mix of what you’ve covered.",
                            topics: ["The past", "The present", "Manṣūb and majzūm"], words: [],
                            note: "Sound and doubled verbs.", startLabel: "Start", startDisabledReason: nil,
                            foot: CardFootLink([.plain("Covering"), .strong("everything")]) {}) {}
            TopicsStartCard(title: "Quick practice", description: "A mix of what you’ve covered.",
                            topics: [], words: [], note: nil, startLabel: "Start",
                            startDisabledReason: "None of these verbs can be drawn yet.", foot: nil) {}
        }
    }
}
