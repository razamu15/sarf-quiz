// What a level card draws: the picked tint and gold line only on the picked one.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct LevelCardTests {
    @Test func onlyThePickedCardIsTintedAndOutlined() throws {
        func card(isPicked: Bool) throws -> RenderedView {
            try RenderedView(LevelCard("Beginner", arabic: "كَتَبَ", sentence: "I’m new to ṣarf.",
                                       isPicked: isPicked) {}.frame(width: 360))
        }
        let picked = try card(isPicked: true)
        let other = try card(isPicked: false)
        #expect(picked.contains(Midad.selectSoft, tolerance: 1) && picked.contains(Midad.selectLine))
        #expect(!other.contains(Midad.selectSoft, tolerance: 1) && !other.contains(Midad.selectLine))
    }
}
