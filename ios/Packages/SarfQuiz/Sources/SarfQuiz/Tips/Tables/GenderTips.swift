// The Gender row's tips, each written once, and the lookup from a Gender mistake to the signs of the gender it was.

import SarfCore

extension Tip {
    /// Masculine, in the māḍī: هُوَ, هُمَا, هُمْ, أَنْتَ, أَنْتُمْ.
    static let genderMasculineInMadi = Tip(
        id: "gender-masculine-madi",
        english: "A māḍī with no ending is masculine, and so is one ending in ـَا, ـوا, ـتَ or ـتُم.",
        arabicExample: "كَتَبَ · كَتَبْتَ")

    /// Feminine, in the māḍī: هِيَ, هُمَا (f), هُنَّ, أَنْتِ, أَنْتُنَّ.
    static let genderFeminineInMadi = Tip(
        id: "gender-feminine-madi",
        english: "The endings ـَتْ, ـَتَا, ـنَ, ـتِ and ـتُنَّ are feminine.",
        arabicExample: "كَتَبَتْ · كَتَبْتِ")

    /// أَنْتُمَا, in every tense.
    static let genderAntumaIsBoth = Tip(
        id: "gender-antuma-both",
        english: "أَنْتُمَا is said to two men or two women, so both genders are right.",
        arabicExample: "كَتَبْتُمَا")

    /// هِيَ and أَنْتَ, written the same in every muḍāriʿ.
    static let genderHiyaAntaIsBoth = Tip(
        id: "gender-hiya-anta-both",
        english: "The prefix تـ with no ending is هِيَ or أَنْتَ, so both genders are right.",
        arabicExample: "تَكْتُبُ")

    /// هُمَا (f) and أَنْتُمَا, written the same in every muḍāriʿ.
    static let genderHumaAntumaIsBoth = Tip(
        id: "gender-huma-antuma-both",
        english: "The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا, so both "
            + "genders are right.",
        arabicExample: "تَكْتُبَانِ")

    /// هُوَ, هُمَا and هُمْ in the muḍāriʿ.
    static let genderPrefixYaIsMasculine = Tip(
        id: "gender-prefix-ya-masculine",
        english: "The prefix يـ is masculine, unless the word ends in ـْنَ for هُنَّ.",
        arabicExample: "يَكْتُبُونَ · يَكْتُبْنَ")

    /// أَنْتُمْ in the muḍāriʿ.
    static let genderAntumIsMasculine = Tip(
        id: "gender-antum-masculine",
        english: "The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is masculine: أَنْتُمْ.",
        arabicExample: "تَكْتُبُونَ")

    /// هُنَّ, أَنْتِ and أَنْتُنَّ in the muḍāriʿ.
    static let genderFeminineInMudari = Tip(
        id: "gender-feminine-mudari",
        english: "The endings ـينَ, or ـي once the nūn drops, and ـْنَ are feminine.",
        arabicExample: "تَكْتُبِينَ · يَكْتُبْنَ")

    /// Masculine, in the amr: أَنْتَ and أَنْتُمْ.
    static let genderMasculineInAmr = Tip(
        id: "gender-masculine-amr",
        english: "An amr with no ending is masculine, and so is one ending in ـوا.",
        arabicExample: "اُكْتُبْ · اُكْتُبُوا")

    /// Feminine, in the amr: أَنْتِ and أَنْتُنَّ.
    static let genderFeminineInAmr = Tip(
        id: "gender-feminine-amr",
        english: "The endings ـي and ـْنَ are feminine.",
        arabicExample: "اُكْتُبِي · اُكْتُبْنَ")
}

// CHOICE: a cell splits by the word's own pronoun, because the sign of a gender
// is the ending of that pronoun. A pronoun that cannot have the gender is none,
// and so are أَنَا and نَحْنُ, which carry no sign of gender.
/// The Gender row's lookup: the two-tense tip, then the signs of the gender it
/// was, for the word's tense and pronoun. The signs are the same for every verb
/// type.
///
///     كَتَبَتْ, masculine picked           itWas[.feminine][.madi], هِيَ's tip
///     تَكْتُبُ, feminine picked alone      itWas[.masculine][.mudari], هِيَ's tip
///     كَتَبْتُ, masculine picked alone     none
///
/// Used by: Tip.cell(for:); the cell check (itWasCell).
enum GenderTips {
    /// The cell a Gender mistake lands on. Nil when the table has no cell for
    /// the word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // A row that spans two tenses gets its own tip and no other.
        if mistake.spellsAnotherTenseToo { return .tip(.doerTwoTenses) }
        let rightGenders = GrammaticalGender.allCases.filter { mistake.wasRight(.grammaticalGender($0)) }
        // CHOICE: the signs shown are the first right gender, in chip order, that
        // was left out, or the first right one when none was.
        let leftOutGenders = rightGenders.filter { mistake.leftOut(.grammaticalGender($0)) }
        guard let itWas = leftOutGenders.first ?? rightGenders.first else {
            preconditionFailure("the Gender row of \(mistake.wordSpec.rootKey) has no right gender")
        }
        return itWasCell(itWas, on: mistake.wordSpec)
    }

    /// The cell for the gender it was, in the word's tense. Nil when none is
    /// written: a hole.
    ///
    /// Used by: cell(for:); GenderTipGridTests and GenderTipReport, which walk every real word.
    static func itWasCell(_ gender: GrammaticalGender, on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Gender row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        return itWas[gender]?[tense]
    }

    /// The gender it was, by tense, each cell split by the word's pronoun.
    ///
    /// Used by: itWasCell(_:on:).
    static let itWas: [GrammaticalGender: [Tense: TipCell]] = [
        .masculine: [
            .madi:   .byPronoun(masculineInMadi),
            .mudari: .byPronoun(masculineInMudari),
            .amr:    .byPronoun(masculineInAmr),
        ],
        .feminine: [
            .madi:   .byPronoun(feminineInMadi),
            .mudari: .byPronoun(feminineInMudari),
            .amr:    .byPronoun(feminineInAmr),
        ],
    ]

    /// It was masculine, on a māḍī.
    private static let masculineInMadi = TipsByPronoun(
        p3ms: .genderMasculineInMadi, p3md: .genderMasculineInMadi, p3mp: .genderMasculineInMadi,
        p3fs: nil, p3fd: nil, p3fp: nil,
        p2ms: .genderMasculineInMadi, p2md: .genderAntumaIsBoth, p2mp: .genderMasculineInMadi,
        p2fs: nil, p2fd: .genderAntumaIsBoth, p2fp: nil,
        p1s: nil, p1p: nil)

    /// It was feminine, on a māḍī.
    private static let feminineInMadi = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: nil,
        p3fs: .genderFeminineInMadi, p3fd: .genderFeminineInMadi, p3fp: .genderFeminineInMadi,
        p2ms: nil, p2md: .genderAntumaIsBoth, p2mp: nil,
        p2fs: .genderFeminineInMadi, p2fd: .genderAntumaIsBoth, p2fp: .genderFeminineInMadi,
        p1s: nil, p1p: nil)

    // The feminine plural is masculine too only where هُمْ and أَنْتُمْ share its spelling: يَدْعُونَ, تَدْعُونَ.
    /// It was masculine, on a muḍāriʿ.
    private static let masculineInMudari = TipsByPronoun(
        p3ms: .genderPrefixYaIsMasculine, p3md: .genderPrefixYaIsMasculine, p3mp: .genderPrefixYaIsMasculine,
        p3fs: .genderHiyaAntaIsBoth, p3fd: .genderHumaAntumaIsBoth, p3fp: .doerSameHumHunna,
        p2ms: .genderHiyaAntaIsBoth, p2md: .genderHumaAntumaIsBoth, p2mp: .genderAntumIsMasculine,
        p2fs: nil, p2fd: .genderHumaAntumaIsBoth, p2fp: .doerSameAntumAntunna,
        p1s: nil, p1p: nil)

    // The masculine plural is feminine too only where هُنَّ and أَنْتُنَّ share its spelling: يَدْعُونَ, تَدْعُونَ.
    /// It was feminine, on a muḍāriʿ.
    private static let feminineInMudari = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: .doerSameHumHunna,
        p3fs: .genderHiyaAntaIsBoth, p3fd: .genderHumaAntumaIsBoth, p3fp: .genderFeminineInMudari,
        p2ms: .genderHiyaAntaIsBoth, p2md: .genderHumaAntumaIsBoth, p2mp: .doerSameAntumAntunna,
        p2fs: .genderFeminineInMudari, p2fd: .genderHumaAntumaIsBoth, p2fp: .genderFeminineInMudari,
        p1s: nil, p1p: nil)

    /// It was masculine, on an amr. The amr has only the six 2nd-person pronouns.
    private static let masculineInAmr = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: nil,
        p3fs: nil, p3fd: nil, p3fp: nil,
        p2ms: .genderMasculineInAmr, p2md: .genderAntumaIsBoth, p2mp: .genderMasculineInAmr,
        p2fs: nil, p2fd: .genderAntumaIsBoth, p2fp: nil,
        p1s: nil, p1p: nil)

    /// It was feminine, on an amr.
    private static let feminineInAmr = TipsByPronoun(
        p3ms: nil, p3md: nil, p3mp: nil,
        p3fs: nil, p3fd: nil, p3fp: nil,
        p2ms: nil, p2md: .genderAntumaIsBoth, p2mp: nil,
        p2fs: .genderFeminineInAmr, p2fd: .genderAntumaIsBoth, p2fp: .genderFeminineInAmr,
        p1s: nil, p1p: nil)
}
