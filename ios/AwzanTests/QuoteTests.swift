// What a quote draws: the Arabic, then its translation between curly quotation marks, then the source's kind and the source, centred, with no box.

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

    /// The quote draws its translation between curly marks. With no words between them,
    /// a run of spaces pushes the two marks apart, so where the two drawings differ is
    /// the marks: one well left of the middle and one well right, under the Arabic and
    /// over the source. How much differs is what the same two drawings of the curly marks
    /// alone differ by, within half the gap to the straight marks'.
    ///
    /// CHOICE: the marks are judged by how much ink they draw, against the same marks drawn
    /// here curly and straight, not pixel by pixel, since the quote sets them among its other
    /// lines. Within half the gap, not only nearer, so other marks (« ») fail too. Ink can't
    /// tell a mark's direction, so a reversed pair (” “) passes.
    @Test func theTranslationIsBetweenCurlyQuotationMarks() throws {
        #expect(Quote.quotation("And say: My Lord, increase me in knowledge.")
                == "\u{201C}And say: My Lord, increase me in knowledge.\u{201D}")
        func quote(arabic: String = "عِلْمًا", translation: String = "",
                   source: String = "Sūrat Ṭāhā 20:114") throws -> RenderedView {
            try RenderedView(Quote(arabic: arabic, translation: translation, sourceKind: "Qurʾān", source: source)
                .frame(width: 360))
        }
        let spaces = String(repeating: " ", count: 8)
        let drawn = try quote()
        let marksDrawn = try drawn.difference(from: quote(translation: spaces))
        let marks = try #require(marksDrawn.bounds, "no marks drawn")
        let arabic = try #require(drawn.difference(from: quote(arabic: "زِدْنِي")).bounds)
        let source = try #require(drawn.difference(from: quote(source: "Sūrat Ṭāhā 20:115")).bounds)
        // Eight spaces push each mark about 15pt further out than it is with none.
        #expect(marks.minX < 180 - 12 && marks.maxX > 180 + 12, "\(marks)")
        #expect(arabic.maxY < marks.minY && marks.maxY < source.minY, "\(arabic) \(marks) \(source)")

        // The same two drawings of a pair of marks alone, in the translation's style.
        func pair(_ open: String, _ close: String) throws -> CGFloat {
            func line(_ between: String) throws -> RenderedView {
                try RenderedView(Text("\(open)\(between)\(close)".bidiIsolated).typeStyle(.reading)
                    .foregroundStyle(Midad.inkMuted).frame(width: 360))
            }
            return try line("").difference(from: line(spaces)).area
        }
        // The curly pair differs by about 74 square points, the straight pair by 65.
        let (curly, straight) = (try pair("\u{201C}", "\u{201D}"), try pair("\"", "\""))
        #expect(abs(marksDrawn.area - curly) < abs(curly - straight) / 2,
                "the quote's marks \(marksDrawn.area), curly \(curly), straight \(straight)")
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

    /// The Arabic, then the translation, then the source line, top to bottom.
    @Test func itsLinesReadArabicTranslationThenSource() throws {
        func quote(arabic: String = "عِلْمًا", translation: String = "knowledge",
                   source: String = "Sūrat Ṭāhā 20:114") throws -> RenderedView {
            try RenderedView(Quote(arabic: arabic, translation: translation, sourceKind: "Qurʾān", source: source)
                .frame(width: 360))
        }
        let drawn = try quote()
        let arabic = try #require(drawn.difference(from: quote(arabic: "زِدْنِي")).bounds)
        let translation = try #require(drawn.difference(from: quote(translation: "wisdom")).bounds)
        let source = try #require(drawn.difference(from: quote(source: "Sūrat Ṭāhā 20:115")).bounds)
        #expect(arabic.maxY < translation.minY, "\(arabic) \(translation)")
        #expect(translation.maxY < source.minY, "\(translation) \(source)")
    }

    /// The source is drawn in muted ink after its kind. With no Arabic and no
    /// translation, the kind is the only ink, and the source reaches past it on the right.
    @Test func theSourceIsDrawnAfterItsKind() throws {
        func cite(_ source: String) throws -> RenderedView {
            try RenderedView(Quote(arabic: "", translation: "", sourceKind: "Qurʾān", source: source)
                .frame(width: 360))
        }
        let cited = try cite("Sūrat Ṭāhā 20:114")
        let sourceInk = cited.area(of: Midad.inkMuted) - (try cite("")).area(of: Midad.inkMuted)
        // About 200 square points of muted words.
        #expect(sourceInk > 100, "\(sourceInk)")
        let kind = try #require(cited.bounds(of: Midad.ink))
        // The muted ink is the source and its dot, and the translation's two marks above.
        let muted = try #require(cited.bounds(of: Midad.inkMuted))
        #expect(kind.minX < muted.minX && kind.maxX < muted.maxX, "\(kind) \(muted)")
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
