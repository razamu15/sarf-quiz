// Every value a pool fact takes, and which of the pool's words those values are read from.

import SarfCore

extension ChartCellFact {
    /// Every value this fact takes across the pool's chart cells.
    ///
    ///     .voices, the first-open plan    [.voice(.malum)]
    ///     .moods, the māḍī alone          []
    ///
    /// Used by: LiveRule.isLive(in:), which counts them; CountedSetup.notAskedKinds,
    /// for the one value a retired row always takes.
    public func values(in cells: ChartCellSummary) -> [PoolFactValue] {
        switch self {
        case .forms:          return cells.forms.map(PoolFactValue.form)
        case .tenses:         return cells.tenses.map(PoolFactValue.tense)
        case .moods:          return cells.moods.map(PoolFactValue.mood)
        case .voices:         return cells.voices.map(PoolFactValue.voice)
        case .pronounSlots:   return cells.pronounSlots.map(PoolFactValue.pronounSlot)
        case .pronounGenders: return cells.pronounGenders.map(PoolFactValue.pronounGender)
        case .pronounPersons: return cells.pronounPersons.map(PoolFactValue.pronounPerson)
        case .pronounNumbers: return cells.pronounNumbers.map(PoolFactValue.pronounNumber)
        }
    }

    /// The words this fact's values are read from: every cell, or only the cells of
    /// one tense.
    ///
    ///     .moods, māḍī and muḍāriʿ    onlyTense(.mudari)    the māḍī is mabnī
    ///     .moods, muḍāriʿ alone       everyWord
    ///     .voices                     everyWord
    ///
    /// Used by: CountedSetup.notAskedKinds, so "always marfūʿ" says when it holds for
    /// the muḍāriʿ only.
    public func scope(in cells: ChartCellSummary) -> AnswerScope {
        switch self {
        // Every cell has a form, a tense and a voice (the amr's is maʿrūf).
        case .forms, .tenses, .voices: return .everyWord
        // Only the muḍāriʿ's cells have a mood; the māḍī and the amr are mabnī.
        case .moods: return cells.tenses == [.mudari] ? .everyWord : .onlyTense(.mudari)
        // Every cell has a doer, and its gender, person and number are the slot's.
        case .pronounSlots, .pronounGenders, .pronounPersons, .pronounNumbers: return .everyWord
        }
    }
}

extension DerivedNounFact {
    /// Every value this fact takes across the pool's derived nouns.
    ///
    ///     .forms, sound verbs in Form I    [.derivedNounForm(.i)]
    ///
    /// Every derived noun has a kind and a form, so a value holds for every word.
    ///
    /// Used by: LiveRule.isLive(in:), which counts them; CountedSetup.notAskedKinds,
    /// for the one value a retired kind always takes.
    public func values(in nouns: DerivedNounSummary) -> [PoolFactValue] {
        switch self {
        case .derivedNounTypes: return nouns.derivedNounTypes.map(PoolFactValue.derivedNounType)
        case .forms:            return nouns.forms.map(PoolFactValue.derivedNounForm)
        }
    }
}
