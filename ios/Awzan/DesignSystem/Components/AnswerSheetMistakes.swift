// What the answer sheet's Mistakes tab holds: one mistake explained, or the whole word over a line for each.

/// The Mistakes tab of the answer sheet of a parse card with a missed row.
///
///     one       Voice · maʿrūf يَكْتُبُ beside majhūl يُكْتَبُ · its tip
///     several   Your answer makes … · The word is …
///               Form · Voice · Pronoun, a line each
///
/// Used by: AnswerSheet, which draws its two tabs when it is given one; QuizAnswerSheetSection,
/// which makes it; the gallery's AnswerSheetBenchSamples.
public struct AnswerSheetMistakes {
    /// The two tabs' names: `Mistakes (3)` and `Details`.
    public let mistakesTab: String
    public let detailsTab: String
    public let content: Content

    public enum Content {
        case one(rowName: String, contents: WhyCardContents, tip: TipLine?)
        /// `wholeWords` is nil when the picks make no word together, or the student has turned it off.
        case several(wholeWords: AnswerSheetWholeWords?, lines: [AnswerSheetMistakeLine])
    }

    public init(mistakesTab: String, detailsTab: String, content: Content) {
        self.mistakesTab = mistakesTab
        self.detailsTab = detailsTab
        self.content = content
    }
}

/// The word every pick makes together, beside the word on the card.
///
///     Your answer makes  يُنْصَرُونَ   ·   The word is  نَصَرَتْ
///
/// Used by: AnswerSheetMistakes; AnswerSheetMistakesPane, which draws it.
public struct AnswerSheetWholeWords {
    public let pickedHead: String
    public let rightHead: String
    public let words: WhyCardWords

    public init(pickedHead: String, rightHead: String, words: WhyCardWords) {
        self.pickedHead = pickedHead
        self.rightHead = rightHead
        self.words = words
    }
}

/// One missed row on a line of its own.
///
///     Pronoun           هِيَ (✓)    أَنْتَ (✓ missed)    ›
///     1 of 2 found      she         you (m)
///
/// Used by: AnswerSheetMistakes; AnswerSheetMistakeLineView, which draws it.
public struct AnswerSheetMistakeLine {
    /// The row's name: `Form`.
    public let name: String
    /// `1 of 2 found`; nil for a row with one right answer or none found.
    public let found: String?
    public let words: [AnswerSheetMistakeWord]
    /// What a tap anywhere on the line does, named for VoiceOver; nil for a row with nothing
    /// more to say, whose line takes no taps.
    public let open: AnswerSheetButton?

    public init(name: String, found: String?, words: [AnswerSheetMistakeWord], open: AnswerSheetButton?) {
        self.name = name
        self.found = found
        self.words = words
        self.open = open
    }
}

/// One word on a mistake's line: a pick or a right answer, with its verdict and its name.
///
///     wrong      يُنَاصِرُ      III
///     madeUp     يُدَالَى       III      a word made in a form the verb isn't listed in
///     right      يَنْصُرُ       I
///     missed     أَنْتَ         you (m)
///
/// Used by: AnswerSheetMistakeLine; AnswerSheetMistakeWordBox, which draws it.
public struct AnswerSheetMistakeWord: Equatable, Sendable {
    public enum Verdict: Equatable, Sendable {
        case wrong, madeUp, right, missed
    }

    public let verdict: Verdict
    /// The word with the letters that differ, or an answer's own Arabic name with none marked.
    public let word: WhyCardWord
    /// The answer's name under the word: `III`, `majhūl`.
    public let name: String

    public init(verdict: Verdict, word: WhyCardWord, name: String) {
        self.verdict = verdict
        self.word = word
        self.name = name
    }
}
