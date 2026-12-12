// The lookups of the three derived-noun questions.

import SarfCore
import SarfQuiz

extension TipBook {
    /// Which form it is from: every wrong form lands on the table of the noun type asked.
    ///
    ///     مُسْتَخْرِج, IV picked   →   formOfIsmFail
    ///
    /// Used by: cell(for:), derivedPickCell(for:).
    func derivedFormCell(on word: WordSpec) -> TipCell {
        switch word.derivedNounType {
        case .ismFail:  return table(.formOfIsmFail)
        case .ismMaful: return table(.formOfIsmMaful)
        case .masdar:   return table(.formOfMasdar)
        case nil:       preconditionFailure("\(word.rootKey)'s word is a chart word, not a derived noun")
        }
    }

    /// Which derivative it is.
    ///
    ///     مُكْرَم, ism fāʿil picked     participlesMixedUp
    ///     إِكْرَام, ism fāʿil picked    masdarAndParticipleMixedUp
    ///
    /// Used by: cell(for:).
    func derivedKindCell(for mistake: TipMistake) -> TipCell {
        guard case .derivedNounType(let picked)? = mistake.wrongPicks.first else {
            preconditionFailure("a wrong Which derivative it is answer picks a noun type that is not right")
        }
        return derivedKindCell(picked: picked, on: mistake.wordSpec)
    }

    /// Pick the derivative: the word picked is another form's noun, or another noun of the same verb.
    ///
    ///     مُخْرِج picked for مُسْتَخْرِج       formOfIsmFail
    ///     مُسْتَخْرَج picked for مُسْتَخْرِج    participlesMixedUp
    ///
    /// Used by: cell(for:).
    func derivedPickCell(for mistake: TipMistake) -> TipCell {
        let wanted = mistake.wordSpec
        let picked = mistake.pickedWordSpec
        if picked.form != wanted.form { return derivedFormCell(on: wanted) }
        guard let pickedType = picked.derivedNounType else {
            preconditionFailure("Pick the derivative offers derived nouns, and \(wanted.rootKey)'s options were not")
        }
        return derivedKindCell(picked: pickedType, on: wanted)
    }

    private func derivedKindCell(picked: DerivedNounType, on word: WordSpec) -> TipCell {
        // مُشْتَقّ is an ism fāʿil and an ism mafʿūl, so the maṣdar picked for it is the only mix-up left.
        picked == .masdar || word.derivedNounType == .masdar
            ? table(.masdarAndParticipleMixedUp) : table(.participlesMixedUp)
    }
}
