// A meaning in curly quotation marks, as every screen quotes one.

import Testing
@testable import Awzan

struct QuotedAsMeaningTests {
    /// Curly marks, open and close, with nothing added inside them.
    @Test func aMeaningIsInCurlyQuotationMarks() {
        #expect("to help".quotedAsMeaning == "\u{201C}to help\u{201D}")
        #expect("they two (m) did not teach".quotedAsMeaning == "“they two (m) did not teach”")
        #expect("she helps / will help".quotedAsMeaning == "\u{201C}she helps / will help\u{201D}")
        #expect("to copy; to subscribe".quotedAsMeaning == "“to copy; to subscribe”")
    }

    /// An empty meaning gives the two marks alone.
    @Test func anEmptyMeaningIsTwoMarks() {
        #expect("".quotedAsMeaning == "“”")
    }
}
