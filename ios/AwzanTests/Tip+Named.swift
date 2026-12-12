// A tip of the shipped book by its id, for tests that expect one.

@testable import SarfTips

extension Tip {
    /// The shipped tip with this id. A test naming a tip that is gone stops here.
    ///
    /// Used by: QuizCopyTests, QuizModelSheetTests, QuizModelWhyTests, ResultsMissTests,
    /// ResultsSaidTests, ConfusionPairsTests.
    static func named(_ id: String) -> Tip {
        guard let tip = TipBook.bundled.tips[id] else { preconditionFailure("the book has no tip \(id)") }
        return tip
    }
}
