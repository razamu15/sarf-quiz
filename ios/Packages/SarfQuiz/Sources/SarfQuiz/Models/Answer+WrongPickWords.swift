// What a missed parse row's one wrong pick makes of the card's word: the card's cell with that row changed, from the conjugation service.

import SarfCore

extension Answer {
    /// The card's word, and what one missed row's wrong pick makes of it: the card's cell
    /// with only this row changed to the chip picked, every other row as the card's word
    /// has it. A pick that makes no word says why.
    ///
    ///     يُكْتَبُ, Voice, maʿrūf picked        →   يَكْتُبُ beside يُكْتَبُ
    ///     يَكْتُبُ, Iʿrāb, manṣūb picked        →   لَنْ يَكْتُبَ beside يَكْتُبُ
    ///     يَكْتُبُ, Iʿrāb, mabnī picked         →   no word, presentIsMurab
    ///
    /// Nil when the row was right, and when its picks hold more or fewer than one wrong
    /// chip: two wrong chips make two words, and none means a right chip was left out.
    ///
    /// `root` is the card's root, looked up by its key.
    ///
    /// Used by: the Quiz screen's Why? card, for each missed row.
    public func wrongPickWords(in axis: ParseAxis, root: Root, conjugation: ConjugationService) -> WrongPickWords? {
        precondition(root.key == question.wordSpec.rootKey,
                     "the root \(root.key) is not the card's, \(question.wordSpec.rootKey)")
        guard case .parse(let rows) = question.response, case .parse(let judgements) = given else {
            preconditionFailure("only a parse card's rows have a pick to change, not a \(question.category) question's")
        }
        guard let row = rows.first(where: { $0.axis == axis }),
              let judgement = judgements.first(where: { $0.axis == axis })
        else { preconditionFailure("the card asks no \(axis) row") }
        if judgement.isCorrect { return nil }
        let wrongPicks = judgement.picked.filter { !row.correctKeys.contains($0) }
        guard wrongPicks.count == 1, let wrongPick = wrongPicks.first else { return nil }
        guard case .chartCell(let shape, let slot) = question.wordSpec.position else {
            preconditionFailure("a parse card's word sits in a chart cell")
        }
        return WrongPickWords(
            pickedWord: .picking(wrongPick, inPlaceOf: question.feedback.word, form: question.wordSpec.form,
                                 shape: shape, slot: slot, root: root, conjugation: conjugation),
            cardWord: question.feedback.word,
            cardWordAfter: Self.particle(beforeAWordRightFor: row.correctKeys))
    }

    // CHOICE: a word right for two states, يَكْتُبُوا (manṣūb and majzūm), is shown bare,
    // since either particle alone would say it is only one of them.
    /// The particle the card's word is read behind when a row's one right answer is
    /// manṣūb or majzūm. Nil for any other answer, so for every row but Iʿrāb.
    ///
    ///     [manṣūb]   لَنْ      [marfūʿ], [manṣūb, majzūm], [majhūl]   nil
    ///
    /// Used by: wrongPickWords(in:root:conjugation:).
    private static func particle(beforeAWordRightFor correctKeys: [OptionKey]) -> GoverningParticle? {
        switch correctKeys {
        case [.irabState(.nasb)]: return MeaningService.particle(forcing: .nasb)
        case [.irabState(.jazm)]: return MeaningService.particle(forcing: .jazm)
        default:                  return nil
        }
    }
}
