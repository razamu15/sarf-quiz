// The quotations Home shows: the app's bundled quotes.json decodes to every one, each with a known kind.

import Testing
@testable import Awzan

@MainActor
@Suite("Home's quotes")
struct HomeQuoteTests {
    /// The file holds 14, as the prototype's does, and each has its four fields.
    @Test func theBundledFileHoldsEveryQuotation() {
        #expect(HomeQuote.bundled.count == 14)
        for quote in HomeQuote.bundled {
            #expect(!quote.arabic.isEmpty && !quote.translation.isEmpty && !quote.source.isEmpty, "\(quote)")
        }
    }

    /// The first, read field by field through the file's short keys.
    @Test func theFirstIsTaHa() throws {
        let first = try #require(HomeQuote.bundled.first)
        #expect(first == HomeQuote(sourceKind: .quran, arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا",
                                   translation: "And say: My Lord, increase me in knowledge.",
                                   source: "Sūrat Ṭāhā 20:114"))
    }

    /// Every kind the file uses is one the app names, and the file uses all four.
    @Test func everyKindIsUsed() {
        #expect(Set(HomeQuote.bundled.map(\.sourceKind)) == Set(HomeQuote.SourceKind.allCases))
    }

    /// The kinds' stored names, as the file writes them.
    @Test func theKindsStoredNames() {
        #expect(HomeQuote.SourceKind.allCases.map(\.rawValue) == ["quran", "hadith", "athar", "scholar"])
    }
}
