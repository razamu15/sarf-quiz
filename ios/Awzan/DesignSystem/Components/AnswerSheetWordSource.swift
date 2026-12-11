// Where the answer sheet's word comes from: its root, its verb, and a short note on the verb.

/// Where the sheet's word comes from, as the caller words it. A part the word has none
/// of is `nil`.
///
///     rootLetters   ق د م
///     verb          قَدَّمَ يُقَدِّمُ
///     verbNote      Form II            (Form I · bāb نَصَرَ يَنْصُرُ, for a Form I verb)
///
/// Used by: AnswerSheetFacts, which holds it; AnswerSheetWordBlock, which draws it;
/// QuizModel.answerSheetFacts(of:doerRowName:), which makes it; AnswerSheetTests.
public struct AnswerSheetWordSource: Equatable, Sendable {
    /// What VoiceOver calls the root's tiles: `Root`.
    public let rootName: String
    /// The root's letters, first letter first, drawn as separate tiles.
    public let rootLetters: [String]?
    /// What VoiceOver calls the verb: `Verb`.
    public let verbName: String
    /// The verb, in Arabic only.
    public let verb: String?
    /// A small line under the verb, with its Arabic runs in it.
    public let verbNote: String?

    public init(rootName: String, rootLetters: [String]?, verbName: String, verb: String?, verbNote: String?) {
        self.rootName = rootName
        self.rootLetters = rootLetters
        self.verbName = verbName
        self.verb = verb
        self.verbNote = verbNote
    }
}
