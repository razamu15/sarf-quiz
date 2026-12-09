// The spec card's list of facts: one row per fact, each at least its size's height, stacked at the largest text.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PromptFactListTests {
    private let present = [
        PromptFact("Form", english: "I", arabic: nil),
        PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
        PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف"),
        PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
        PromptFact("Pronoun", english: "you two (f)", arabic: "أَنْتُمَا"),
    ]

    private func height(_ facts: [PromptFact], _ size: PromptCardSize,
                        _ textSize: DynamicTypeSize = .large) throws -> CGFloat {
        try RenderedView(PromptFactList(facts, size: size).frame(width: 320)
            .environment(\.dynamicTypeSize, textSize)).size.height
    }

    /// Every row is at least its size's height, with a hairline above each.
    @Test(arguments: PromptCardSize.allCases)
    func everyRowIsAtLeastItsSizesHeight(size: PromptCardSize) throws {
        #expect(try height(present, size) >= CGFloat(present.count) * (size.factRowMinHeight + 1))
    }

    /// One fewer fact is one fewer row, as a past word's list has no Iʿrāb row.
    @Test func aFactLeftOutIsARowLeftOut() throws {
        var past = present
        past.remove(at: 3)
        #expect(try height(past, .full) < height(present, .full) - PromptCardSize.full.factRowMinHeight + 1)
    }

    @Test func theCompactListIsShorter() throws {
        #expect(try height(present, .compact) < height(present, .full))
    }

    /// At the largest text a row puts its value under its name, so the list grows
    /// downward rather than running past the card's edge.
    @Test func atTheLargestTextARowStacks() throws {
        let largest = try RenderedView(PromptFactList(present, size: .full).frame(width: 320)
            .environment(\.dynamicTypeSize, .accessibility5))
        #expect(largest.size.width == 320)
        #expect(largest.size.height > 2 * (try height(present, .full)))
    }
}
