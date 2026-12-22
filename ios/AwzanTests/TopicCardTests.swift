// What a topic card draws: the picked tint only while ticked, and its words only when it has some.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TopicCardTests {
    private func card(words: [String] = ["كَتَبَ"], _ accessory: TopicCardAccessory?) throws -> RenderedView {
        try RenderedView(TopicCard("The past", termLatin: "māḍī", termArabic: "مَاضٍ", words: words,
                                   accessory: accessory).frame(width: 360))
    }

    @Test func onlyATickedCardIsTinted() throws {
        #expect(try card(.tick(isTicked: true) {}).contains(Midad.selectSoft, tolerance: 1))
        #expect(try !card(.tick(isTicked: false) {}).contains(Midad.selectSoft, tolerance: 1))
        #expect(try !card(.add(label: "Add") {}).contains(Midad.selectSoft, tolerance: 1))
        #expect(try !card(nil).contains(Midad.selectSoft, tolerance: 1))
    }

    @Test func aCardWithNoWordsIsShorter() throws {
        let withWords = try card(nil).size.height
        let without = try card(words: [], nil).size.height
        #expect(withWords - without > 40, "\(withWords) \(without)")
    }
}
