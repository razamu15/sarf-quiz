// The Person row's tips, each written once, and the lookup from a Person mistake to the signs of the person it was.

import SarfCore

extension Tip {
    /// 1st person, in the māḍī: أَنَا and نَحْنُ.
    static let personFirstInMadi = Tip(
        id: "person-first-madi",
        english: "The endings ـتُ and ـنَا are 1st person.",
        arabicExample: "كَتَبْتُ · كَتَبْنَا")

    /// 2nd person, in the māḍī.
    static let personSecondInMadi = Tip(
        id: "person-second-madi",
        english: "The endings ـتَ, ـتِ, ـتُمَا, ـتُم and ـتُنَّ are 2nd person.",
        arabicExample: "كَتَبْتَ · كَتَبْتُم")

    /// 3rd person, in the māḍī.
    static let personThirdInMadi = Tip(
        id: "person-third-madi",
        english: "A māḍī with no ending is 3rd person, and so is one ending in ـَا, ـوا, ـَتْ, ـَتَا or ـنَ.",
        arabicExample: "كَتَبَ · كَتَبَتْ")

    /// 1st person, in the muḍāriʿ: أَنَا and نَحْنُ, by their prefixes.
    static let personFirstInMudari = Tip(
        id: "person-first-mudari",
        english: "The prefixes أ and نـ are 1st person. Before the root's hamza, أ is written آ.",
        arabicExample: "أَكْتُبُ · نَكْتُبُ")

    /// 2nd person, in the muḍāriʿ, where تـ also opens هِيَ and هُمَا (f).
    static let personSecondInMudari = Tip(
        id: "person-second-mudari",
        english: "The prefix تـ is 2nd person. It also opens هِيَ and هُمَا (f).",
        arabicExample: "تَكْتُبُونَ · تَكْتُبُ")

    /// 3rd person, in the muḍāriʿ.
    static let personThirdInMudari = Tip(
        id: "person-third-mudari",
        english: "The prefix يـ is 3rd person, and so is تـ in هِيَ and هُمَا (f).",
        arabicExample: "يَكْتُبُ · تَكْتُبُ")

    /// The amr has only the 2nd person.
    static let personSecondInAmr = Tip(
        id: "person-second-amr",
        english: "An amr is always 2nd person.",
        arabicExample: "اُكْتُبْ")
}

/// The Person row's lookup: the two-tense tip, then the signs of the person it
/// was, for the word's tense. The signs are the same for every verb type.
///
///     كَتَبْتُ, 2nd picked          itWas[.first][.madi]
///     تَكْتُبُ, 3rd picked alone    itWas[.second][.mudari]
///
/// Used by: Tip.cell(for:); the cell check (itWasCell).
enum PersonTips {
    /// The cell a Person mistake lands on. Nil when the table has no cell for
    /// the word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // A row that spans two tenses gets its own tip and no other: تَكَاتَبُوا.
        if mistake.spellsAnotherTenseToo { return .tip(.doerTwoTenses) }
        let rightPersons = GrammaticalPerson.allCases.filter { mistake.wasRight(.grammaticalPerson($0)) }
        // CHOICE: the signs shown are the first right person, in chip order, that
        // was left out, or the first right one when none was.
        let leftOutPersons = rightPersons.filter { mistake.leftOut(.grammaticalPerson($0)) }
        guard let itWas = leftOutPersons.first ?? rightPersons.first else {
            preconditionFailure("the Person row of \(mistake.wordSpec.rootKey) has no right person")
        }
        return itWasCell(itWas, on: mistake.wordSpec)
    }

    /// The cell for the person it was, in the word's tense. Nil when none is
    /// written: a hole.
    ///
    /// Used by: cell(for:); PersonTipGridTests and PersonTipReport, which walk every real word.
    static func itWasCell(_ person: GrammaticalPerson, on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Person row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        return itWas[person]?[tense]
    }

    /// The person it was, by tense. The amr has no 1st or 3rd person, so those
    /// two cells are none and no word reaches them.
    ///
    /// Used by: itWasCell(_:on:).
    static let itWas: [GrammaticalPerson: [Tense: TipCell]] = [
        .first: [
            .madi:   .tip(.personFirstInMadi),
            .mudari: .tip(.personFirstInMudari),
            .amr:    .noTip,
        ],
        .second: [
            .madi:   .tip(.personSecondInMadi),
            .mudari: .tip(.personSecondInMudari),
            .amr:    .tip(.personSecondInAmr),
        ],
        .third: [
            .madi:   .tip(.personThirdInMadi),
            .mudari: .tip(.personThirdInMudari),
            .amr:    .noTip,
        ],
    ]
}
