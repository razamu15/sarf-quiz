// What a tick section draws: its rows while open, its summary while closed, and two rows to a line when asked.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TickSectionTests {
    private func height(summary: String? = nil, isExpanded: Bool, layout: TickSectionLayout = .list) throws -> CGFloat {
        try RenderedView(TickSection("Forms", selectAll: nil, opener: nil, summary: summary,
                                     isExpanded: isExpanded, layout: layout) {
            ForEach(0..<3) { _ in Color.clear.frame(height: 100) }
        }.frame(width: 360)).size.height
    }

    @Test func aClosedSectionDrawsNoRows() throws {
        #expect(abs(try height(isExpanded: false) - TickSectionHeading.minHeight) < 0.01)
    }

    @Test func theSummaryStandsInForTheRows() throws {
        #expect(try height(summary: "Past · Present", isExpanded: false) > height(isExpanded: false) + 40)
        #expect(try height(summary: "Past · Present", isExpanded: true) == height(isExpanded: true))
    }

    /// Three rows of 100pt are 300 in a list and 200 in two columns.
    @Test func twoColumnsPutTwoRowsOnALine() throws {
        let saved = try height(isExpanded: true, layout: .list) - height(isExpanded: true, layout: .twoColumns)
        #expect(saved > 80 && saved < 110, "\(saved)")
    }
}
