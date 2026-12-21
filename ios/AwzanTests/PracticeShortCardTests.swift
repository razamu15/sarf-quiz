// The line of what is not covered yet at the foot of a Practice card: under the short card's content and under a card that opens, open or closed.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeShortCardTests {
    private static let words = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed", hint: "Hint")

    private func line(_ detail: String) -> NotCoveredYetRow { NotCoveredYetRow("Not covered yet", detail: detail) {} }

    private func short(_ pill: String, line: NotCoveredYetRow?) throws -> RenderedView {
        try RenderedView(PracticeShortCard(title: "Which verbs", notCoveredYet: line) { Pill(pill) }.frame(width: 358))
    }

    private func opening(isExpanded: Bool, answer: String = "Sound", line: NotCoveredYetRow?) throws -> RenderedView {
        try RenderedView(
            DisclosureCard("Which verbs", line: nil, answer: [PillLabel(answer)], isExpanded: isExpanded,
                           disclosure: Self.words, notCoveredYet: line, toggle: {}) { Text(answer) }
                .frame(width: 358))
    }

    @Test func theShortCardReadsContentThenLine() throws {
        let drawn = try short("Common verbs", line: line("6 tables"))
        let pill = try #require(drawn.difference(from: short("Dommon verbs", line: line("6 tables"))).bounds)
        let foot = try #require(drawn.difference(from: short("Common verbs", line: line("5 tables"))).bounds)
        #expect(pill.maxY < foot.minY, "\(pill) \(foot)")
        #expect(try short("Common verbs", line: nil).size.height < drawn.size.height)
    }

    @Test(arguments: [false, true])
    func aCardThatOpensEndsWithItsLine(_ isExpanded: Bool) throws {
        let drawn = try opening(isExpanded: isExpanded, line: line("6 tables"))
        let content = try #require(
            drawn.difference(from: opening(isExpanded: isExpanded, answer: "Xound", line: line("6 tables"))).bounds)
        let foot = try #require(
            drawn.difference(from: opening(isExpanded: isExpanded, line: line("5 tables"))).bounds)
        #expect(content.maxY < foot.minY, "\(content) \(foot)")
        #expect(try opening(isExpanded: isExpanded, line: nil).size.height < drawn.size.height)
    }
}
