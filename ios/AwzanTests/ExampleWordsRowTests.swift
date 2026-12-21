// What a row of example words draws: a box behind each word or none, and the first word at the right.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ExampleWordsRowTests {
    @Test func eachLookHasItsBox() {
        #expect(ExampleWordsLook.boxes.boxFill == Midad.fill)
        #expect(ExampleWordsLook.boxesOnTint.boxFill == Midad.raised)
        #expect(ExampleWordsLook.plain.boxFill == nil)
    }

    /// Changing the first word changes the right end of the row, not the left.
    @Test func theFirstWordIsAtTheRight() throws {
        func row(_ words: [String]) throws -> RenderedView {
            try RenderedView(ExampleWordsRow(words, look: .plain).frame(width: 340, alignment: .trailing))
        }
        let changed = try #require(row(["كَتَبَ", "نَصَرَ"]).difference(from: row(["فَتَحَ", "نَصَرَ"])).bounds)
        #expect(changed.maxX > 320, "\(changed)")
        #expect(changed.minX > 240, "\(changed)")
    }
}
