// The Tense row's tips, each written once, and the lookup from a Tense mistake to its cell.

import SarfCore

extension Tip {
    /// The māḍī and the muḍāriʿ mixed up in Forms I, II and III, which add nothing in front.
    static let tensePrefixInFront = Tip(
        id: "tense-prefix-in-front",
        english: "If there is one of the ʿalāmat al-muḍāriʿ أ ن ي ت in front of the root it means the verb is a "
            + "muḍāriʿ.",
        arabicExample: "نَصَرَ · يَنْصُرُ")

    /// The māḍī and the muḍāriʿ mixed up in Form IV, whose māḍī opens on a hamza.
    static let tenseFormIVHamza = Tip(
        id: "tense-form-iv-hamza",
        english: "In Form IV the hamza in front of a māḍī is the form's own. A muḍāriʿ drops it for its prefix, "
            + "which takes a ḍamma.",
        arabicExample: "أَكْتَبَ · يُكْتِبُ")

    /// The māḍī and the muḍāriʿ mixed up in Forms V and VI, whose māḍī opens on a ت.
    static let tenseFormVOrVITa = Tip(
        id: "tense-form-v-or-vi-ta",
        english: "In Forms V and VI the ت in front of a māḍī is the form's own. A muḍāriʿ puts its prefix "
            + "before it.",
        arabicExample: "تَعَلَّمَ · يَتَعَلَّمُ")

    /// The māḍī and the muḍāriʿ mixed up in Forms VII, VIII and X, whose māḍī opens on an alif.
    static let tenseHamzatAlWasl = Tip(
        id: "tense-hamzat-al-wasl",
        english: "In Forms VII, VIII and X a māḍī opens on a hamzat al-waṣl. A muḍāriʿ has its prefix there instead.",
        arabicExample: "اِنْكَسَرَ · يَنْكَسِرُ")

    /// The māḍī and the amr mixed up.
    static let tenseAmrKeepsMajzumVowels = Tip(
        id: "tense-amr-keeps-majzum-vowels",
        english: "An amr keeps the vowels of its majzūm muḍāriʿ, with the prefix taken off.",
        arabicExample: "تَكْتُبْ · اُكْتُبْ")

    /// The māḍī and the amr mixed up in Forms V and VI, which differ only at the end.
    static let tenseFormVOrVIEnding = Tip(
        id: "tense-form-v-or-vi-ending",
        english: "In Forms V and VI the amr and the māḍī differ only at the end. The amr ends as its majzūm "
            + "muḍāriʿ does.",
        arabicExample: "تَعَلَّمْ · تَعَلَّمَ")

    /// The muḍāriʿ and the amr mixed up.
    static let tensePrefixKeptInJazm = Tip(
        id: "tense-prefix-kept-in-jazm",
        english: "A muḍāriʿ keeps its prefix when it is majzūm. An amr has none.",
        arabicExample: "تَكْتُبْ · اُكْتُبْ")

    /// The muḍāriʿ and the amr mixed up in Form IV, whose amr opens on a hamza.
    static let tenseFormIVAmr = Tip(
        id: "tense-form-iv-amr",
        english: "In Form IV the amr opens on أَ with a fatḥa. A muḍāriʿ's prefix takes a ḍamma, even when it "
            + "is majzūm.",
        arabicExample: "أَكْتِبْ · أُكْتِبْ")

    /// The muḍāriʿ and the amr mixed up in Forms V and VI, whose amr opens on a ت.
    static let tenseFormVOrVIAmr = Tip(
        id: "tense-form-v-or-vi-amr",
        english: "In Forms V and VI the ت in front of an amr is the form's own. A muḍāriʿ puts its prefix "
            + "before it, even when it is majzūm.",
        arabicExample: "تَعَلَّمْ · تَتَعَلَّمْ")

    /// Both the māḍī and the amr right.
    static let tenseMadiAndAmrAlike = Tip(
        id: "tense-madi-and-amr-alike",
        english: "These letters spell a māḍī and an amr alike, so either is right. A muḍāriʿ would open on its "
            + "prefix.",
        arabicExample: "قُلْنَ · يَقُلْنَ")

    /// A māḍī and an amr written alike in Forms V and VI, answered muḍāriʿ.
    static let tenseMadiAndAmrAlikeInFormVOrVI = Tip(
        id: "tense-madi-and-amr-alike-form-v-or-vi",
        english: "These letters spell a māḍī and an amr alike, so either is right. The ت in front is the form's "
            + "own, and a muḍāriʿ puts its prefix before it.",
        arabicExample: "تَعَلَّمُوا · يَتَعَلَّمُونَ")

    /// Both the māḍī and the muḍāriʿ right.
    static let tenseMadiAndMudariAlike = Tip(
        id: "tense-madi-and-mudari-alike",
        english: "These letters spell a māḍī and a muḍāriʿ alike, so either is right. A Form IV amr opens on أَ "
            + "with a fatḥa.",
        arabicExample: "أُكْتِبَ · أَكْتِبْ")
}

/// The Tense row's lookup: the words two tenses spell, then the grid for the
/// two tenses mixed up, keyed on the word's form.
///
///     تَعَلَّمُوا, past and command both right, present picked    madiAndAmrAlike[.v]
///     تَعَلَّمَ, present picked                                     madiAndMudariMixedUp[.v]
///     اُكْتُبْ, past picked                                          madiAndAmrMixedUp[.i]
///
/// The grids are the same whichever way round the two were mixed up.
///
/// Used by: Tip.cell(for:); the cell check and the report (TenseTipGridTests, TenseTipReport).
enum TenseTips {
    /// The cell a Tense mistake lands on. Nil when the grid has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let madi = OptionKey.tense(.madi)
        let mudari = OptionKey.tense(.mudari)
        let amr = OptionKey.tense(.amr)
        // The row takes one pick, so with two tenses right the third was picked: تَعَلَّمُوا said present.
        if mistake.severalRight {
            if mistake.wasRight(madi) && mistake.wasRight(amr) { return madiAndAmrAlike[mistake.wordSpec.form] }
            if mistake.wasRight(madi) && mistake.wasRight(mudari) { return madiAndMudariAlike[mistake.wordSpec.form] }
            // No word the engine writes is a muḍāriʿ and an amr alike.
            return .noTip
        }
        if mistake.mixedUp(madi, mudari) { return madiAndMudariMixedUp[mistake.wordSpec.form] }
        if mistake.mixedUp(madi, amr) { return madiAndAmrMixedUp[mistake.wordSpec.form] }
        if mistake.mixedUp(mudari, amr) { return mudariAndAmrMixedUp[mistake.wordSpec.form] }
        preconditionFailure("a wrong Tense row picks a tense that does not spell the word")
    }
}
