// The prompt card's two sizes, the derived verb's and the root tiles' sizes, and the rule that no letter on it is the sign's red.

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

    /// How tall the card draws its content, without the padding its size adds.
    private func contentHeight(_ content: PromptCardContent, _ size: PromptCardSize) throws -> CGFloat {
        let card = try RenderedView(PromptCard(content, size: size).frame(width: 360))
        return card.size.height - size.padding.top - size.padding.bottom
    }

    /// The word itself shrinks once graded, not only the room around it, on a word card
    /// and a derived-word card alike.
    @Test func theCompactCardDrawsTheWordSmaller() throws {
        let words: [PromptCardContent] = [
            .word(text: "تَنْصُرُ", gloss: "“to help”"),
            .derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”"),
        ]
        for content in words {
            #expect(try contentHeight(content, .compact) < contentHeight(content, .full) - 1, "\(content)")
        }
    }

    /// The reading on a meaning card shrinks too; its root tiles stay the same.
    @Test func theCompactCardDrawsTheMeaningSmaller() throws {
        let content = PromptCardContent.meaning(reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"])
        #expect(try contentHeight(content, .compact) < contentHeight(content, .full) - 1)
    }

    /// A derived request's verb is `arabicDisplay` at both sizes: smaller than the hero a
    /// word card opens with, though its card adds a row for the pills.
    @Test func theDerivedRequestsVerbIsDisplaySizeAtBothSizes() throws {
        let request = PromptCardContent.derivedRequest(verb: "اِسْتَمَدَّ", gloss: "“to seek help”", pills: [])
        let word = PromptCardContent.word(text: "اِسْتَمَدَّ", gloss: "“to seek help”")
        #expect(try contentHeight(request, .full) < contentHeight(word, .full) - 1)
        #expect(try abs(contentHeight(request, .full) - contentHeight(request, .compact)) < 1)
    }

    /// The spec card shows the root in the large tiles and the meaning card in the small
    /// ones. With no other text, the tiles' letters are the cards' only ink.
    @Test func theSpecCardsTilesAreTheLargeOnes() throws {
        let radicals = ["ظ", "ه", "ر"]
        let spec = try RenderedView(PromptCard(.spec(radicals: radicals, gloss: "", factsLabel: "", facts: []),
                                               size: .full)
            .frame(width: 360))
        let meaning = try RenderedView(PromptCard(.meaning(reading: "", radicals: radicals), size: .full)
            .frame(width: 360))
        #expect(spec.points(of: Midad.ink) > meaning.points(of: Midad.ink) * 2)
    }

    // MARK: The sign

    /// Every letter on the card is ink, in every layout and size: the sign is the answer.
    @Test func noLayoutDrawsTheSign() throws {
        let pills = [PromptPill("Form I", arabic: nil), PromptPill("present", arabic: "مُضَارِع")]
        let facts = [PromptFact("Form", english: "I", arabic: nil), PromptFact("Tense", english: "present", arabic: "مُضَارِع")]
        let layouts: [PromptCardContent] = [
            .word(text: "تَنْصُرُ", gloss: "“to help”"),
            .spec(radicals: ["ظ", "ه", "ر"], gloss: "“to appear”", factsLabel: "Write the word that is all of these",
                  facts: facts),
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

    // MARK: The spec card's facts

    @Test func aFactRowIsFortyHighWhileAskedAndThirtyTwoOnceGraded() {
        #expect(PromptCardSize.full.factRowMinHeight == 40)
        #expect(PromptCardSize.compact.factRowMinHeight == 32)
    }

    /// The label over the facts is drawn while the question is asked, and not once graded.
    @Test func theFactsLabelGoesOnceGraded() throws {
        let facts = [PromptFact("Form", english: "I", arabic: nil)]
        func card(_ label: String, _ size: PromptCardSize) throws -> RenderedView {
            try RenderedView(PromptCard(.spec(radicals: ["ظ", "ه", "ر"], gloss: "“to appear”", factsLabel: label,
                                              facts: facts), size: size).frame(width: 360))
        }
        #expect(try card("Write the word that is all of these", .full).difference(from: card("", .full)).area > 0)
        #expect(try card("Write the word that is all of these", .compact).difference(from: card("", .compact)).area
                == 0)
    }
}
