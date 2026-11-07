// The words the Quiz prompt tests are about, on roots of the bundled lexicon.

import SarfCore
import SarfQuiz
import Testing

/// Word specs for the prompt tests, made from the real lexicon so the root, form and
/// verb type are a real verb's.
///
/// Used by: QuizWordingTests, QuizSpecPromptTests, QuizMeaningPromptTests,
/// QuizDerivedRequestPromptTests and QuizPromptSectionTests.
enum QuizPromptWords {
    // FUTURE FIX, one test word-spec maker: HistoryContainer.wordSpec does the same for
    // the history tests. One file the tests share should hold it. QuizPromptPreview has
    // a third copy for the previews, which stops where these fail the test.

    /// A word of a root in the bundled lexicon, or the test fails.
    ///
    ///     try QuizPromptWords.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
    ///
    /// Used by: QuizWordingTests, QuizSpecPromptTests, QuizMeaningPromptTests,
    /// QuizDerivedRequestPromptTests and QuizPromptSectionTests.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) throws -> WordSpec {
        let root = try #require(try LexiconService.load().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return WordSpec(root: root, form: form, position: position)
    }
}
