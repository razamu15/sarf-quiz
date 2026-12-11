// The word a missed parse row's one wrong pick would have made: the card's cell with that row changed, from the conjugation service.

import SarfCore

extension Answer {
    /// The word one missed row's pick would have made, beside the card's word: the
    /// card's cell with only this row changed to the chip picked, every other row as
    /// the card's word has it. Nil when there is no one honest word to show.
    ///
    ///     يُكْتَبُ, Voice, maʿrūf picked        →   يَكْتُبُ beside يُكْتَبُ
    ///     يَكْتُبُ, Iʿrāb, manṣūb picked        →   يَكْتُبَ beside يَكْتُبُ
    ///     يَكْتُبُ, Iʿrāb, mabnī picked         →   nil, mabnī has no chart
    ///
    /// Nil too when the row was right, when its picks hold more or fewer than one
    /// wrong chip, when the changed cell has no chart or no word, and when the word
    /// is spelt like the card's.
    ///
    /// `root` is the card's root, looked up by its key.
    ///
    /// Used by: the Quiz screen's Why? card, for each missed row.
    public func pickedWordPair(in axis: ParseAxis, root: Root, conjugation: ConjugationService) -> PickedWordPair? {
        precondition(root.key == question.wordSpec.rootKey,
                     "the root \(root.key) is not the card's, \(question.wordSpec.rootKey)")
        guard case .parse(let rows) = question.response, case .parse(let judgements) = given else {
            preconditionFailure("only a parse card's rows have a pick to change, not a \(question.category) question's")
        }
        guard let row = rows.first(where: { $0.axis == axis }),
              let judgement = judgements.first(where: { $0.axis == axis })
        else { preconditionFailure("the card asks no \(axis) row") }
        if judgement.isCorrect { return nil }
        // Two wrong chips make two words; none means a right chip was left out.
        let wrongPicks = judgement.picked.filter { !row.correctKeys.contains($0) }
        guard wrongPicks.count == 1, let wrongPick = wrongPicks.first else { return nil }
        guard case .chartCell(let shape, let slot) = question.wordSpec.position else {
            preconditionFailure("a parse card's word sits in a chart cell")
        }
        return PickedWordPair(picking: wrongPick, inPlaceOf: question.feedback.word, form: question.wordSpec.form,
                              shape: shape, slot: slot, root: root, conjugation: conjugation)
    }
}
