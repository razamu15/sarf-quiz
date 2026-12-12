// What the tip tests read off a parse card: its rows, and the picks that get every row right.

@testable import SarfQuiz

/// A card's rows, or nil if it isn't a parse card.
///
/// Used by: TipCards, DoerTipCards; the rows' tip tests.
func parseRows(of question: Question) -> [AxisRow]? {
    guard case .parse(let rows) = question.response else { return nil }
    return rows
}

/// The picks that answer every row of a card right: a many-pick row's right
/// chips, a one-pick row's first right chip.
///
///     يُكْتَبُ    form [i], though IV is right too
///
/// Used by: TipCards, DoerTipCards; the rows' tip tests, which then change one row.
func rightPicks(for rows: [AxisRow]) -> [ParseAxis: Set<OptionKey>] {
    Dictionary(uniqueKeysWithValues: rows.map { row in
        switch row.selectionRule {
        case .one:  (row.axis, Set(row.correctKeys.prefix(1)))
        case .many: (row.axis, Set(row.correctKeys))
        }
    })
}
