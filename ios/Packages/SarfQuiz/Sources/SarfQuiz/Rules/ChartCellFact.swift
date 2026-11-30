// Which of a pool's chart-cell facts a rule counts.

/// One fact of a pool's chart cells, named so a rule can say which one it
/// counts. Each names one set of `ChartCellSummary`.
///
///     voices           the Voice row is live while the cells take two voices
///     pronounPersons   the Person row is live while the cells' slots take two persons
///
/// Used by: LiveRule, relevance (it counts the named set).
public enum ChartCellFact: Hashable, Sendable {
    case forms, tenses, moods, voices, pronounSlots, pronounGenders, pronounPersons, pronounNumbers
}
