// The Pick the derivative row's lookup: a wrong word is another form's noun or another noun of the verb, and each reads the row that names its sign.

import SarfCore

// CHOICE: this row words no tips of its own. A wrong word is either the same
// noun type from another form, which is the Which form it is from row's
// mistake, or another noun of the same verb, which is the Which derivative it
// is row's; each of those grids names the sign of the noun wanted.
/// The Pick the derivative row's lookup.
///
///     مُخْرِج picked for مُسْتَخْرِج     DerivedFormTips: formOfIsmFail[.x][.salim]
///     مُسْتَخْرَج picked for مُسْتَخْرِج  DerivedKindTips: participlesMixedUp[.x][.salim]
///
/// Used by: Tip.cell(for:).
enum DerivedPickTips {
    /// The cell a wrong word lands on. Nil when the grid it reads has no cell
    /// for the noun wanted: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let wanted = mistake.wordSpec
        let picked = mistake.pickedWordSpec
        guard let wantedType = wanted.derivedNounType, let pickedType = picked.derivedNounType else {
            preconditionFailure("Pick the derivative offers derived nouns, and \(wanted.rootKey)'s options were not")
        }
        // The same noun type from another form: مُخْرِج picked for مُسْتَخْرِج.
        if picked.form != wanted.form { return DerivedFormTips.cell(on: wanted) }
        // Another noun of the same verb: مُسْتَخْرَج picked for مُسْتَخْرِج.
        return DerivedKindTips.mixedUpCell(pickedType, wantedType, on: wanted)
    }
}
