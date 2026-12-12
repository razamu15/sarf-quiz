// The check a tip book passes before any tip is read from it.

import SarfCore
import SarfQuiz

extension TipBook {
    /// Throws the first mistake found: an id used twice or never, a cell or box
    /// missing or extra, a tip that does not exist, a table missing or not asked for.
    ///
    /// Used by: TipBook.init(readingFile:).
    func check(tipIds: [String], tableIds: [String]) throws {
        if let id = firstRepeated(in: tipIds) { throw TipBookError.duplicateTip(id: id) }
        if let id = firstRepeated(in: tableIds) { throw TipBookError.duplicateTable(id: id) }

        var usedTips: Set<String> = []
        try check(pronoun, in: "matrix-pronoun.json", tenses: [.madi, .mudari, .amr], mixingUp: { tense in
            tense?.slots.map(\.rawValue) ?? []
        }, usedTips: &usedTips)
        try check(form, in: "matrix-form.json", tenses: [.madi, .mudari, .amr],
                  mixingUp: { _ in VerbForm.allCases.map(\.rawValue) }, usedTips: &usedTips)
        // A command has one voice.
        try check(voice, in: "matrix-voice.json", tenses: [.madi, .mudari],
                  mixingUp: { _ in Voice.allCases.map(\.rawValue) }, usedTips: &usedTips)
        // The one grid of the tense matrix has no tense of its own.
        try check(tense, in: "matrix-tense.json", tenses: [nil],
                  mixingUp: { _ in Tense.allCases.map(\.rawValue) }, usedTips: &usedTips)
        // Only the present takes iʿrāb.
        try check(irab, in: "matrix-irab.json", tenses: [.mudari],
                  mixingUp: { _ in IrabState.allCases.map(\.rawValue) }, usedTips: &usedTips)
        try checkTables(usedTips: &usedTips)

        if let id = tipIds.first(where: { !usedTips.contains($0) }) { throw TipBookError.unusedTip(id: id) }
    }

    private func check(_ matrix: TipMatrix, in file: String, tenses: [Tense?], mixingUp values: (Tense?) -> [String],
                       usedTips: inout Set<String>) throws {
        let named = { (tense: Tense?) in tense?.rawValue ?? "every tense" }
        try compare(matrix.grids.map { named($0.tense) }, with: tenses.map(named)) { missing, extra in
            .wrongGrids(file: file, missing: missing, extra: extra)
        }
        for grid in matrix.grids {
            let gridName = named(grid.tense)
            let settled: [TipCellAxis: String] = grid.tense.map { [.tense: $0.rawValue] } ?? [:]
            let valuesOnLines = grid.lines.flatMap { $0.split(separator: "+").map(String.init) }
            try compare(valuesOnLines, with: values(grid.tense)) { missing, extra in
                .wrongLines(file: file, cell: gridName, missing: missing, extra: extra)
            }
            try compare(Array(grid.cells.keys), with: grid.lines) { missing, extra in
                .wrongCells(file: file, cell: gridName, missing: missing, extra: extra)
            }
            for (was, row) in grid.cells {
                // The value itself is left out: it would be no mistake.
                try compare(Array(row.keys), with: grid.lines.filter { $0 != was }) { missing, extra in
                    .wrongCells(file: file, cell: "\(gridName), it was \(was)", missing: missing, extra: extra)
                }
                for (picked, cell) in row {
                    try check(cell, in: file, settled: settled, at: "\(gridName), it was \(was), picked \(picked)",
                              usedTips: &usedTips)
                }
            }
            // Only the Pronoun row can miss with no one wrong line picked.
            let noSinglePick = grid.noSinglePick ?? [:]
            try compare(Array(noSinglePick.keys), with: file == "matrix-pronoun.json" ? grid.lines : []) { missing, extra in
                .wrongCells(file: file, cell: "\(gridName), noSinglePick", missing: missing, extra: extra)
            }
            for (was, cell) in noSinglePick {
                try check(cell, in: file, settled: settled, at: "\(gridName), it was \(was), no single pick",
                          usedTips: &usedTips)
            }
        }
    }

    private func checkTables(usedTips: inout Set<String>) throws {
        let file = "other-tables.json"
        for table in TipTable.allCases where table != .pronounWrittenTheSame {
            guard let cell = tables[table] else { throw TipBookError.missingTable(id: table.rawValue) }
            try check(cell, in: file, settled: [:], at: table.rawValue, usedTips: &usedTips)
        }
        let shared = TipTable.pronounWrittenTheSame.rawValue
        if pronounsWrittenTheSame.isEmpty { throw TipBookError.missingTable(id: shared) }
        try compare(Array(pronounsWrittenTheSame.keys), with: VerbType.allCases.map(\.rawValue)) { missing, extra in
            .wrongBoxes(file: file, cell: shared, missing: missing, extra: extra)
        }
        for (verbType, cells) in pronounsWrittenTheSame {
            for (pronouns, cell) in cells {
                try check(cell, in: file, settled: [.verbType: verbType], at: "\(shared), \(verbType), \(pronouns)",
                          usedTips: &usedTips)
            }
        }
    }

    /// One cell and every box in it. `settled` holds what the grid and the splits
    /// around it have already decided.
    private func check(_ cell: TipCell, in file: String, settled: [TipCellAxis: String], at place: String,
                       usedTips: inout Set<String>) throws {
        switch cell {
        case .tip(let id):
            guard tips[id] != nil else { throw TipBookError.unknownTip(id: id, file: file, cell: place) }
            usedTips.insert(id)
        case .noTip:
            break
        case .split(let axis, let boxes):
            if settled[axis] != nil { throw TipBookError.splitTwice(file: file, cell: place, by: axis.rawValue) }
            try compare(Array(boxes.keys), with: axis.boxNames(settled: settled)) { missing, extra in
                .wrongBoxes(file: file, cell: place, missing: missing, extra: extra)
            }
            for (value, box) in boxes {
                try check(box, in: file, settled: settled.merging([axis: value]) { old, _ in old },
                          at: "\(place), \(axis.rawValue) \(value)", usedTips: &usedTips)
            }
        }
    }

    /// Throws the error made from the names missing and extra, when there are any.
    /// A name found twice counts as extra.
    private func compare(_ found: [String], with expected: [String],
                         _ error: (_ missing: [String], _ extra: [String]) -> TipBookError) throws {
        let missing = expected.filter { !found.contains($0) }
        let repeated = firstRepeated(in: found).map { [$0] } ?? []
        let extra = (found.filter { !expected.contains($0) } + repeated).sorted()
        if !missing.isEmpty || !extra.isEmpty { throw error(missing, extra) }
    }

    private func firstRepeated(in names: [String]) -> String? {
        var seen: Set<String> = []
        return names.first { !seen.insert($0).inserted }
    }
}
