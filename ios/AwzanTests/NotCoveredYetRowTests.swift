// What the not-covered-yet line draws: its title in gold, at least a tap high, and a long detail on more lines.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct NotCoveredYetRowTests {
    @Test func aLongDetailWraps() throws {
        func row(_ detail: String) throws -> RenderedView {
            try RenderedView(NotCoveredYetRow("Not covered yet", detail: detail) {}
                .frame(width: 240).background(Midad.raised))
        }
        let short = try row("6 tables")
        let long = try row("the command, the passive, derived nouns, and every form after the first")
        #expect(short.size.height >= Midad.tapTarget)
        #expect(long.size.height > short.size.height, "\(short.size) \(long.size)")
        #expect(short.contains(Midad.selectLine))
    }
}
