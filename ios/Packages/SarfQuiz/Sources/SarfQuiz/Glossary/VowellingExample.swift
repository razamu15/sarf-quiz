// A word written with every ḥaraka beside the same letters bare, as the hint of a typed question shows them.

/// A word with every ḥaraka, and the same letters with none. The hint ticks the first and
/// crosses the second.
///
///     دَرَسَ ✓   درس ✗
///
/// Used by: Question.hintExample, which picks one; QuizModel.Ask, which carries it to the
/// hint under the card; QuestionHintExampleTests.
public struct VowellingExample: Hashable, Sendable {
    /// The word with every ḥaraka: `دَرَسَ`.
    public let vowelled: String
    /// The same letters with none: `درس`.
    public let bare: String

    /// he studied, the example most questions get.
    public static let darasa = VowellingExample(vowelled: "دَرَسَ", bare: "درس")
    /// he went, for a question on د ر س, whose answer could be دَرَسَ itself.
    public static let dhahaba = VowellingExample(vowelled: "ذَهَبَ", bare: "ذهب")
}
