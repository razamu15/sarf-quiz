// The Number row's tips, each written once, and the lookup from a Number mistake to the endings of the number it was.

import SarfCore

extension Tip {
    /// Singular, in the māḍī: هُوَ, هِيَ, أَنْتَ, أَنْتِ, أَنَا.
    static let numberSingularInMadi = Tip(
        id: "number-singular-madi",
        english: "A māḍī with no ending is singular, and so is one ending in ـَتْ, ـتَ, ـتِ or ـتُ.",
        arabicExample: "كَتَبَ · كَتَبَتْ")

    /// Dual, in the māḍī: هُمَا, هُمَا (f), أَنْتُمَا.
    static let numberDualInMadi = Tip(
        id: "number-dual-madi",
        english: "The endings ـَا, ـَتَا and ـتُمَا are dual.",
        arabicExample: "كَتَبَا · كَتَبْتُمَا")

    /// Plural, in the māḍī: هُمْ, هُنَّ, أَنْتُمْ, أَنْتُنَّ, نَحْنُ.
    static let numberPluralInMadi = Tip(
        id: "number-plural-madi",
        english: "The endings ـوا, ـنَ, ـتُم, ـتُنَّ and ـنَا are plural.",
        arabicExample: "كَتَبُوا · كَتَبْنَا")

    /// Singular, in the muḍāriʿ: هُوَ, هِيَ, أَنْتَ, أَنَا with no ending, and أَنْتِ.
    static let numberSingularInMudari = Tip(
        id: "number-singular-mudari",
        english: "A muḍāriʿ with no ending is singular, and so is one ending in ـينَ, or ـي once the nūn drops.",
        arabicExample: "تَكْتُبُ · تَكْتُبِينَ")

    /// أَنْتِ and أَنْتُنَّ written the same, in some nāqiṣ muḍāriʿ words: تَرْمِينَ, تُدْعَيْنَ.
    static let numberAntiAntunnaIsBoth = Tip(
        id: "number-anti-antunna-both",
        english: "Here أَنْتِ and أَنْتُنَّ are written the same, so singular and plural are both right.",
        arabicExample: "تَرْمِينَ")

    /// Dual, in the muḍāriʿ.
    static let numberDualInMudari = Tip(
        id: "number-dual-mudari",
        english: "The ending ـَانِ, or ـَا once the nūn drops, is dual.",
        arabicExample: "يَكْتُبَانِ · لَنْ يَكْتُبَا")

    /// Plural, in the muḍāriʿ: هُمْ, هُنَّ, أَنْتُمْ, أَنْتُنَّ, and نَحْنُ by its prefix.
    static let numberPluralInMudari = Tip(
        id: "number-plural-mudari",
        english: "The endings ـونَ, or ـوا once the nūn drops, and ـْنَ are plural, and so is the prefix نـ.",
        arabicExample: "يَكْتُبُونَ · نَكْتُبُ")

    /// Singular, in the amr: أَنْتَ and أَنْتِ.
    static let numberSingularInAmr = Tip(
        id: "number-singular-amr",
        english: "An amr with no ending is singular, and so is one ending in ـي.",
        arabicExample: "اُكْتُبْ · اُكْتُبِي")

    /// Dual, in the amr: أَنْتُمَا.
    static let numberDualInAmr = Tip(
        id: "number-dual-amr",
        english: "The ending ـَا is dual.",
        arabicExample: "اُكْتُبَا")

    /// Plural, in the amr: أَنْتُمْ and أَنْتُنَّ.
    static let numberPluralInAmr = Tip(
        id: "number-plural-amr",
        english: "The endings ـوا and ـْنَ are plural.",
        arabicExample: "اُكْتُبُوا · اُكْتُبْنَ")
}

/// The Number row's lookup: the two-tense tip, then the tip for a word two
/// numbers are right on, then the endings of the one number it was, for the
/// word's tense. The endings are the same for every verb type.
///
///     كَتَبَا, singular picked          itWas[.dual][.madi]
///     تَرْمِينَ, plural picked alone    numberAntiAntunnaIsBoth
///
/// Used by: Tip.cell(for:); the cell check (itWasCell).
enum NumberTips {
    /// The cell a Number mistake lands on. Nil when the table has no cell for
    /// the word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // A row that spans two tenses gets its own tip and no other.
        if mistake.spellsAnotherTenseToo { return .tip(.doerTwoTenses) }
        // Within one tense only أَنْتِ and أَنْتُنَّ share a spelling across two numbers: تَرْمِينَ.
        if mistake.wasRight(.grammaticalNumber(.singular)) && mistake.wasRight(.grammaticalNumber(.plural)) {
            return .tip(.numberAntiAntunnaIsBoth)
        }
        guard let itWas = GrammaticalNumber.allCases.first(where: { mistake.wasRight(.grammaticalNumber($0)) }) else {
            preconditionFailure("the Number row of \(mistake.wordSpec.rootKey) has no right number")
        }
        return itWasCell(itWas, on: mistake.wordSpec)
    }

    /// The cell for the number it was, in the word's tense. Nil when none is
    /// written: a hole.
    ///
    /// Used by: cell(for:); NumberTipGridTests and NumberTipReport, which walk every real word.
    static func itWasCell(_ number: GrammaticalNumber, on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Number row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        return itWas[number]?[tense]
    }

    /// The number it was, by tense. Every cell gives a tip.
    ///
    /// Used by: itWasCell(_:on:).
    static let itWas: [GrammaticalNumber: [Tense: TipCell]] = [
        .singular: [
            .madi:   .tip(.numberSingularInMadi),
            .mudari: .tip(.numberSingularInMudari),
            .amr:    .tip(.numberSingularInAmr),
        ],
        .dual: [
            .madi:   .tip(.numberDualInMadi),
            .mudari: .tip(.numberDualInMudari),
            .amr:    .tip(.numberDualInAmr),
        ],
        .plural: [
            .madi:   .tip(.numberPluralInMadi),
            .mudari: .tip(.numberPluralInMudari),
            .amr:    .tip(.numberPluralInAmr),
        ],
    ]
}
