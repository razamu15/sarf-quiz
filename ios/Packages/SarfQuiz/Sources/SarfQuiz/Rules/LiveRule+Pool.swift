// Whether a pool gives a parse row or a kind of question two or more answers, so it is worth asking.

// CHOICE: one check on the rule both registries share, so a parse row and a
// kind of question are judged live by the same code.
extension LiveRule {
    /// Whether the pool gives this rule two or more answers. A rule whose fact
    /// takes one value in the pool would ask a free point, so it is retired.
    ///
    ///     whileChartCellsVary(.voices, …)   the first-open plan's cells are all maʿlūm   →  false
    ///     whileChartCellsVary(.tenses, …)   its cells are māḍī and muḍāriʿ               →  true
    ///
    /// A rule that counts a fact its pool doesn't hold is a mistake in a
    /// registry, so it stops.
    ///
    /// Used by: relevance (which parse rows and kinds of question are live).
    func isLive(in contents: PoolContents) -> Bool {
        switch self {
        case .always:
            return true

        case .whileChartCellsVary(let fact, _):
            guard case .chartCells(let cells) = contents else {
                preconditionFailure("a rule counting the chart cells' \(fact) was asked of a pool of derived nouns")
            }
            switch fact {
            case .forms:        return cells.forms.count > 1
            case .tenses:       return cells.tenses.count > 1
            case .moods:        return cells.moods.count > 1
            case .voices:       return cells.voices.count > 1
            case .pronounSlots: return cells.pronounSlots.count > 1
            // Common counts as a gender of its own: أَنَا beside هُوَ is still a question.
            case .pronounGenders: return cells.pronounGenders.count > 1
            case .pronounPersons: return cells.pronounPersons.count > 1
            case .pronounNumbers: return cells.pronounNumbers.count > 1
            }

        case .whileDerivedNounsVary(let fact, _):
            guard case .derivedNouns(let nouns) = contents else {
                preconditionFailure("a rule counting the derived nouns' \(fact) was asked of a pool of chart cells")
            }
            switch fact {
            case .derivedNounTypes: return nouns.derivedNounTypes.count > 1
            case .forms:            return nouns.forms.count > 1
            }
        }
    }
}
