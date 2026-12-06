// The Which derivative it is row's tips, each written once, and the lookup from a noun type said wrongly to its cell.

import SarfCore

extension Tip {
    /// Form I's two participles mixed up.
    static let derivedKindFormIParticiples = Tip(
        id: "derived-kind-form-i-participles",
        english: "In Form I an alif after the first letter means ism fāʿil, and a mīm added in front means "
            + "ism mafʿūl.",
        arabicExample: "كَاتِب · مَكْتُوب")

    /// The two participles of Forms II to X mixed up.
    static let derivedKindKasraOrFatha = Tip(
        id: "derived-kind-kasra-or-fatha",
        english: "In Forms II to X a kasra before the last letter means ism fāʿil. A fatḥa means ism mafʿūl.",
        arabicExample: "مُكْرِم · مُكْرَم")

    /// The two participles of a hollow verb in Form IV or X mixed up.
    static let derivedKindHollowYaOrAlif = Tip(
        id: "derived-kind-hollow-ya-or-alif",
        english: "In a hollow verb of Forms IV and X, a yāʾ before the last letter means ism fāʿil, and an alif "
            + "means ism mafʿūl.",
        arabicExample: "مُقِيل · مُقَال")

    /// Form I's maṣdar and a participle mixed up.
    static let derivedKindFormIMasdar = Tip(
        id: "derived-kind-form-i-masdar",
        english: "In Form I the participles are on فَاعِل and مَفْعُول. A word on neither is the maṣdar.",
        arabicExample: "نَاصِر · مَنْصُور · نَصْر")

    /// Form III's maṣdar and a participle mixed up.
    static let derivedKindFormIIIMasdar = Tip(
        id: "derived-kind-form-iii-masdar",
        english: "In Form III a tāʾ marbūṭa at the end means maṣdar. The participles have none.",
        arabicExample: "مُكَاتَبَة · مُكَاتِب")

    /// The maṣdar and a participle mixed up in Forms II and IV to X.
    static let derivedKindParticiplesOpenWithMu = Tip(
        id: "derived-kind-participles-open-with-mu",
        english: "In Forms II and IV to X, مُـ in front means a participle. The maṣdar never opens with it.",
        arabicExample: "مُكَتِّب · تَكْتِيب")
}

/// The Which derivative it is row's lookup: the pair of noun types mixed up
/// picks the grid, and the noun's form and verb type pick the cell.
///
///     مُكْرَم, ism fāʿil said        participlesMixedUp[.iv][.salim]
///     مُكَاتَبَة, ism mafʿūl said    masdarAndParticipleMixedUp[.iii][.salim]
///
/// Used by: Tip.cell(for:); DerivedPickTips, through mixedUpCell(_:_:on:); the
/// cell check and the report (DerivedKindTipGridTests, DerivedKindTipReport).
enum DerivedKindTips {
    /// The cell a wrong noun type lands on. Nil when the grid has no cell for
    /// the noun: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let fail = OptionKey.derivedNounType(.ismFail)
        let maful = OptionKey.derivedNounType(.ismMaful)
        let masdar = OptionKey.derivedNounType(.masdar)
        if mistake.mixedUp(fail, maful) { return mixedUpCell(.ismFail, .ismMaful, on: mistake.wordSpec) }
        if mistake.mixedUp(masdar, fail) { return mixedUpCell(.masdar, .ismFail, on: mistake.wordSpec) }
        if mistake.mixedUp(masdar, maful) { return mixedUpCell(.masdar, .ismMaful, on: mistake.wordSpec) }
        preconditionFailure("a wrong Which derivative it is answer picks one noun type that is not right")
    }

    /// The cell for two noun types mixed up, either way round, on this noun's
    /// form and verb type. Nil when none is written: a hole.
    ///
    ///     ism fāʿil and ism mafʿūl, مُكْرَم   →   participlesMixedUp[.iv][.salim]
    ///
    /// Used by: cell(for:); DerivedPickTips, for a noun of the same verb picked;
    /// the cell check and the report.
    static func mixedUpCell(_ one: DerivedNounType, _ other: DerivedNounType, on word: WordSpec) -> TipCell? {
        switch (one, other) {
        case (.ismFail, .ismMaful), (.ismMaful, .ismFail):
            return participlesMixedUp[word.form]?[word.verbType]
        case (.masdar, .ismFail), (.masdar, .ismMaful), (.ismFail, .masdar), (.ismMaful, .masdar):
            return masdarAndParticipleMixedUp[word.form]?[word.verbType]
        case (.ismFail, .ismFail), (.ismMaful, .ismMaful), (.masdar, .masdar):
            preconditionFailure("a noun type is never mixed up with itself, and \(one) was")
        }
    }
}
