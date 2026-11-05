// The shared pieces' gallery bench: the name scripts pass to show it alone.

import Testing
@testable import Awzan

@MainActor
struct SharedPiecesBenchTests {
    /// agent-gallery-shot.sh takes this name, so it is pinned as a literal.
    @Test func theBenchIsShownAloneByItsName() {
        #expect(DesignSystemGallery.Page(named: "shared-pieces") == .bench(id: "shared-pieces"))
        #expect(DesignSystemGallery.Page.names.contains("shared-pieces"))
    }
}
