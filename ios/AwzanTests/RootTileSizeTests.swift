// Which root tiles cast a shadow: the small ones in a list row lie flat.

import Testing
@testable import Awzan

struct RootTileSizeTests {
    @Test func onlyTheSmallTilesLieFlat() {
        #expect(RootTileSize.small.shadow == nil)
        #expect(ShadowLayers(RootTileSize.medium.shadow) == ShadowLayers(.raised))
        #expect(ShadowLayers(RootTileSize.large.shadow) == ShadowLayers(.raised))
    }
}
