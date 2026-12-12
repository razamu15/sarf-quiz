// One of the book's five matrices: what a word was, against what was picked.

import SarfCore

/// The matrix behind one row of the parse card, a grid for each tense it covers.
///
///     the form matrix, past, it was VIII, VII picked   →   "form-viii"
///
/// Used by: TipBook, and each row's lookup through cell(was:picked:in:).
struct TipMatrix: Decodable, Sendable {
    let grids: [Grid]

    struct Grid: Decodable, Sendable {
        /// Nil for the one grid of the tense matrix, whose lines are the tenses.
        let tense: Tense?
        /// The values mixed up, in the order drawn. Pronouns always written the
        /// same share a line: `3fs+2ms`.
        let lines: [String]
        /// `cells[was][picked]`.
        let cells: [String: [String: TipCell]]
        /// Only in the pronoun matrix: the cell when the wrong picks are not all
        /// on one line.
        let noSinglePick: [String: TipCell]?
    }

    /// The cell for one value picked where another was right.
    ///
    /// Used by: the Form, Voice, Tense and Iʿrāb rows, Pick the verb from its
    /// meaning, and IntroductionExample.irabTip(root:).
    func cell<Value: RawRepresentable<String>>(was: Value, picked: Value, in tense: Tense?) -> TipCell {
        cell(was: was.rawValue, picked: picked.rawValue, in: tense)
    }

    /// The same cell, by the names of its lines.
    ///
    /// Used by: cell(was:picked:in:) above; the Pronoun row, whose lines hold several pronouns.
    func cell(was: String, picked: String, in tense: Tense?) -> TipCell {
        guard let cell = grid(in: tense).cells[was]?[picked] else {
            preconditionFailure("no mix-up of \(was) and \(picked) is in this matrix")
        }
        return cell
    }

    /// The pronoun matrix's cell when the wrong picks are not all on one line: the sign of the pronoun it was.
    ///
    /// Used by: the Pronoun row; Pick the verb from its meaning, for pronouns written the same.
    func cellWithNoSinglePick(was: String, in tense: Tense?) -> TipCell {
        guard let cell = grid(in: tense).noSinglePick?[was] else {
            preconditionFailure("this matrix has no noSinglePick cell for \(was)")
        }
        return cell
    }

    /// Used by: the three above; the Pronoun row and Pick the verb from its meaning, for a pronoun's line.
    func grid(in tense: Tense?) -> Grid {
        guard let grid = grids.first(where: { $0.tense == tense }) else {
            preconditionFailure("this matrix has no grid for \(tense?.rawValue ?? "all tenses")")
        }
        return grid
    }
}

extension TipMatrix.Grid {
    /// The line this pronoun is on: `3fs+2ms` for هِيَ in the present.
    ///
    /// Used by: the Pronoun row, Pick the verb from its meaning.
    func line(of slot: PronounSlot) -> String {
        guard let line = lines.first(where: { $0.split(separator: "+").contains { $0 == slot.rawValue } }) else {
            preconditionFailure("no line of this grid holds \(slot.rawValue)")
        }
        return line
    }
}
