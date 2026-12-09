// The word spec every test makes its words with: a real verb of the bundled lexicon.

import SarfCore
import SarfQuiz
import Testing

/// Makes a `WordSpec` from a root of the bundled lexicon, so the root, form and verb type
/// are a real verb's. The lexicon is loaded once and shared by every test.
///
/// Used by: QuizWordingTests, QuizSpecPromptTests, QuizMeaningPromptTests,
/// QuizDerivedRequestPromptTests, QuizPromptSectionTests, QuizPeekModelTests,
/// SavedVerdictTests, QuizModelQuestions, ResultsAnswers, HistoryContainer, SampleAnswers,
/// SampleWords, StatsSampleAnswers.
enum LexiconWordSpecs {
    private static let bundled = Result { try LexiconService.load() }

    /// A word of a root in the bundled lexicon, or the test fails.
    ///
    ///     try LexiconWordSpecs.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
    ///
    /// Used by: the files listed on the type.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) throws -> WordSpec {
        let root = try #require(try bundled.get().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return WordSpec(root: root, form: form, position: position)
    }
}
