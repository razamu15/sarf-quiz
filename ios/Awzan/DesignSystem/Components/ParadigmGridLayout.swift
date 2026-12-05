// The paradigm grid's two chart shapes, each as its rows, with the person and gender of every row.

/// The two shapes of chart, each as its rows. The cells are given in chart order, the
/// order Tables lists them: he, they two, they; she, …; I, we.
///
/// CHOICE: the cells come in that one flat order and the layout folds them into rows,
/// so no caller builds a row.
///
/// CHOICE: the caller names the layout, and the grid checks the cells against it,
/// rather than reading the layout off how many cells there are.
///
/// CHOICE: it lives beside ParadigmGrid, the one view that reads it, as RootTileSize does.
///
/// Used by: ParadigmGrid, FullTablePeek, QuizPeekModel, and ParadigmGridLayoutTests.
public enum ParadigmGridLayout: CaseIterable, Sendable {
    /// The māḍī and the muḍāriʿ: 14 cells in five rows.
    case fullChart
    /// The amr, which only has "you": 6 cells in two rows.
    case command

    /// One, two, three or more: مُفْرَد · مُثَنًّى · جَمْع.
    static let columnCount = 3

    /// The rows, top to bottom, each with its pronouns in a comment, right to left.
    ///
    /// Used by: ParadigmGrid, for each row's spans, person and gender; `cellCount`;
    /// `cellIndicesByRow`; `personSpans`; `opensPerson(rowAt:)`; and ParadigmGridLayoutTests.
    var rows: [ParadigmGridRow] {
        switch self {
        case .fullChart: [
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .third, gender: .masculine),   // هُوَ هُمَا هُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .third, gender: .feminine),    // هِيَ هُمَا هُنَّ
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .second, gender: .masculine),  // أَنْتَ أَنْتُمَا أَنْتُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .second, gender: .feminine),   // أَنْتِ أَنْتُمَا أَنْتُنَّ
            ParadigmGridRow(columnSpans: [1, 2], person: .first, gender: nil),             // أَنَا نَحْنُ, which spans two
        ]
        case .command: [
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .second, gender: .masculine),  // أَنْتَ أَنْتُمَا أَنْتُمْ
            ParadigmGridRow(columnSpans: [1, 1, 1], person: .second, gender: .feminine),   // أَنْتِ أَنْتُمَا أَنْتُنَّ
        ]
        }
    }

    /// How many cells the layout takes: 14, or 6.
    ///
    /// Used by: ParadigmGrid's init, to check the cells it is given, and
    /// ParadigmGridLayoutTests.
    var cellCount: Int {
        rows.reduce(0) { $0 + $1.columnSpans.count }
    }

    /// The cells' places in chart order, row by row.
    ///
    ///     command   →   [[0, 1, 2], [3, 4, 5]]
    ///
    /// Used by: ParadigmGrid, and ParadigmGridLayoutTests.
    var cellIndicesByRow: [[Int]] {
        var next = 0
        return rows.map { row in
            defer { next += row.columnSpans.count }
            return Array(next..<next + row.columnSpans.count)
        }
    }

    /// Whether the person changes at a row, which a heavier rule above it marks. The first
    /// row opens nothing: the grid's head sits above it.
    ///
    ///     fullChart   →   rows 2 (أَنْتَ) and 4 (أَنَا)
    ///
    /// Used by: ParadigmGrid, for the rule above each row's cells and label cells; and
    /// ParadigmGridLayoutTests.
    func opensPerson(rowAt place: Int) -> Bool {
        place > 0 && rows[place].person != rows[place - 1].person
    }

    /// The rows each person holds, top to bottom. A person's rows are together, so each
    /// person appears once.
    ///
    /// Used by: ParadigmGrid's person label column, one label over each; and
    /// ParadigmGridLayoutTests.
    var personSpans: [ParadigmGridPersonSpan] {
        var spans: [ParadigmGridPersonSpan] = []
        for (place, row) in rows.enumerated() {
            if place > 0, !opensPerson(rowAt: place) {
                let last = spans.removeLast()
                spans.append(ParadigmGridPersonSpan(person: last.person, rows: last.rows.lowerBound..<place + 1))
            } else {
                spans.append(ParadigmGridPersonSpan(person: row.person, rows: place..<place + 1))
            }
        }
        return spans
    }
}
