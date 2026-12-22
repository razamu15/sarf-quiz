// What a card's foot line draws and says: at least a tap high, a long line wrapped, its action in gold, the dot a pause.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct CardFootLinkTests {
    private func link(_ parts: [CardFootLinkPart]) throws -> RenderedView {
        try RenderedView(CardFootLink(parts) {}.frame(width: 200).background(Midad.raised))
    }

    @Test func itIsATapHighAndWraps() throws {
        let short = try link([.plain("Covering"), .strong("everything")])
        let long = try link([.strong("Seven of the seven tables of the verb"), .plain("are covered so far"), .dot,
                             .action("Add the verbs and the forms after the first")])
        #expect(short.size.height >= Midad.tapTarget)
        #expect(long.size.height > short.size.height, "\(short.size) \(long.size)")
    }

    @Test func onlyAnActionIsGold() throws {
        #expect(try link([.action("Add")]).contains(Midad.selectLine))
        #expect(try !link([.plain("Covering"), .strong("everything")]).contains(Midad.selectLine))
    }

    @Test func itsWordsAreReadInOrder() {
        #expect(CardFootLink.spokenLine([.strong("1 of 7 tables"), .plain("covered"), .dot, .action("Add")])
            == "1 of 7 tables covered, Add")
    }
}
