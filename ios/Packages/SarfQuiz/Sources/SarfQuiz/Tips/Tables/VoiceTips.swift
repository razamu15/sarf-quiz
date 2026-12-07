// The Voice row's tips, each written once, and the lookup from a Voice mistake to its cell.

import SarfCore

extension Tip {
    /// The row's chips come from readings in two tenses.
    static let voiceTwoTenses = Tip(
        id: "voice-two-tenses",
        english: "These letters also spell a word in another tense, so the row takes both readings.",
        arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ")

    /// Both voices are right, in one tense.
    static let voiceWrittenTheSame = Tip(
        id: "voice-written-the-same",
        english: "This word is written the same in both voices. Both are right.",
        arabicExample: "بِعْتُ")

    /// A muḍāriʿ of Forms II, III and IV.
    static let voiceBeforeTheLastLetter = Tip(
        id: "voice-before-the-last-letter",
        english: "In Forms II, III and IV the prefix has a ḍamma in both voices. Look at the ʿayn kalima: "
            + "kasra is maʿrūf, fatḥa is majhūl.",
        arabicExample: "يُكْتِبُ · يُكْتَبُ")

    /// A muḍāriʿ of every other form.
    static let voicePrefixDamma = Tip(
        id: "voice-prefix-damma",
        english: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
        arabicExample: "يُكْتَبُ · يَكْتُبُ")

    /// A Form I hollow māḍī whose pronoun keeps the long vowel: قَالَ, not قُلْتُ.
    static let voiceHollowFirstVowel = Tip(
        id: "voice-hollow-first-vowel",
        english: "In a Form I ajwaf verb that keeps its long vowel, a kasra on the first letter means majhūl. "
            + "A fatḥa means maʿrūf.",
        arabicExample: "قِيلَ · قَالَ")

    /// A Form I doubled māḍī written with a shadda: مَدَّ, not مَدَدْتُ.
    static let voiceDoubledDamma = Tip(
        id: "voice-doubled-damma",
        english: "In a Form I muḍāʿaf verb written with a shadda, a ḍamma on the first letter means majhūl. "
            + "The kasra is lost in the shadda.",
        arabicExample: "مُدَّ · مَدَّ")

    /// A māḍī with the usual marks.
    static let voiceDammaThenKasra = Tip(
        id: "voice-damma-then-kasra",
        english: "A ḍamma on the first letter and a kasra before the last root letter means majhūl. "
            + "Anything else is maʿrūf.",
        arabicExample: "كُتِبَ · كَتَبَ")
}

/// The Voice row's lookup: the two tips that come before any grid, then the
/// grid of maʿrūf and majhūl mixed up for the word's tense.
///
///     أُكْتِبَ, one voice picked         voiceTwoTenses
///     بِعْتُ, one voice picked           voiceWrittenTheSame
///     يُكْتِبُ, majhūl picked            mixedUpInMudari[.iv][.salim]
///
/// The grids are the same whichever way round the two were mixed up.
///
/// Used by: Tip.cell(for:); FromMeaningTips and the cell check (mixedUpCell(on:)).
enum VoiceTips {
    /// The cell a Voice mistake lands on. Nil when the grid has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // A row that spans two tenses gets its own tip and no other: أُكْتِبَ.
        if mistake.spellsAnotherTenseToo { return .tip(.voiceTwoTenses) }
        // Both voices right in one tense: بِعْتُ.
        if mistake.severalRight { return .tip(.voiceWrittenTheSame) }
        if mistake.mixedUp(.voice(.malum), .voice(.majhul)) { return mixedUpCell(on: mistake.wordSpec) }
        // Nothing picked on a row with one right voice: no tip is worded for it.
        return .noTip
    }

    /// The cell of the mixed-up grid for this word's tense, form and verb type.
    /// Nil when none is written: a hole.
    ///
    ///     كتب IV muḍāriʿ   →   mixedUpInMudari[.iv][.salim]
    ///
    /// Used by: cell(for:); FromMeaningTips, when the verb picked differs from the
    /// one wanted only in voice; TipGridTests and VoiceTipReport, which walk every real word.
    static func mixedUpCell(on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the Voice row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch tense {
        case .madi:   return mixedUpInMadi[word.form]?[word.verbType]
        case .mudari: return mixedUpInMudari[word.form]?[word.verbType]
        // The amr has one voice.
        case .amr:    return .noTip
        }
    }
}
