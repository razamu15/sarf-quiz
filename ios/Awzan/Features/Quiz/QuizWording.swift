// The words the Quiz sections write that the glossary doesn't have, kept apart from
// the views so they can be tested without drawing anything.

import SarfQuiz

extension String {
    // CHOICE: the quiz quotes a meaning itself rather than calling Tables' wording, so
    // no screen reads another screen's file.
    // FUTURE FIX, one quoting rule: Tables' `quotedAsMeaning` quotes a meaning the same
    // way. The two belong in one file the screens share.

    /// A gloss or an English reading as a prompt card shows it, in curly quotation marks.
    ///
    ///     to help   →   “to help”
    ///
    /// Used by: QuizWordPrompt, QuizSpecPrompt, QuizMeaningPrompt,
    /// QuizDerivedRequestPrompt and QuizDerivedWordPrompt, for the line under the word.
    var quotedOnPromptCard: String { "“\(self)”" }
}

extension WordSpec {
    // CHOICE: the tiles are read off the word spec's root key, not off the Root looked
    // up in the lexicon. The key is the root's three letters joined, and a section
    // calls no service.

    /// The root's letters, one per tile, first letter first.
    ///
    ///     نصر   →   ن  ص  ر
    ///
    /// Used by: QuizSpecPrompt and QuizMeaningPrompt, for the root tiles.
    var rootLetters: [String] { rootKey.map(String.init) }
}
