// The prompt card's two sizes, and the rule that no letter on it is ever the sign's red.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PromptCardTests {
    // MARK: The sizes

    /// The word under study is the hero before the answer and `arabicDisplay` after it,
    /// on a word card and a derived-word card alike.
    @Test func theWordShrinksFromHeroToDisplayOnceGraded() {
        #expect(PromptCardSize.full.wordStyle == .arabicHero)
        #expect(PromptCardSize.compact.wordStyle == .arabicDisplay)
    }

    @Test func theMeaningShrinksFromMeaningDisplayToReading() {
        #expect(PromptCardSize.full.meaningStyle == .meaningDisplay)
        #expect(PromptCardSize.compact.meaningStyle == .reading)
    }

    /// bundle.css: 20 20 24 before the answer, 12 16 16 after it.
    @Test func eachSizeHasTheDesignsPadding() {
        #expect(PromptCardSize.full.padding == EdgeInsets(top: 20, leading: 20, bottom: 24, trailing: 20))
        #expect(PromptCardSize.compact.padding == EdgeInsets(top: 12, leading: 16, bottom: 16, trailing: 16))
    }

    @Test func aCompactWordCardIsShorterThanAFullOne() throws {
        let content = PromptCardContent.word(text: "تَنْصُرُ", gloss: "“to help”")
        let full = try RenderedView(PromptCard(content, size: .full).frame(width: 360))
        let compact = try RenderedView(PromptCard(content, size: .compact).frame(width: 360))
        #expect(compact.size.height < full.size.height)
    }

    // MARK: The sign

    /// Every letter on the card is ink, in every layout and size: the sign is the answer.
    @Test func noLayoutDrawsTheSign() throws {
        let pills = [PromptPill("Form I", arabic: nil), PromptPill("present", arabic: "مُضَارِع")]
        let layouts: [PromptCardContent] = [
            .word(text: "تَنْصُرُ", gloss: "“to help”"),
            .spec(radicals: ["ظ", "ه", "ر"], gloss: "“to appear”", pills: pills),
            .meaning(reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"]),
            .derivedRequest(verb: "اِسْتَمَدَّ", gloss: "“to seek help”", pills: pills),
            .derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”"),
        ]
        for content in layouts {
            for size in PromptCardSize.allCases {
                let card = try RenderedView(PromptCard(content, size: size).frame(width: 360).background(Midad.ground))
                #expect(!card.contains(Midad.sign), "\(content) at \(size)")
            }
        }
    }
}
