// The Iʿrāb grid for a muḍāriʿ of nūn al-niswa answered as a state: one cell for each of its two pronouns and every verb type.

import SarfCore

// CHOICE: a dictionary written out in full, not a switch, so the grid reads as the
// table it is; a missing cell compiles, and the cell check in IrabTipGridTests fails on it.
extension IrabTips {
    // FUTURE FIX, a nūn al-niswa word drawn from another mood's chart: the three
    // none cells take irabNunAlNiswaMabni once the row marks marfūʿ right on them.
    /// A muḍāriʿ of هُنَّ or أَنْتُنَّ, which is mabnī, answered marfūʿ, manṣūb or
    /// majzūm: the cell for each of the two pronouns and every verb type. The
    /// cells are none where the letters also spell a marfūʿ pronoun, and for the
    /// two lafīf types, which have no engine.
    ///
    ///     يَكْتُبْنَ said marfūʿ             هُنَّ · sālim        irabNunAlNiswaMabni
    ///     تَرْمِينَ from the manṣūb chart    أَنْتُنَّ · nāqiṣ yāʾ   none: the letters are the marfūʿ أَنْتِ too
    ///
    /// Used by: mabniAnsweredAsAStateCell(on:); IrabTipGridTests and IrabTipReport, which walk every real word.
    static let nunAlNiswaAnsweredAsAState: [PronounSlot: [VerbType: TipCell]] = [
        .p3fp: [
            .salim:       .tip(.irabNunAlNiswaMabni),
            .mahmuz:      .tip(.irabNunAlNiswaMabni),
            .mudaaf:      .tip(.irabNunAlNiswaMabni),
            .mithalWaw:   .tip(.irabNunAlNiswaMabni),
            .mithalYa:    .tip(.irabNunAlNiswaMabni),
            .ajwafWaw:    .tip(.irabNunAlNiswaMabni),
            .ajwafYa:     .tip(.irabNunAlNiswaMabni),
            .naqisWaw:    .noTip,  // يَدْعُونَ is هُمْ too
            .naqisYa:     .tip(.irabNunAlNiswaMabni),
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
        .p2fp: [
            .salim:       .tip(.irabNunAlNiswaMabni),
            .mahmuz:      .tip(.irabNunAlNiswaMabni),
            .mudaaf:      .tip(.irabNunAlNiswaMabni),
            .mithalWaw:   .tip(.irabNunAlNiswaMabni),
            .mithalYa:    .tip(.irabNunAlNiswaMabni),
            .ajwafWaw:    .tip(.irabNunAlNiswaMabni),
            .ajwafYa:     .tip(.irabNunAlNiswaMabni),
            .naqisWaw:    .noTip,  // تُدْعَيْنَ is أَنْتِ too
            .naqisYa:     .noTip,  // تَرْمِينَ is أَنْتِ too
            .lafifMafruq: .noTip,
            .lafifMaqrun: .noTip,
        ],
    ]
}
