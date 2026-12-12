// The tips an answer gets: one for each missed row that has one, in card order.

import SarfQuiz

extension Tip {
    /// Each missed row of an answer with its tip, in card order. A row with no
    /// tip is left out. Empty for a right answer.
    ///
    ///     يَكْتُبُوا answered marfūʿ, majhūl and هُمَا   →   one tip for each of the three rows that has one
    ///
    /// Used by: the answer sheet and the Explain card (QuizModel), Results' miss cards.
    public static func forEachMissedRow(of answer: Answer) -> [MissedRowTip] {
        Confusion.all(in: answer).compactMap { confusion in
            answering(confusion, in: answer.question).map { MissedRowTip(category: confusion.category, tip: $0) }
        }
    }

    /// The tip for one missed row of one question, or nil when it has none.
    ///
    ///     the Voice row of يُكْتِبُ, majhūl picked   →   voice-before-the-last-letter
    ///
    /// Used by: forEachMissedRow(of:); Stats' mistake cards (MistakeExample).
    public static func answering(_ confusion: Confusion, in question: Question) -> Tip? {
        let book = TipBook.bundled
        return book.tip(in: book.cell(for: TipMistake(confusion, in: question)), for: question.wordSpec)
    }
}

extension TipBook {
    /// The cell a mistake lands on, from the lookup of the row it was made in.
    ///
    /// Used by: Tip.answering(_:in:); TipWalkTests.
    func cell(for mistake: TipMistake) -> TipCell {
        switch mistake.category {
        case .form:        return formCell(for: mistake)
        case .tense:       return tenseCell(for: mistake)
        case .mood:        return irabCell(for: mistake)
        case .voice:       return voiceCell(for: mistake)
        case .doer:        return pronounCell(for: mistake)
        case .gender:      return genderCell(for: mistake)
        case .person:      return personCell(for: mistake)
        case .number:      return numberCell(for: mistake)
        case .derivedPick: return derivedPickCell(for: mistake)
        case .derivedKind: return derivedKindCell(for: mistake)
        case .derivedForm: return derivedFormCell(on: mistake.wordSpec)
        case .produce:     return produceCell(for: mistake)
        case .fromMeaning: return fromMeaningCell(for: mistake)
        }
    }
}
