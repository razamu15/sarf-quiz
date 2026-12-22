// The Explain card of each missed row of a checked parse card: the picks against the right chips and the two words, or every right chip with its word, and the row's tip.

import SarfCore
import SarfQuiz
import SarfTips

extension QuizModel {
    // CHOICE: the services are handed in by the screen, as the Full table peek's model
    // is, since the model keeps the run and nothing else.
    /// The Explain card of each missed row of the checked parse card that has something to
    /// say: a tip, the word the one wrong pick would have made or why it makes none, or the
    /// right chips left out. Empty before Check, on a right card, and on any other kind of
    /// question.
    ///
    ///     يُكْتَبُ, maʿrūf picked   [voice: Voice · maʿrūf · majhūl · يَكْتُبُ beside يُكْتَبُ · the prefix tip]
    ///     تَنْصُرُ, she picked      [doer: Pronoun · she, picked, and you (m), missed, each with its word · the tip]
    ///
    /// Used by: the Quiz screen, for which rows get an Explain button, which mistakes open from the
    /// answer sheet, and the card one opens.
    func rowExplanations(lexicon: LexiconService, conjugation: ConjugationService) -> [ParseAxis: RowExplanation] {
        guard let answer = run.currentAnswer else { return [:] }
        var explanations: [ParseAxis: RowExplanation] = [:]
        for explanation in Self.rowExplanations(of: answer, doerRowName: doerRowName,
                                                lexicon: lexicon, conjugation: conjugation) {
            // A row with nothing to explain gets no button.
            if explanation.tip == nil, case .pickedAgainstRight(_, _, _, _, words: nil) = explanation.contents {
                continue
            }
            explanations[explanation.axis] = explanation
        }
        return explanations
    }

    /// The Explain card of every missed row of a parse answer, in card order, whether or
    /// not it has a tip or a word to show. Empty for a right answer and for any other kind
    /// of question.
    ///
    ///     تَنْصُرُ, past and she picked   [Tense card, Pronoun card]
    ///
    /// Used by: rowExplanations(lexicon:conjugation:); mistakes(lexicon:conjugation:); ResultsModel.explanations(of:lexicon:conjugation:),
    /// for a miss card's pop-up.
    static func rowExplanations(of answer: Answer, doerRowName: DoerRowName,
                                lexicon: LexiconService, conjugation: ConjugationService) -> [RowExplanation] {
        guard case .parse(let rows) = answer.question.response,
              case .parse(let judgements) = answer.given
        else { return [] }
        // The card's word was drawn from this lexicon, so its root is there.
        guard let root = lexicon.root(forKey: answer.question.wordSpec.rootKey) else {
            preconditionFailure("the card's root \(answer.question.wordSpec.rootKey) is in the lexicon it came from")
        }
        let tips = Tip.forEachMissedRow(of: answer)
        return judgements.filter { !$0.isCorrect }.map { judgement in
            guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                preconditionFailure("the answer judges a \(judgement.axis) row its card does not ask")
            }
            let tip = tips.first { $0.category == JudgementCategory(judgement.axis) }.map { QuizCopy.tipLine($0.tip) }
            let contents: WhyCardContents
            if let partlyFound = answer.partlyFoundRow(in: judgement.axis, root: root, conjugation: conjugation) {
                contents = .rightAnswers(found: QuizCopy.whyPartlyFound(partlyFound),
                                         answers: partlyFound.rightChips.map {
                                             WhyCardRightAnswer($0, cardWord: partlyFound.cardWord)
                                         })
            } else {
                let words = answer.wrongPickWords(in: judgement.axis, root: root, conjugation: conjugation)
                // Only the wrong picks: the column holds the word they make, and a right pick
                // beside them would read as wrong too.
                let wrongPicks = judgement.picked.filter { !row.correctKeys.contains($0) }
                contents = .pickedAgainstRight(
                    pickedHead: QuizCopy.whyPickedHead(words), picked: wrongPicks.map(Self.chipLabel),
                    rightHead: QuizCopy.whyRightHead(rightCount: row.correctKeys.count),
                    right: row.correctKeys.map(chipLabel), words: words.map(WhyCardWords.init))
            }
            return RowExplanation(
                axis: judgement.axis, rowName: judgement.axis.label(doerRowName: doerRowName),
                contents: contents, tip: tip,
                table: Self.whyCardTable(of: answer.question, row: row, judgement: judgement))
        }
    }
}
