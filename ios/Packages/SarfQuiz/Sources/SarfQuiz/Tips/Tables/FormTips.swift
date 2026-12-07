// The Form row's tips, each written once, and the lookup from a Form mistake to its cell.

import SarfCore

extension Tip {
    /// Form I in the māḍī.
    static let formIAddsNothing = Tip(
        id: "form-i-adds-nothing",
        english: "No letter added to the root means Form I.",
        arabicExample: "كَتَبَ · كُتِبَ")

    /// Form I of a hollow verb in the māḍī, whose long vowel looks added.
    static let formIHollow = Tip(
        id: "form-i-hollow",
        english: "In an ajwaf verb, an alif or yāʾ in the middle is the root's own wāw or yāʾ, not an added "
            + "letter. With nothing added, the word is Form I.",
        arabicExample: "قَالَ · قِيلَ")

    /// Forms I and II of a doubled verb, whose shadda can look like Form II's.
    static let formDoubledShadda = Tip(
        id: "form-doubled-shadda",
        english: "In a muḍāʿaf verb, a shadda that only joins the two same root letters is no sign of Form II. "
            + "Form II doubles the middle letter and keeps the last one after it.",
        arabicExample: "مَدَّ · مَدَّدَ")

    /// Forms II and V in the māḍī and the amr.
    static let formIIOrV = Tip(
        id: "form-ii-or-v",
        english: "A shadda on the middle root letter means Form II. With a ت in front, it is Form V.",
        arabicExample: "عَلَّمَ · تَعَلَّمَ")

    /// Forms II and V in the muḍāriʿ, where the prefix can be a ت too.
    static let formIIOrVInMudari = Tip(
        id: "form-ii-or-v-in-mudari",
        english: "A shadda on the middle root letter means Form II. With a ت after the prefix, it is Form V.",
        arabicExample: "يُعَلِّمُ · يَتَعَلَّمُ")

    /// Forms III and VI in the māḍī and the amr.
    static let formIIIOrVI = Tip(
        id: "form-iii-or-vi",
        english: "An alif after the first root letter means Form III. With a ت in front, it is Form VI. "
            + "In the majhūl māḍī the alif becomes a wāw.",
        arabicExample: "كَاتَبَ · كُوتِبَ")

    /// Forms III and VI in the muḍāriʿ.
    static let formIIIOrVIInMudari = Tip(
        id: "form-iii-or-vi-in-mudari",
        english: "An alif after the first root letter means Form III. With a ت after the prefix, it is Form VI.",
        arabicExample: "يُكَاتِبُ · يَتَكَاتَبُ")

    /// Forms III and VI of a hollow verb in the māḍī and the amr, where Form I has an alif too.
    static let formIIIOrVIHollow = Tip(
        id: "form-iii-or-vi-hollow",
        english: "In an ajwaf verb, the root's wāw or yāʾ written out after a long vowel means Form III. "
            + "With a ت in front, it is Form VI.",
        arabicExample: "قَاوَلَ · قُووِلَ")

    /// Forms III and VI of a hollow verb in the muḍāriʿ.
    static let formIIIOrVIHollowInMudari = Tip(
        id: "form-iii-or-vi-hollow-in-mudari",
        english: "In an ajwaf verb, the root's wāw or yāʾ written out after a long ā means Form III. "
            + "With a ت after the prefix, it is Form VI.",
        arabicExample: "يُقَاوِلُ · يَتَقَاوَلُ")

    /// Form III of a root that opens on a hamza, in the māḍī and the amr: آخَذَ, as Form IV's آمَنَ.
    static let formIIIOrIVHamzaFirst = Tip(
        id: "form-iii-or-iv-hamza-first",
        english: "In a root that opens on a hamza, Forms III and IV are written alike in the māḍī and the amr. "
            + "The muḍāriʿ tells them apart: يُؤَاخِذُ is Form III, يُؤْمِنُ is Form IV.",
        arabicExample: "آخَذَ · آمَنَ")

    /// Form IV in the māḍī and the amr.
    static let formIVHamzaInFront = Tip(
        id: "form-iv-hamza-in-front",
        english: "A hamza added in front of the root means Form IV.",
        arabicExample: "أَكْتَبَ · أُكْتِبَ")

    /// Forms I and IV in the muḍāriʿ, where Form IV's hamza is gone.
    static let formIOrIVInMudari = Tip(
        id: "form-i-or-iv-in-mudari",
        english: "With no letter added to the root, a fatḥa on the prefix means Form I and a ḍamma means Form IV. "
            + "In the majhūl both take a ḍamma, so the two are written alike.",
        arabicExample: "يَكْتُبُ · يُكْتِبُ")

    /// Form VII in the māḍī and the amr.
    static let formVII = Tip(
        id: "form-vii",
        english: "A ن added in front of the root means Form VII.",
        arabicExample: "كَسَرَ · اِنْكَسَرَ")

    /// Form VII in the muḍāriʿ, where the prefix can be a ن too.
    static let formVIIInMudari = Tip(
        id: "form-vii-in-mudari",
        english: "A ن added between the prefix and the root means Form VII.",
        arabicExample: "يَكْسِرُ · يَنْكَسِرُ")

    /// Form VIII in every tense.
    static let formVIII = Tip(
        id: "form-viii",
        english: "A ت added after the first root letter means Form VIII, even when the word opens like Form VII or X.",
        arabicExample: "اِنْتَصَرَ · يَسْتَمِعُ")

    /// Form VIII of an assimilated verb, whose first root letter turns into the ت.
    static let formVIIIAssimilated = Tip(
        id: "form-viii-assimilated",
        english: "In a mithāl verb, the root's first letter turns into Form VIII's ت, which then carries a "
            + "shadda.",
        arabicExample: "اِتَّصَلَ · يَتَّصِلُ")

    /// Form X in every tense.
    static let formX = Tip(
        id: "form-x",
        english: "A س and a ت added in front of the root mean Form X.",
        arabicExample: "اِسْتَكْتَبَ · يَسْتَكْتِبُ")

    /// Form I in the amr, whose hamzat al-waṣl is no added letter.
    static let formIInAmr = Tip(
        id: "form-i-in-amr",
        english: "No letter added to the root means Form I. An alif in front of its amr is a hamzat al-waṣl, "
            + "there because the first root letter has a sukūn.",
        arabicExample: "اُكْتُبْ · قُلْ")
}

/// The Form row's lookup: the words several forms spell, then the grid for the
/// word's tense, keyed on the form it was and its verb type. The tip names the
/// sign of the form the word was, whichever form was said.
///
///     يُكْتَبُ, Form I and IV both right, II picked     formIOrIVInMudari
///     عَلَّمَ, IV picked                                wrongFormInMadi[.ii][.salim]
///     يَتَّصِلُ, VII picked                              wrongFormInMudari[.viii][.mithalWaw]
///
/// Used by: Tip.cell(for:); FromMeaningTips (wrongFormCell); the cell check and the
/// report (FormTipGridTests, FormTipReport).
enum FormTips {
    /// The cell a Form mistake lands on. Nil when the grid has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // The row takes one pick, so a miss is always a form picked that does not spell the word.
        if mistake.severalRight { return severalRightCell(for: mistake) }
        return wrongFormCell(on: mistake.wordSpec)
    }

    // CHOICE: a word another tense also spells reads its own tense's grid like any
    // other word: its form is the same in every reading, and so is the tip's truth.
    /// The cell for a word several forms spell. Only the majhūl muḍāriʿ of Forms I
    /// and IV are written alike: يُكْتَبُ.
    ///
    /// Used by: cell(for:).
    static func severalRightCell(for mistake: TipMistake) -> TipCell {
        if mistake.wasRight(.form(.i)) && mistake.wasRight(.form(.iv)) { return .tip(.formIOrIVInMudari) }
        // No word the engine writes is spelled by any other two forms.
        return .noTip
    }

    /// The cell of the grid for this word's tense, form and verb type. Nil when
    /// none is written: a hole.
    ///
    ///     عَلَّمَ   →   wrongFormInMadi[.ii][.salim]
    ///
    /// Used by: cell(for:); FromMeaningTips, when the verb picked is from another form;
    /// FormTipGridTests and FormTipReport, which walk every real word.
    static func wrongFormCell(on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Form row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch tense {
        case .madi:   return wrongFormInMadi[word.form]?[word.verbType]
        case .mudari: return wrongFormInMudari[word.form]?[word.verbType]
        case .amr:    return wrongFormInAmr[word.form]?[word.verbType]
        }
    }
}
