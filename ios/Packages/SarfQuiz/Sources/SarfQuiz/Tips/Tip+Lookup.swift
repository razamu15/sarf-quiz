// The tips an answer gets: each missed row looks up its own table, and its cell names a tip or none.

extension Tip {
    /// Each missed row of an answer with its tip, in card order. A row whose
    /// cell is none, or not written, is left out. None for a right answer.
    ///
    ///     يَكْتُبُوا answered marfūʿ, majhūl and هُمَا   →   one tip for each of the three rows that has one
    ///
    /// Used by: TipLookupTests, VoiceTipsTests; written for the answer sheet,
    /// History's question screen and Results' miss cards.
    public static func forEachMissedRow(of answer: Answer) -> [MissedRowTip] {
        forEachMissedRow(of: answer, lookingUp: cell(for:))
    }

    /// The tip for one missed row of one question, or nil when its cell is none
    /// or not written.
    ///
    ///     the Voice row of يُكْتِبُ, majhūl picked   →   voice-before-the-last-letter
    ///
    /// Used by: TipLookupTests, VoiceTipsTests; written for the Stats mistake
    /// cards, for a mistake's tip.
    public static func answering(_ confusion: Confusion, in question: Question) -> Tip? {
        answering(confusion, in: question, lookingUp: cell(for:))
    }

    // CHOICE: the lookup is a parameter, so the order and the skipping are tested
    // apart from what each row's table holds.
    /// forEachMissedRow(of:), with the cells read from `lookUp`.
    ///
    /// Used by: forEachMissedRow(of:); TipLookupTests.
    static func forEachMissedRow(of answer: Answer, lookingUp lookUp: (TipMistake) -> TipCell?) -> [MissedRowTip] {
        Confusion.all(in: answer).compactMap { confusion in
            guard let tip = answering(confusion, in: answer.question, lookingUp: lookUp) else { return nil }
            return MissedRowTip(category: confusion.category, tip: tip)
        }
    }

    /// answering(_:in:), with the cell read from `lookUp`.
    ///
    /// Used by: answering(_:in:), forEachMissedRow(of:lookingUp:).
    static func answering(_ confusion: Confusion, in question: Question,
                          lookingUp lookUp: (TipMistake) -> TipCell?) -> Tip? {
        // A hole shows no tip; the cell check fails on one before it ships.
        lookUp(TipMistake(confusion, in: question))?.tip(for: question.wordSpec.slot)
    }

    /// The cell of the missed row's own table that this mistake lands on. Nil
    /// when the table has no cell written for the word: a hole.
    ///
    ///     the Voice row of قِيلَ, maʿrūf picked   →   VoiceTips: tip(voiceHollowFirstVowel) for هُوَ
    ///
    /// Used by: forEachMissedRow(of:), answering(_:in:); TipLookupTests.
    static func cell(for mistake: TipMistake) -> TipCell? {
        switch mistake.category {
        case .form:        return FormTips.cell(for: mistake)
        case .tense:       return TenseTips.cell(for: mistake)
        case .mood:        return IrabTips.cell(for: mistake)
        case .voice:       return VoiceTips.cell(for: mistake)
        case .doer:        return DoerTips.cell(for: mistake)
        case .gender:      return GenderTips.cell(for: mistake)
        case .person:      return PersonTips.cell(for: mistake)
        case .number:      return NumberTips.cell(for: mistake)
        case .derivedPick: return DerivedPickTips.cell(for: mistake)
        case .derivedKind: return DerivedKindTips.cell(for: mistake)
        case .derivedForm: return DerivedFormTips.cell(for: mistake)
        case .produce:     return ProduceTips.cell(for: mistake)
        case .fromMeaning: return FromMeaningTips.cell(for: mistake)
        }
    }
}
