// A tip of the shipped book by its id, for tests that expect one.

@testable import SarfTips

extension Tip {
    /// The shipped tip with this id. An id the book no longer has gives a tip equal to
    /// none of the book's, so only the check naming it fails.
    ///
    /// Used by: QuizCopyTests, QuizModelSheetTests, QuizModelWhyTests, ResultsMissTests,
    /// ResultsSaidTests, ConfusionPairsTests.
    static func named(_ id: String) -> Tip {
        TipBook.bundled.tips[id] ?? Tip(id: id, english: "The book has no such tip.", arabicExample: nil)
    }
}
