// The one word a wrong parse card's picks make together, beside the card's word, from the conjugation service.

import SarfCore

extension Answer {
    /// The word every row's pick makes together, and the card's word: the card's cell with
    /// every wrong pick changed at once.
    ///
    ///     تَنْصُرُ, Form III and majhūl picked          →   تُنَاصَرُ beside تَنْصُرُ
    ///     تَنْصُرُ, Form III, majhūl and manṣūb picked   →   لَنْ تُنَاصَرَ beside تَنْصُرُ
    ///     تَنْصُرُ, past and manṣūb picked              →   nil: a past has no iʿrāb
    ///
    /// Nil when the picks make no one word: they can't go together, a row has two wrong
    /// picks, the word is spelt like the card's, or the engine doesn't write it. Nil too for
    /// a right answer and for any other kind of question.
    ///
    /// `root` is the card's root, looked up by its key.
    ///
    /// Used by: the Quiz screen's answer sheet, over its list of mistakes.
    public func wholeAnswerWords(root: Root, conjugation: ConjugationService) -> WrongPickWords? {
        precondition(root.key == question.wordSpec.rootKey,
                     "the root \(root.key) is not the card's, \(question.wordSpec.rootKey)")
        guard !isCorrect, case .parse(let rows) = question.response, case .parse(let judgements) = given
        else { return nil }
        guard case .chartCell(let shape, let slot) = question.wordSpec.position else {
            preconditionFailure("a parse card's word sits in a chart cell")
        }
        var picks = PickedCell(form: question.wordSpec.form, drawn: ChartCell(shape: shape, slot: slot))
        for row in rows {
            guard let judgement = judgements.first(where: { $0.axis == row.axis }) else {
                preconditionFailure("the answer has no verdict for its \(row.axis) row")
            }
            let wrongPicks = judgement.picked.filter { !row.correctKeys.contains($0) }
            // Two wrong picks in one row make two words, not one.
            guard wrongPicks.count <= 1 else { return nil }
            if let wrongPick = wrongPicks.first {
                picks.change(to: wrongPick, isWrong: true)
            } else if let rightPick = picks.rightPickElsewhere(among: judgement.picked, in: row) {
                picks.change(to: rightPick, isWrong: false)
            }
        }
        guard let cell = picks.cell else { return nil }
        let pickedWord = PickedWord.inCell(cell, form: picks.form, after: picks.particle,
                                           inPlaceOf: question.feedback.word, root: root, conjugation: conjugation)
        switch pickedWord {
        case .word, .asIfInUnlistedForm: break
        case .noWord:                    return nil
        }
        return WrongPickWords(pickedWord: pickedWord, cardWord: question.feedback.word,
                              cardWordAfter: picks.wrongState == nil ? nil : cardWordParticle(on: rows))
    }

    /// The particle the card's word is read behind, from its Iʿrāb row.
    ///
    /// Used by: wholeAnswerWords(root:conjugation:), when that row was missed.
    private func cardWordParticle(on rows: [AxisRow]) -> GoverningParticle? {
        rows.first { $0.axis == .mood }.flatMap { Self.particle(beforeAWordRightFor: $0.correctKeys) }
    }
}
