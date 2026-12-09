// The Why? card of each missed row of a checked parse card: the picks against the right chips, the two words, and the row's tip.

import SarfCore
import SarfQuiz

extension QuizModel {
    // CHOICE: the services are handed in by the screen, as the Full table peek's model
    // is, since the model keeps the run and nothing else.
    /// The Why? card of each missed row of the checked parse card that has something to
    /// say: a tip, or a word the one wrong pick would have made. Empty before Check, on a
    /// right card, and on any other kind of question.
    ///
    ///     يُكْتَبُ, maʿrūf picked   [voice: Voice · maʿrūf · majhūl · يَكْتُبُ beside يُكْتَبُ · the prefix tip]
    ///
    /// Used by: the Quiz screen, for which rows get a Why? button and the card one opens.
    func rowExplanations(lexicon: LexiconService, conjugation: ConjugationService) -> [ParseAxis: RowExplanation] {
        guard let answer = run.currentAnswer,
              case .parse(let rows) = answer.question.response,
              case .parse(let judgements) = answer.given
        else { return [:] }
        // The card's word was drawn from this lexicon, so its root is there.
        guard let root = lexicon.root(forKey: answer.question.wordSpec.rootKey) else {
            preconditionFailure("the card's root \(answer.question.wordSpec.rootKey) is in the lexicon it came from")
        }
        let tips = Tip.forEachMissedRow(of: answer)
        var explanations: [ParseAxis: RowExplanation] = [:]
        for judgement in judgements where !judgement.isCorrect {
            guard let row = rows.first(where: { $0.axis == judgement.axis }) else {
                preconditionFailure("the answer judges a \(judgement.axis) row its card does not ask")
            }
            let tip = tips.first { $0.category == JudgementCategory(judgement.axis) }.map { QuizCopy.tipLine($0.tip) }
            let words = answer.pickedWordPair(in: judgement.axis, root: root, conjugation: conjugation).map {
                WhyCardWordPair(picked: $0.pickedWord, pickedLetters: $0.pickedWordDiffering,
                                right: $0.cardWord, rightLetters: $0.cardWordDiffering)
            }
            // A row with nothing to explain gets no button.
            if tip == nil && words == nil { continue }
            explanations[judgement.axis] = RowExplanation(
                axis: judgement.axis, rowName: judgement.axis.label(doerRowName: doerRowName),
                picked: judgement.picked.map(Self.chipLabel), right: row.correctKeys.map(Self.chipLabel),
                words: words, tip: tip)
        }
        return explanations
    }
}
