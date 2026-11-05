// What a quote draws: its translation, between quotation marks, centred type, and no box.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct QuoteTests {
    private var quote: some View {
        Quote(arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا",
              translation: "And say: My Lord, increase me in knowledge.",
              sourceKind: "Qurʾān", source: "Sūrat Ṭāhā 20:114")
            .frame(width: 360)
    }

    @Test func theTranslationIsBetweenCurlyQuotationMarks() {
        #expect(Quote.quotation("And say: My Lord, increase me in knowledge.")
                == "\u{201C}And say: My Lord, increase me in knowledge.\u{201D}")
    }

    /// The translation is drawn in muted ink; an empty one leaves only its two marks.
    @Test func theTranslationIsDrawn() throws {
        func quote(translation: String) throws -> RenderedView {
            try RenderedView(Quote(arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا", translation: translation,
                                   sourceKind: "Qurʾān", source: "Sūrat Ṭāhā 20:114")
                .frame(width: 360))
        }
        let words = try quote(translation: "And say: My Lord, increase me in knowledge.").area(of: Midad.inkMuted)
            - quote(translation: "").area(of: Midad.inkMuted)
        // About 575 square points of words; the two marks alone are a few.
        #expect(words > 250, "\(words)")
    }

    /// Type alone: no border in `line` and no `raised` card under it.
    @Test func aQuoteDrawsNoBox() throws {
        let drawn = try RenderedView(quote)
        #expect(!drawn.contains(Midad.line, tolerance: 1))
        #expect(!drawn.contains(Midad.raised, tolerance: 2))
    }

    /// The Arabic, the only ink when the source has no kind, sits in the middle of the width.
    @Test func itsLinesAreCentred() throws {
        let drawn = try RenderedView(
            Quote(arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا", translation: "And say: My Lord, increase me in knowledge.",
                  sourceKind: "", source: "Sūrat Ṭāhā 20:114")
                .frame(width: 360)
        )
        let ink = try #require(drawn.bounds(of: Midad.ink))
        #expect(abs(ink.midX - 180) < 3, "\(ink)")
    }

    /// The source's kind is in ink; without it the source line has no ink at all.
    @Test func theSourcesKindIsInInk() throws {
        func cite(_ sourceKind: String) -> some View {
            Quote(arabic: "عِلْمًا", translation: "knowledge", sourceKind: sourceKind, source: "Sūrat Ṭāhā 20:114")
                .frame(width: 360)
        }
        let withKind = try RenderedView(cite("Qurʾān"))
        let withoutKind = try RenderedView(cite(""))
        #expect(withKind.area(of: Midad.ink) - withoutKind.area(of: Midad.ink) > 10)
    }
}
