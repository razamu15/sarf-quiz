// The Which form it is from row's tips, each written once, and the lookup from a form said wrongly to its cell.

import SarfCore

extension Tip {
    // MARK: Participles

    /// A Form I participle, said to be from another form.
    static let derivedFormIParticiple = Tip(
        id: "derived-form-i-participle",
        english: "No مُـ in front means Form I. Every other form's participles open with مُـ.",
        arabicExample: "كَاتِب · مُكَاتِب")

    static let derivedFormIIParticiple = Tip(
        id: "derived-form-ii-participle",
        english: "مُـ with the middle root letter doubled means Form II.",
        arabicExample: "مُكَتِّب · مُكَتَّب")

    static let derivedFormIIIParticiple = Tip(
        id: "derived-form-iii-participle",
        english: "مُـ with an alif between the first two root letters means Form III.",
        arabicExample: "مُكَاتِب · مُكَاتَب")

    static let derivedFormIVParticiple = Tip(
        id: "derived-form-iv-participle",
        english: "مُـ straight before the root, a sukūn on its first letter and nothing added inside "
            + "means Form IV.",
        arabicExample: "مُكْرِم · مُكْرَم")

    static let derivedFormVParticiple = Tip(
        id: "derived-form-v-participle",
        english: "مُتَـ before the root, with its middle letter doubled, means Form V.",
        arabicExample: "مُتَكَتِّب")

    static let derivedFormVIParticiple = Tip(
        id: "derived-form-vi-participle",
        english: "مُتَـ before the root, with an alif after its first letter, means Form VI.",
        arabicExample: "مُتَكَاتِب")

    static let derivedFormVIIParticiple = Tip(
        id: "derived-form-vii-participle",
        english: "مُنْـ before the root means Form VII.",
        arabicExample: "مُنْكَسِر")

    static let derivedFormVIIIParticiple = Tip(
        id: "derived-form-viii-participle",
        english: "A تَ between the first two root letters means Form VIII.",
        arabicExample: "مُكْتَتِب · مُكْتَتَب")

    static let derivedFormXParticiple = Tip(
        id: "derived-form-x-participle",
        english: "مُسْتَـ before the root means Form X.",
        arabicExample: "مُسْتَخْرِج · مُسْتَخْرَج")

    // MARK: Maṣdars

    /// A Form I maṣdar, said to be from another form.
    static let derivedFormIMasdar = Tip(
        id: "derived-form-i-masdar",
        english: "A maṣdar on none of the patterns of Forms II to X is Form I's. Form I's maṣdar comes with "
            + "each verb.",
        arabicExample: "نَصْر · خُرُوج · كِتَابَة")

    static let derivedFormIIMasdar = Tip(
        id: "derived-form-ii-masdar",
        english: "تَـ before the root and a yāʾ before the last letter mean Form II.",
        arabicExample: "تَكْتِيب · تَسْمِيَة")

    static let derivedFormIIIMasdar = Tip(
        id: "derived-form-iii-masdar",
        english: "مُـ before the root and a tāʾ marbūṭa at the end mean Form III.",
        arabicExample: "مُكَاتَبَة")

    static let derivedFormIVMasdar = Tip(
        id: "derived-form-iv-masdar",
        english: "إِـ before the root and an alif near the end mean Form IV.",
        arabicExample: "إِكْرَام · إِقَالَة")

    static let derivedFormVMasdar = Tip(
        id: "derived-form-v-masdar",
        english: "تَـ before the root, with its middle letter doubled, means Form V.",
        arabicExample: "تَكَتُّب")

    static let derivedFormVIMasdar = Tip(
        id: "derived-form-vi-masdar",
        english: "تَـ before the root, with an alif after its first letter, means Form VI.",
        arabicExample: "تَكَاتُب")

    static let derivedFormVIIMasdar = Tip(
        id: "derived-form-vii-masdar",
        english: "اِنْـ before the root means Form VII.",
        arabicExample: "اِنْكِسَار")

    static let derivedFormVIIIMasdar = Tip(
        id: "derived-form-viii-masdar",
        english: "اِ in front and a تِ between the first two root letters mean Form VIII.",
        arabicExample: "اِكْتِتَاب")

    static let derivedFormXMasdar = Tip(
        id: "derived-form-x-masdar",
        english: "اِسْتِـ before the root means Form X.",
        arabicExample: "اِسْتِخْرَاج")
}

/// The Which form it is from row's lookup: every wrong form lands on the cell
/// for the form the noun was in, its noun type and its verb type. The tip
/// names that form's sign, whichever form was said.
///
///     مُسْتَخْرِج, Form IV said      formOfIsmFail[.x][.salim]
///     إِكْرَام, Form I said          formOfMasdar[.iv][.salim]
///
/// Used by: Tip.cell(for:); DerivedPickTips, through cell(on:); the cell
/// check and the report (DerivedFormTipGridTests, DerivedFormTipReport).
enum DerivedFormTips {
    /// The cell a wrong form lands on. Nil when the grid has no cell for the
    /// noun: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        cell(on: mistake.wordSpec)
    }

    /// The cell for this noun's form, noun type and verb type. Nil when none is
    /// written: a hole.
    ///
    ///     خرج X ism fāʿil   →   formOfIsmFail[.x][.salim]
    ///
    /// Used by: cell(for:); DerivedPickTips, for another form's noun picked;
    /// the cell check and the report.
    static func cell(on word: WordSpec) -> TipCell? {
        guard let derivedNounType = word.derivedNounType else {
            preconditionFailure("the Which form it is from row is asked of a derived noun, and \(word.rootKey)'s is a chart word")
        }
        switch derivedNounType {
        case .ismFail:  return formOfIsmFail[word.form]?[word.verbType]
        case .ismMaful: return formOfIsmMaful[word.form]?[word.verbType]
        case .masdar:   return formOfMasdar[word.form]?[word.verbType]
        }
    }
}
