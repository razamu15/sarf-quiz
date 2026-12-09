// A meaning in curly quotation marks, as every screen quotes one.

extension String {
    /// A gloss or an English reading as the screens show it, in curly quotation marks.
    ///
    ///     to help                 →   “to help”
    ///     she helps / will help   →   “she helps / will help”
    ///
    /// Used by: the Quiz prompts, for the line under the word; the answer sheet,
    /// History and Results, for each reading; Tables' quotedAsMeanings;
    /// QuotedAsMeaningTests.
    var quotedAsMeaning: String { "“\(self)”" }
}
