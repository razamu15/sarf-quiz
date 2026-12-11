// One labelled line under the answer sheet's word: its root, its verb, or its root's Form I verb.

/// One labelled line of where the sheet's word comes from, as the caller words it: a
/// name, and a value that is the root's letters or a sentence with Arabic in it.
///
///     Root      ق د م
///     Verb      قَدَّمَ يُقَدِّمُ · Form II
///     Form I    قَدُمَ يَقْدُمُ · “to be old / ancient”
///
/// Used by: AnswerSheetFacts, which holds them; AnswerSheetSourceList, which draws them;
/// QuizModel.answerSheetFacts(of:doerRowName:), which makes them; AnswerSheetTests.
public struct AnswerSheetSourceLine: Equatable, Sendable {
    /// What the line is: `Root`.
    public let label: String
    public let value: Value

    /// What a line holds.
    public enum Value: Equatable, Sendable {
        /// A root's letters, first letter first, drawn as separate tiles: ق د م.
        case rootLetters([String])
        /// A sentence with its Arabic runs in it: قَدَّمَ يُقَدِّمُ · Form II.
        case text(String)
    }

    public init(_ label: String, _ value: Value) {
        self.label = label
        self.value = value
    }
}
