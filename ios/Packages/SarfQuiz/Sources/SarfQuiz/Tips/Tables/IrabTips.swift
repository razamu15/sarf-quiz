// The Iʿrāb row's tips, each written once, and the lookup from an Iʿrāb mistake to its cell.

import SarfCore

extension Tip {
    /// The row's chips come from readings in two tenses.
    static let irabTwoTenses = Tip(
        id: "irab-two-tenses",
        english: "These letters also spell a word in another tense, so the row takes the iʿrāb of both readings.",
        arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ")

    /// A māḍī or an amr answered as a state.
    static let irabPastAndCommandMabni = Tip(
        id: "irab-past-and-command-mabni",
        english: "A māḍī or an amr is always mabnī. Only a muḍāriʿ is marfūʿ, manṣūb or majzūm.",
        arabicExample: "نَصَرَ · اُنْصُرْ")

    /// A muḍāriʿ of هُنَّ or أَنْتُنَّ answered as a state.
    static let irabNunAlNiswaMabni = Tip(
        id: "irab-nun-al-niswa-mabni",
        english: "The nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. Its ending stays the same after لَنْ and لَمْ.",
        arabicExample: "يَكْتُبْنَ · لَمْ يَكْتُبْنَ")

    /// Mabnī said for a muḍāriʿ that takes iʿrāb.
    static let irabMudariTakesIrab = Tip(
        id: "irab-mudari-takes-irab",
        english: "Only the nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. "
            + "Any other muḍāriʿ is marfūʿ, manṣūb or majzūm.",
        arabicExample: "يَكْتُبْنَ · يَكْتُبُ")

    /// A marfūʿ pronoun and a pronoun of nūn al-niswa written the same, one state left out or a wrong one picked.
    static let irabMarfuAndMabniAlike = Tip(
        id: "irab-marfu-and-mabni-alike",
        english: "Here the nūn can be the marfūʿ ending or the nūn of هُنَّ and أَنْتُنَّ, so marfūʿ and mabnī are "
            + "both right.",
        arabicExample: "يَدْعُونَ · تَرْمِينَ")

    // CHOICE: the Pronoun and Gender rows show this tip too, since the same two facts
    // make هِيَ, أَنْتَ and أَنْتِ all right.
    /// The marfūʿ هِيَ and أَنْتَ written like the manṣūb and majzūm أَنْتِ, in a defective verb ending in yāʾ.
    static let irabMarfuAndDroppedNunAlike = Tip(
        id: "irab-marfu-and-dropped-nun-alike",
        english: "Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn drops, "
            + "so every one of them is right.",
        arabicExample: "تَرْمِي · لَنْ تَرْمِي")

    /// Marfūʿ and manṣūb mixed up where the last letter shows its vowel.
    static let irabDammaOrFatha = Tip(
        id: "irab-damma-or-fatha",
        english: "A ḍamma on the last letter is marfūʿ. A fatḥa is manṣūb.",
        arabicExample: "يَكْتُبُ · لَنْ يَكْتُبَ")

    /// Marfūʿ and majzūm mixed up where the last letter shows its vowel.
    static let irabDammaOrSukun = Tip(
        id: "irab-damma-or-sukun",
        english: "A ḍamma on the last letter is marfūʿ. A sukūn is majzūm.",
        arabicExample: "يَكْتُبُ · لَمْ يَكْتُبْ")

    /// Manṣūb and majzūm mixed up where the last letter shows its vowel.
    static let irabFathaOrSukun = Tip(
        id: "irab-fatha-or-sukun",
        english: "A fatḥa on the last letter is manṣūb. A sukūn is majzūm.",
        arabicExample: "لَنْ يَكْتُبَ · لَمْ يَكْتُبْ")

    /// Marfūʿ mixed up with manṣūb or majzūm on a dual, a masculine plural or أَنْتِ.
    static let irabNunKeptOrDropped = Tip(
        id: "irab-nun-kept-or-dropped",
        english: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.",
        arabicExample: "يَكْتُبُونَ · لَنْ يَكْتُبُوا")

    /// Manṣūb and majzūm both right on a dual, a masculine plural or أَنْتِ.
    static let irabNunDroppedInBoth = Tip(
        id: "irab-nun-dropped-in-both",
        english: "Without its nūn the word is manṣūb and majzūm alike, so both are right.",
        arabicExample: "لَنْ يَكْتُبُوا · لَمْ يَكْتُبُوا")

    /// Majzūm mixed up with another state in a defective verb.
    static let irabNaqisJazmDrops = Tip(
        id: "irab-naqis-jazm-drops",
        english: "In a nāqiṣ verb, a dropped last letter means majzūm.",
        arabicExample: "يَدْعُو · لَمْ يَدْعُ")

    /// Marfūʿ and manṣūb mixed up in a defective verb ending in wāw or yāʾ.
    static let irabNaqisFatha = Tip(
        id: "irab-naqis-fatha",
        english: "In a nāqiṣ verb, a fatḥa on the last wāw or yāʾ means manṣūb. With no vowel on it, the word "
            + "is marfūʿ.",
        arabicExample: "يَرْمِي · لَنْ يَرْمِيَ")

    /// Marfūʿ and manṣūb both right in a defective verb ending in alif.
    static let irabNaqisAlif = Tip(
        id: "irab-naqis-alif",
        english: "In a nāqiṣ verb ending in alif, the alif takes no fatḥa, so marfūʿ and manṣūb are written "
            + "the same. Both are right.",
        arabicExample: "يَنْسَى · لَنْ يَنْسَى")

    /// Majzūm mixed up, or left out, in a doubled verb.
    static let irabDoubledJazm = Tip(
        id: "irab-doubled-jazm",
        english: "In a muḍāʿaf verb whose last letter has a shadda, majzūm takes a fatḥa, as manṣūb does. "
            + "Without the shadda it takes a sukūn.",
        arabicExample: "لَمْ يَمُدَّ · لَمْ يُمَدِّدْ")
}

/// The Iʿrāb row's lookup: the two-tense tip, the tip for a word that is marfūʿ
/// and mabnī at once, the tip for a marfūʿ word that is also أَنْتِ with its nūn
/// dropped, then the cells for a mabnī word, then the grids for a
/// muḍāriʿ that takes iʿrāb, keyed on its pronoun and verb type.
///
///     أُكْتِبَ, manṣūb picked             irabTwoTenses
///     تَرْمِينَ, marfūʿ alone picked       irabMarfuAndMabniAlike
///     تَرْمِي, marfūʿ alone picked         irabMarfuAndDroppedNunAlike
///     نَصَرَ, majzūm picked               irabPastAndCommandMabni
///     يَكْتُبُ, mabnī picked              mabniSaidForAState[.p3ms][.salim]
///     يَكْتُبُوا, marfūʿ picked            marfuAndMansubMixedUp[.p3mp][.salim]
///     يَنْسَى, marfūʿ alone picked        severalRightOnOneEnding[.p3ms][.naqisYa]
///
/// The row is select-all, so one answer can be several mistakes at once. The
/// first test that holds picks the cell, and a later grid's tips are written
/// knowing the earlier ones have been passed.
///
/// Used by: Tip.cell(for:); the cell check and the report (IrabTipGridTests, IrabTipReport).
enum IrabTips {
    /// The cell an Iʿrāb mistake lands on. Nil when the grid has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let raf = OptionKey.irabState(.raf)
        let nasb = OptionKey.irabState(.nasb)
        let jazm = OptionKey.irabState(.jazm)
        let mabni = OptionKey.irabState(.mabni)
        let word = mistake.wordSpec
        // A row that spans two tenses gets its own tip and no other: أُكْتِبَ.
        if mistake.spellsAnotherTenseToo { return .tip(.irabTwoTenses) }
        // One spelling for a marfūʿ pronoun and one of nūn al-niswa: تَرْمِينَ is أَنْتِ and أَنْتُنَّ.
        if mistake.wasRight(mabni) && mistake.wasRight(raf) { return .tip(.irabMarfuAndMabniAlike) }
        // One spelling for the marfūʿ هِيَ and أَنْتَ and for أَنْتِ without its nūn: تَرْمِي. A verb
        // ending in alif, يَنْسَى, is marfūʿ and manṣūb too, but in one pronoun, and has no yāʾ.
        if mistake.wasRight(raf) && (mistake.wasRight(nasb) || mistake.wasRight(jazm)) && mistake.cardWordEndsInABareYa {
            return .tip(.irabMarfuAndDroppedNunAlike)
        }
        // The word is mabnī and was answered otherwise: نَصَرَ said majzūm, يَكْتُبْنَ said marfūʿ.
        if mistake.leftOut(mabni) || mistake.said(raf, for: mabni) || mistake.said(nasb, for: mabni)
            || mistake.said(jazm, for: mabni) {
            return mabniAnsweredAsAStateCell(on: word)
        }
        // From here the word is a muḍāriʿ that takes iʿrāb.
        if mistake.said(mabni, for: raf) || mistake.said(mabni, for: nasb) || mistake.said(mabni, for: jazm) {
            return cell(in: mabniSaidForAState, on: word)
        }
        if mistake.mixedUp(raf, nasb) { return cell(in: marfuAndMansubMixedUp, on: word) }
        if mistake.mixedUp(raf, jazm) { return cell(in: marfuAndMajzumMixedUp, on: word) }
        if mistake.mixedUp(nasb, jazm) { return cell(in: mansubAndMajzumMixedUp, on: word) }
        // Every state picked was right and one was left out: يَنْسَى said marfūʿ alone.
        if mistake.severalRight { return cell(in: severalRightOnOneEnding, on: word) }
        preconditionFailure("a wrong Iʿrāb row picks a state that is not right, or leaves one out of several")
    }

    /// The cell for a mabnī word answered as a state: one tip for every māḍī and
    /// amr, and a grid for the two muḍāriʿ pronouns of nūn al-niswa.
    ///
    ///     نَصَرَ       irabPastAndCommandMabni
    ///     يَكْتُبْنَ    nunAlNiswaAnsweredAsAState[.p3fp][.salim]
    ///
    /// Used by: cell(for:); the cell check and the report.
    static func mabniAnsweredAsAStateCell(on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Iʿrāb row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch tense {
        case .madi, .amr: return .tip(.irabPastAndCommandMabni)
        // A muḍāriʿ is mabnī only with nūn al-niswa.
        case .mudari:     return cell(in: nunAlNiswaAnsweredAsAState, on: word)
        }
    }

    /// The cell of one grid for this word's pronoun and verb type. Nil when none
    /// is written: a hole.
    ///
    ///     يَكْتُبُوا in marfuAndMansubMixedUp   →   [.p3mp][.salim]
    ///
    /// Used by: cell(for:), mabniAnsweredAsAStateCell(on:); the cell check and the report.
    static func cell(in grid: [PronounSlot: [VerbType: TipCell]], on word: WordSpec) -> TipCell? {
        guard let slot = word.slot else {
            preconditionFailure("an Iʿrāb grid is keyed on a pronoun, and \(word.rootKey)'s word is a derived noun")
        }
        return grid[slot]?[word.verbType]
    }
}
