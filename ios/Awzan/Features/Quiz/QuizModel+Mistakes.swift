// What the answer sheet's Mistakes tab says: the one missed row explained, or the whole word the picks make over a line for each missed row.

import SarfCore
import SarfQuiz

extension QuizModel {
    /// The Mistakes tab of a checked parse card with a missed row. Nil before Check, after a
    /// right answer, and on any other kind of question, which has no rows.
    ///
    ///     تَنْصُرُ, Form III and majhūl picked   تُنَاصَرُ beside تَنْصُرُ · Form · Voice
    ///     تَنْصُرُ, she alone picked             the Pronoun row's card, and no whole word
    ///
    /// Used by: the Quiz screen, for its answer sheet; QuizModelMistakesTests.
    func mistakes(lexicon: LexiconService, conjugation: ConjugationService) -> Mistakes? {
        guard let answer = run.currentAnswer else { return nil }
        let explanations = Self.rowExplanations(of: answer, doerRowName: doerRowName,
                                                lexicon: lexicon, conjugation: conjugation)
        guard let first = explanations.first else { return nil }
        if explanations.count == 1 { return .one(first) }
        guard let root = lexicon.root(forKey: answer.question.wordSpec.rootKey) else {
            preconditionFailure("the card's root \(answer.question.wordSpec.rootKey) is in the lexicon it came from")
        }
        guard case .parse(let rows) = answerArea else {
            preconditionFailure("an answer with missed rows is a parse card's")
        }
        return .several(
            wholeWords: answer.wholeAnswerWords(root: root, conjugation: conjugation).map(WhyCardWords.init),
            lines: explanations.map { explanation in
                MistakeLine(explanation: explanation,
                            found: rows.first { $0.axis == explanation.axis }?.foundCount,
                            words: Self.mistakeWords(of: explanation.contents))
            })
    }

    /// The Mistakes tab's two shapes.
    ///
    /// Used by: mistakes(lexicon:conjugation:); QuizAnswerSheetSection, which words them.
    enum Mistakes: Equatable {
        /// One missed row, explained in place.
        case one(RowExplanation)
        /// Several: the word every pick makes together, nil when they make none, and a line for
        /// each row.
        case several(wholeWords: WhyCardWords?, lines: [MistakeLine])

        /// How many rows were missed.
        ///
        /// Used by: QuizAnswerSheetSection, for the tab and the button that opens the sheet.
        var count: Int {
            switch self {
            case .one:                   1
            case .several(_, let lines): lines.count
            }
        }
    }

    /// One missed row's line.
    ///
    ///     Pronoun · 1 of 2 found · هِيَ she ✓ · أَنْتَ you (m) ✓ missed
    ///
    /// Used by: Mistakes.several; QuizAnswerSheetSection.
    struct MistakeLine: Equatable {
        let explanation: RowExplanation
        /// `1 of 2 found`; nil for a row with one right answer or none found.
        let found: String?
        let words: [AnswerSheetMistakeWord]
    }

    /// The words on a missed row's line, the picks first.
    ///
    ///     maʿrūf picked for يُكْتَبُ     يَكْتُبُ maʿrūf ✕ · يُكْتَبُ majhūl ✓
    ///     past picked for a command    مَاضٍ past ✕ · أَمْر command ✓: the pick makes no word, so
    ///                                  both sides show the answers' own names
    ///     she alone for تَنْصُرُ         هِيَ she ✓ · أَنْتَ you (m) ✓ missed
    ///
    /// Used by: mistakes(lexicon:conjugation:); QuizModelMistakesTests.
    static func mistakeWords(of contents: WhyCardContents) -> [AnswerSheetMistakeWord] {
        switch contents {
        case .pickedAgainstRight(_, let picked, _, let right, let words):
            let ownNames = picked.map { ownName(of: $0, verdict: .wrong) } + right.map { ownName(of: $0, verdict: .right) }
            // Two wrong picks in the row have no one word.
            guard let words else { return ownNames }
            let rightWord = AnswerSheetMistakeWord(verdict: .right, word: words.right, name: names(of: right))
            switch words.picked {
            case .made(let word):
                return [AnswerSheetMistakeWord(verdict: .wrong, word: word, name: names(of: picked)), rightWord]
            case .wouldBe(let word, note: _):
                return [AnswerSheetMistakeWord(verdict: .madeUp, word: word, name: names(of: picked)), rightWord]
            case .noWord:
                return ownNames
            }
        case .rightAnswers(_, let answers):
            return answers.map { answer in
                // A pronoun names its answer better than the card's word, which is the same for all.
                let word = answer.pronoun.map { WhyCardWord(particle: nil, word: $0, differingLetters: []) }
                    ?? WhyCardWord(particle: answer.particle, word: answer.word, differingLetters: [])
                return AnswerSheetMistakeWord(verdict: answer.isPicked ? .right : .missed, word: word, name: answer.name)
            }
        }
    }

    /// Several answers' names on one line: `she, you (m)`.
    ///
    /// Used by: mistakeWords(of:).
    private static func names(of labels: [ChipLabel]) -> String {
        labels.map(latinName(of:)).joined(separator: ", ")
    }

    /// An answer by its own Arabic name, for a pick that makes no word: مَاضٍ over `past`.
    ///
    /// Used by: mistakeWords(of:).
    private static func ownName(of label: ChipLabel, verdict: AnswerSheetMistakeWord.Verdict) -> AnswerSheetMistakeWord {
        guard let arabic = label.arabic else { preconditionFailure("a parse chip has an Arabic name, \(label) has none") }
        return AnswerSheetMistakeWord(verdict: verdict, word: WhyCardWord(particle: nil, word: arabic, differingLetters: []),
                                      name: latinName(of: label))
    }

    /// Used by: names(of:); ownName(of:verdict:).
    private static func latinName(of label: ChipLabel) -> String {
        guard let name = label.numeral ?? label.english else {
            preconditionFailure("a parse chip has a numeral or an English name, \(label) has neither")
        }
        return name
    }
}
