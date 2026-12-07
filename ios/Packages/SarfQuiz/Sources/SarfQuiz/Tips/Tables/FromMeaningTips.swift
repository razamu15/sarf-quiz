// The Pick the verb from its meaning row's tips, each written once, and the lookup from the word picked to its cell.

import SarfCore

extension Tip {
    static let fromMeaningWillNotIsLan = Tip(
        id: "from-meaning-will-not-is-lan",
        english: "'Will not' is لَنْ, with the muḍāriʿ manṣūb.",
        arabicExample: "لَنْ يَكْتُبَ · لَنْ يُكْتَبَ")

    static let fromMeaningDidNotIsLam = Tip(
        id: "from-meaning-did-not-is-lam",
        english: "'Did not', 'was not' and 'were not' are لَمْ, with the muḍāriʿ majzūm.",
        arabicExample: "لَمْ يَكْتُبْ · لَمْ يُكْتَبْ")

    static let fromMeaningPastOrPresent = Tip(
        id: "from-meaning-past-or-present",
        english: "A past meaning with no 'not', such as 'wrote', is the māḍī. A present or future one, "
            + "such as 'writes' or 'will write', is the muḍāriʿ.",
        arabicExample: "كَتَبَ · يَكْتُبُ")

    static let fromMeaningCommandIsAmr = Tip(
        id: "from-meaning-command-is-amr",
        english: "A command, such as 'write!', is the amr.",
        arabicExample: "اُكْتُبْ")
}

// CHOICE: the particle is checked first, then the tense, the voice, the doer
// and the form. A voice, doer or form picked wrongly reads that row's own grid,
// which names the sign of the word wanted.
/// The Pick the verb from its meaning row's lookup: what the word picked
/// differs in from the word wanted picks the cell.
///
///     لَمْ يَكْتُبْ picked for 'he will not write'      fromMeaningWillNotIsLan
///     يَكْتُبُ picked for 'he wrote'                   fromMeaningPastOrPresent
///     كُتِبَ picked for 'he wrote'                     VoiceTips: mixedUpInMadi[.i][.salim]
///     لَنْ يَكْتُبَ picked for 'he writes'             fromMeaningWillNotIsLan
///     كَتَبَتْ picked for 'he wrote'                   DoerTips: itWasInMadi[.p3ms][.salim]
///     كَاتَبَ picked for 'he wrote'                    FormTips: wrongFormInMadi[.i][.salim]
///
/// Used by: Tip.cell(for:).
enum FromMeaningTips {
    /// The cell a wrong word lands on. Nil when the grid it reads has no cell
    /// for the word wanted: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let wanted = mistake.wordSpec
        let picked = mistake.pickedWordSpec
        guard let wantedShape = wanted.shape, let pickedShape = picked.shape, let wantedSlot = wanted.slot else {
            preconditionFailure("Pick the verb from its meaning offers chart words, and \(wanted.rootKey)'s options were not")
        }
        // 'Will not' answered without لَنْ.
        if wantedShape.mood == .nasb && pickedShape.mood != .nasb { return .tip(.fromMeaningWillNotIsLan) }
        // 'Did not' answered without لَمْ.
        if wantedShape.mood == .jazm && pickedShape.mood != .jazm { return .tip(.fromMeaningDidNotIsLam) }
        // لَنْ or لَمْ picked for a meaning with no 'not': the tip says what that particle means.
        if pickedShape.mood == .nasb { return .tip(.fromMeaningWillNotIsLan) }
        if pickedShape.mood == .jazm { return .tip(.fromMeaningDidNotIsLam) }
        if wantedShape.tense != pickedShape.tense {
            // A command wanted or picked.
            if wantedShape.tense == .amr || pickedShape.tense == .amr { return .tip(.fromMeaningCommandIsAmr) }
            return .tip(.fromMeaningPastOrPresent)
        }
        if wantedShape.voice != pickedShape.voice { return VoiceTips.mixedUpCell(on: wanted) }
        // Another doer: كَتَبَتْ picked for 'he wrote'.
        if wanted.slot != picked.slot { return DoerTips.itWasCell(wantedSlot, on: wanted) }
        // Another form: كَاتَبَ picked for 'he wrote'.
        if wanted.form != picked.form { return FormTips.wrongFormCell(on: wanted) }
        // A word that differs in none of these: no tip is worded for it.
        return .noTip
    }
}
