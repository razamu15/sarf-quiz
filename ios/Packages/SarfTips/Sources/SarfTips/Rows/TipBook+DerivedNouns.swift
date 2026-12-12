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
        // Only Form I has either, so no question asks which form one is from.
        case .ismZarf, .ismAla:
            preconditionFailure("\(word.rootKey)'s \(word.derivedNounType!.rawValue) was asked against another form")
        case nil:       preconditionFailure("\(word.rootKey)'s word is a chart word, not a derived noun")
        }
    }

    /// Which derivative it is.
    ///
    ///     مُكْرَم, ism fāʿil picked     participlesMixedUp
    ///     إِكْرَام, ism fāʿil picked    masdarAndParticipleMixedUp
    ///     مَكْتَب, ism āla picked       ismZarfAndIsmAlaMixedUp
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
        guard let asked = word.derivedNounType else {
            preconditionFailure("\(word.rootKey)'s word is a chart word, not a derived noun")
        }
        let mixedUp: Set<DerivedNounType> = [picked, asked]
        if mixedUp.contains(.ismAla) {
            return table(mixedUp.contains(.ismZarf) ? .ismZarfAndIsmAlaMixedUp : .ismAlaAndAnotherMixedUp)
        }
        if mixedUp.contains(.ismZarf) {
            if mixedUp.contains(.ismFail) { return table(.ismZarfAndIsmFailMixedUp) }
            return table(mixedUp.contains(.ismMaful) ? .ismZarfAndIsmMafulMixedUp : .ismZarfAndMasdarMixedUp)
        }
        return table(mixedUp.contains(.masdar) ? .masdarAndParticipleMixedUp : .participlesMixedUp)
    }
}
